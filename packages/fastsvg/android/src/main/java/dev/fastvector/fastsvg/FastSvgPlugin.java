package dev.fastvector.fastsvg;

import android.os.Build;
import android.os.PerformanceHintManager;
import android.os.Process;
import io.flutter.embedding.engine.plugins.FlutterPlugin;
import io.flutter.plugin.common.MethodChannel;

/** One optional UI thread hint session per engine. */
public final class FastSvgPlugin implements FlutterPlugin {
    private MethodChannel channel;
    private Session session;

    @Override
    public void onAttachedToEngine(FlutterPluginBinding binding) {
        channel = new MethodChannel(binding.getBinaryMessenger(), "dev.fastvector.fastsvg/hints");
        channel.setMethodCallHandler((call, result) -> {
            if (Build.VERSION.SDK_INT < 31) {
                result.success(false);
                return;
            }
            try {
                switch (call.method) {
                    case "start": {
                        long targetNs = ((Number) call.arguments).longValue();
                        if (session != null) {
                            session.updateTarget(targetNs);
                        } else {
                            PerformanceHintManager manager = binding.getApplicationContext()
                                    .getSystemService(PerformanceHintManager.class);
                            if (manager != null) {
                                session = Session.open(manager, targetNs);
                            }
                        }
                        break;
                    }
                    case "paint":
                        if (session != null) session.report(((Number) call.arguments).longValue());
                        break;
                    case "stop":
                        close();
                        break;
                    default:
                        result.notImplemented();
                        return;
                }
            } catch (RuntimeException unavailable) {
                close();
            }
            result.success(session != null);
        });
    }

    private void close() {
        if (session != null) {
            session.handle.close();
            session = null;
        }
    }

    @Override
    public void onDetachedFromEngine(FlutterPluginBinding binding) {
        channel.setMethodCallHandler(null);
        close();
    }

    private static final class Session {
        final PerformanceHintManager.Session handle;

        Session(PerformanceHintManager.Session handle) {
            this.handle = handle;
        }

        static Session open(PerformanceHintManager manager, long targetNs) {
            PerformanceHintManager.Session handle =
                    manager.createHintSession(new int[]{Process.myTid()}, targetNs);
            return handle == null ? null : new Session(handle);
        }

        void updateTarget(long targetNs) {
            handle.updateTargetWorkDuration(targetNs);
        }

        void report(long nanos) {
            handle.reportActualWorkDuration(nanos);
        }
    }
}
