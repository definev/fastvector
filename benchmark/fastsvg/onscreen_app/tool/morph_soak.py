"""Run the direct morph benchmark on Android and sample whole-device telemetry."""

import argparse
import json
from pathlib import Path
import re
import subprocess
import tempfile
import time

ROOT = Path(__file__).resolve().parents[1]
PACKAGE = "dev.fastvector.fastsvg_onscreen_bench"


def adb(serial, *args):
    return subprocess.check_output(
        ["adb", "-s", serial, *args], text=True, timeout=45
    ).strip()


def field(text, name):
    match = re.search(r"^\s*" + re.escape(name) + r":\s*(-?\d+)", text, re.M)
    return int(match[1]) if match else None


def sample(serial):
    battery = adb(serial, "shell", "dumpsys battery")
    thermal = adb(serial, "shell", "dumpsys thermalservice | grep 'Thermal Status' || true")
    power = re.findall(r"powered:\s*(true|false)", battery)
    return {
        "level": field(battery, "level"),
        "voltage_mv": field(battery, "voltage"),
        "battery_deci_c": field(battery, "temperature"),
        "charge_uah": field(battery, "Charge counter"),
        "thermal_status": field(thermal, "Thermal Status"),
        "plugged": "true" in power if power else None,
    }


def drain(samples, physical):
    # Charge counters on plugged or emulated devices cannot establish battery drain.
    if not physical or len(samples) < 2 or any(s["plugged"] is not False for s in samples):
        return None
    start, end = samples[0]["charge_uah"], samples[-1]["charge_uah"]
    if not start or not end or start <= end or end < 0:
        return None
    return (start - end) / 1000


def run(serial, apk, seconds, hints, physical):
    adb(serial, "install", "-r", str(apk))
    adb(serial, "shell", "am", "force-stop", PACKAGE)
    samples = []
    try:
        adb(serial, "shell", "am", "start", "-W", "-n", PACKAGE + "/.MainActivity")
        pid = adb(serial, "shell", "pidof", PACKAGE)
        start = time.monotonic()
        active = False
        while time.monotonic() - start < seconds + 120:
            row = sample(serial)
            row["elapsed_s"] = round(time.monotonic() - start, 2)
            samples.append(row)
            if hints and not active:
                sessions = adb(serial, "shell", "dumpsys performance_hint")
                active = bool(re.search(
                    rf"(?:Session)?PID:\s*{pid}\s+(?:Session)?UID:\s*\d+\s+"
                    rf"(?:Session)?TIDs:\s*\[{pid}\]\s+(?:Session)?TargetDurationNanos:\s*3200000",
                    sessions,
                ))
            log = adb(serial, "logcat", "-d", "--pid=" + pid, "-s", "flutter:I")
            results = re.findall(r"MORPH_RESULT (\{.*\})", log)
            if results:
                result = json.loads(results[-1])
                if result["hintRequested"] != hints or result["secondsRequested"] != seconds:
                    raise RuntimeError("Unexpected build or stale result")
                if result["mode"] != "vector" or result["icons"] != 96 or any(
                    result[k] for k in ("prewarmed", "recorded", "bytes")
                ):
                    raise RuntimeError("Expected 96 direct icons without picture caching")
                return {
                    "timing": result,
                    "windows": [json.loads(s) for s in re.findall(r"MORPH_WINDOW (\{.*\})", log)],
                    "hint_session_observed": active,
                    "telemetry": samples,
                    "whole_device_drain_mah": drain(samples, physical),
                }
            if (row["thermal_status"] or 0) >= 3:
                raise RuntimeError("Android reported severe thermal throttling")
            time.sleep(min(10, max(1, seconds - row["elapsed_s"])))
        raise TimeoutError("No MORPH_RESULT from device")
    finally:
        adb(serial, "shell", "am", "force-stop", PACKAGE)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--serial", required=True)
    parser.add_argument("--seconds", type=int, default=300)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--hint-first", action="store_true")
    args = parser.parse_args()
    if args.seconds < 1 or args.output.exists():
        parser.error("Use a positive duration and a new output file")
    serial = args.serial
    physical = adb(serial, "shell", "getprop", "ro.kernel.qemu") != "1" and not serial.startswith("emulator-")
    data = {"model": adb(serial, "shell", "getprop", "ro.product.model"),
            "physical": physical, "runs": []}
    with tempfile.TemporaryDirectory() as tmp:
        apks = {}
        for hints in (False, True):
            subprocess.run([
                "flutter", "build", "apk", "--release", "--target-platform", "android-arm64",
                "-t", "tool/morph.dart", f"--dart-define=MORPH_SECONDS={args.seconds}",
                f"--dart-define=MORPH_HINTS={str(hints).lower()}",
            ], cwd=ROOT, check=True)
            apk = Path(tmp) / f"{hints}.apk"
            apk.write_bytes((ROOT / "build/app/outputs/flutter-apk/app-release.apk").read_bytes())
            apks[hints] = apk
        for hints in (args.hint_first, not args.hint_first):
            result = run(serial, apks[hints], args.seconds, hints, physical)
            data["runs"].append(result)
            args.output.write_text(json.dumps(data, indent=2) + "\n")
            print(result["timing"], flush=True)


if __name__ == "__main__":
    main()
