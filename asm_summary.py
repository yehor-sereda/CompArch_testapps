#!/usr/bin/env python3
"""Count scalar vs packed add/sub instructions per function in build/asm/*.s"""
import csv, glob, os, re

LABEL = re.compile(r'^([A-Za-z_][\w.$]*):')          # function labels; .L* local labels are skipped
INSN  = re.compile(r'^\s+v?(add|sub)(ps|pd|ss|sd)\s+(.*)')
COLS  = [f"{op}_{w}" for op in ("add", "sub") for w in ("scalar", "xmm", "ymm", "zmm")]

rows = []
for path in sorted(glob.glob("build/asm/kernels_*.s")):
    tag = os.path.basename(path)[len("kernels_"):-2]
    fn, stats = None, {}
    with open(path) as fh:
        for line in fh:
            m = LABEL.match(line)
            if m:
                fn = m.group(1)
                stats.setdefault(fn, dict.fromkeys(COLS, 0))
                continue
            m = INSN.match(line)
            if fn is None or not m:
                continue
            op, kind, args = m.groups()
            if kind in ("ss", "sd"): w = "scalar"
            elif "%zmm" in args:     w = "zmm"
            elif "%ymm" in args:     w = "ymm"
            else:                    w = "xmm"
            stats[fn][f"{op}_{w}"] += 1
    for fn, s in stats.items():
        if any(s.values()):
            rows.append({"build": tag, "func": fn, **s})

os.makedirs("results", exist_ok=True)
with open("results/asm_summary.csv", "w", newline="") as fh:
    w = csv.DictWriter(fh, fieldnames=["build", "func"] + COLS)
    w.writeheader(); w.writerows(rows)

hdr = f"{'func':28s}" + "".join(f"{c:>11s}" for c in COLS)
last = None
for r in rows:
    if r["build"] != last:
        print(f"\n=== {r['build']} ===\n{hdr}"); last = r["build"]
    print(f"{r['func']:28s}" + "".join(f"{r[c]:>11d}" for c in COLS))
print("\nwrote results/asm_summary.csv")
