"""Count files containing SVG features in trusted local fixture directories."""

import argparse
from collections import Counter
from hashlib import sha256
import json
from pathlib import Path
from xml.etree import ElementTree


def audit(roots):
    seen = set()
    groups = []
    for root in roots:
        if not root.is_dir():
            raise SystemExit(f"Missing directory: {root}")
        elements, attributes = Counter(), Counter()
        errors = {}
        paths = sorted(root.rglob("*.svg"))
        if not paths:
            raise SystemExit(f"No .svg files in {root}")
        duplicates = 0
        for path in paths:
            data = path.read_bytes()
            digest = sha256(data).digest()
            if digest in seen:
                duplicates += 1
                continue
            seen.add(digest)
            try:
                svg = ElementTree.fromstring(data)
                if svg.tag not in ("svg", "{http://www.w3.org/2000/svg}svg"):
                    raise ValueError("Expected an SVG root")
            except (ElementTree.ParseError, ValueError, LookupError) as error:
                errors[path.relative_to(root).as_posix()] = str(error)
                continue
            elements.update({node.tag.split("}")[-1] for node in svg.iter()})
            attributes.update({
                name.split("}")[-1] for node in svg.iter() for name in node.attrib
            })
        groups.append(dict(
            source=root.name, files=len(paths), duplicates=duplicates,
            parsed=len(paths) - duplicates - len(errors), errors=errors,
            elements=elements, attributes=attributes,
        ))
    return {"groups": groups, "corpus_sha256": sha256(b"".join(sorted(seen))).hexdigest()}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directories", nargs="+", type=Path)
    print(json.dumps(audit(parser.parse_args().directories), indent=2, sort_keys=True))
