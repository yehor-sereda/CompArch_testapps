#!/usr/bin/env python3
import argparse, csv, itertools, math, os, subprocess, sys, tempfile
import numpy as np

U      = {"f": 2.0 ** -24, "d": 2.0 ** -53}
NPT    = {"f": np.float32, "d": np.float64}
KINDS  = ["positive", "mixed", "illcond"]
RUNS   = {3: 100, 4: 100, 5: 50, 6: 20, 7: 10, 8: 3}
EXPSPREAD = {"f": 20, "d": 40}

def gen(kind, n, dt, rng):
    t = NPT[dt]
    if kind == "positive":
        return rng.random(n).astype(t)
    if kind == "mixed":
        return (rng.random(n) * 2 - 1).astype(t)
    if kind == "illcond":
        m = (n - 1) // 2
        e = rng.integers(0, EXPSPREAD[dt] + 1, size=m)
        big = ((rng.random(m) * 2 - 1) * np.exp2(e)).astype(t)
        tiny = (0.5 + 0.5 * rng.random(n - 2 * m)).astype(t)
        a = np.concatenate([big, -big, tiny])
        rng.shuffle(a)
        return a
    raise ValueError(kind)

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--bin", required=True, help="path to the acc binary of one build")
    ap.add_argument("--label", required=True, help="build tag, e.g. gcc_O3_generic")
    ap.add_argument("--sizes", default="3,4,5,6,7", help="comma list of exponents: n = 10^e")
    ap.add_argument("--runs", type=int, default=None, help="override repetitions for all sizes")
    ap.add_argument("--dtypes", default="f,d")
    ap.add_argument("--kinds", default=",".join(KINDS))
    ap.add_argument("--seed", type=int, default=12345)
    ap.add_argument("--tmp", default=None, help="directory for temporary data files")
    ap.add_argument("--out", default=None)
    a = ap.parse_args()

    out = a.out or f"results/acc_{a.label}.csv"
    os.makedirs(os.path.dirname(out) or ".", exist_ok=True)
    exps = [int(s) for s in a.sizes.split(",")]
    dtypes = a.dtypes.split(",")
    kinds = a.kinds.split(",")

    with open(out, "w", newline="") as fh, tempfile.TemporaryDirectory(dir=a.tmp) as td:
        w = csv.writer(fh)
        w.writerow(["build", "dtype", "kind", "n", "run", "algo", "rel_err_u", "exact_round", "cond"])
        path = os.path.join(td, "data.bin")
        for dt in dtypes:
            for kind in kinds:
                for e in exps:
                    n = 10 ** e
                    runs = a.runs if a.runs is not None else RUNS.get(e, 3)
                    for run in range(runs):
                        # seed depends on names, not list positions -> same data in any partial run
                        rng = np.random.default_rng([a.seed, ord(dt), KINDS.index(kind), n, run])
                        arr = gen(kind, n, dt, rng)
                        arr.tofile(path)
                        a64 = arr.astype(np.float64)
                        # exact sum as unevaluated pair hi + lo (~106-bit accuracy)
                        hi = math.fsum(a64)
                        if hi == 0.0:
                            continue
                        lo = math.fsum(itertools.chain(a64, (-hi,)))
                        cond = float(np.abs(a64).sum() / abs(hi))
                        ref_rounded = float(NPT[dt](hi))
                        res = subprocess.run([a.bin, dt, path], capture_output=True, text=True, check=True)
                        for line in res.stdout.splitlines():
                            algo, hx = line.split(",")
                            r = float.fromhex(hx)
                            err = abs((r - hi) - lo) / abs(hi) / U[dt]
                            w.writerow([a.label, dt, kind, n, run, algo, f"{err:.6g}",
                                        int(r == ref_rounded), f"{cond:.6g}"])
                        fh.flush()
                    print(f"[{a.label}] {dt} {kind} n=1e{e} done ({runs} runs)", file=sys.stderr)
    print(f"wrote {out}", file=sys.stderr)

if __name__ == "__main__":
    main()
