#!/usr/bin/env python3
"""Checks metadata.md against the App Store Connect limits."""
import re, sys, pathlib
text = pathlib.Path(__file__).with_name("metadata.md").read_text()
limits = {"Name": 30, "Subtitle": 30, "Keywords": 100}
ok = True
for section in re.split(r"^## ", text, flags=re.M)[1:]:
    lang = section.splitlines()[0]
    if lang == "Screenshots":
        continue
    for field, limit in limits.items():
        m = re.search(rf"\*\*{field}:\*\* (.+)", section)
        value = m.group(1).strip()
        size = len(value.encode()) if field == "Keywords" else len(value)
        flag = "OK" if size <= limit else "TOO LONG"
        ok &= size <= limit
        print(f"{lang:28} {field:9} {size:3}/{limit} {flag}")
    blocks = re.findall(r"\*\*(Promotional Text|What's New|Description)\*\*\s*```\n(.*?)```", section, flags=re.S)
    for name, body in blocks:
        limit = 170 if name == "Promotional Text" else 4000
        ok &= len(body.strip()) <= limit
        print(f"{lang:28} {name:9} {len(body.strip()):4}/{limit} {'OK' if len(body.strip()) <= limit else 'TOO LONG'}")
sys.exit(0 if ok else 1)
