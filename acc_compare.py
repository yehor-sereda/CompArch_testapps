#!/usr/bin/env python3
"""Compare accuracy of all builds with the base build gcc_O3_native (n <= 1e6)."""
import csv, glob, statistics as st

BASE = "results/acc_gcc_O3_native.csv"
ALGOS = ["naive", "naive_multi", "pairwise", "kahan", "kahan_multi", "neumaier"]

def load(path, nmax=10**6):
    d = {}
    for r in csv.DictReader(open(path)):
        n = int(r["n"])
        if n <= nmax:
            d[(r["dtype"], r["kind"], n, r["run"], r["algo"])] = float(r["rel_err_u"])
    return d

def name(p): return p[len("results/acc_"):-4]

B = load(BASE)
others = sorted(p for p in glob.glob("results/acc_*.csv") if p != BASE)
data = {BASE: B, **{p: load(p) for p in others}}

print("1) share of results identical to gcc_O3_native (all kinds, n <= 1e6)")
print(f"{'build':22s}" + "".join(f"{a:>12s}" for a in ALGOS))
for p in others:
    X = data[p]; row = []
    for a in ALGOS:
        keys = [k for k in X if k[4] == a and k in B]
        row.append(f"{100 * sum(X[k] == B[k] for k in keys) / len(keys):11.0f}%")
    print(f"{name(p):22s}" + "".join(row))

for kind in ["positive", "mixed", "illcond"]:
    for dt in "fd":
        print(f"\n2) median rel. error (u), kind={kind}, dtype={dt}, n=1e5")
        print(f"{'build':22s}" + "".join(f"{a:>12s}" for a in ALGOS))
        for p in [BASE] + others:
            X = data[p]
            row = [st.median([e for k, e in X.items()
                              if k[0] == dt and k[1] == kind and k[2] == 10**5 and k[4] == a])
                   for a in ALGOS]
            print(f"{name(p):22s}" + "".join(f"{v:12.3g}" for v in row))
