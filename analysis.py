#!/usr/bin/env python3
"""Final analysis: tables, text summary and figures for the paper -> results/analysis/

Inputs:
  results/acc_gcc_O3_native.csv   Experiment 1 (accuracy, base build)
  results/bench_*.csv             Experiment 2 (time per element, all builds)
  results/confirm/bench_*.csv     optional confirmation runs (reported separately, never merged)
  results/flags_*.csv             Experiment 3 (single components of -ffast-math)
"""
import csv, glob, os, collections
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = "results/analysis"
os.makedirs(OUT, exist_ok=True)

ALGOS  = ["naive", "naive_multi", "pairwise", "kahan", "kahan_multi", "neumaier"]
KINDS  = ["positive", "mixed", "illcond"]
LEVELS = ["L1", "L2", "L3", "DRAM"]
PAIRS  = {"scalar": ("kahan", "naive"), "multi": ("kahan_multi", "naive_multi")}
GHZ    = 2.6      # fixed core clock (turbo off)
THR    = 1.2      # pre-registered "almost free" threshold
WIDE   = 0.10     # CI wider than 10 % of the ratio -> print raw repetitions
FLOOR_ERR  = 1e-3   # plotting floor for relative error (u)
FLOOR_COND = 1e-18  # plotting floor for error/cond (u); exact results (0) are drawn here

rng = np.random.default_rng(1)
report = open(f"{OUT}/summary.txt", "w")


def say(*a):
    print(*a)
    print(*a, file=report)


def q(v, p):
    return float(np.percentile(v, p))


def dtname(dt):
    return "float" if dt == "f" else "double"


def load_bench(paths):
    d = collections.defaultdict(list)
    for p in paths:
        for r in csv.DictReader(open(p)):
            d[(r["build"], r["dtype"], r["level"], r["algo"])].append(float(r["ns_per_elem"]))
    return {k: np.array(v) for k, v in d.items()}


def boot_ratio(a, b, B=4000):
    """median(a)/median(b) with a 95 % percentile-bootstrap interval"""
    ia = rng.integers(0, len(a), (B, len(a)))
    ib = rng.integers(0, len(b), (B, len(b)))
    r = np.median(a[ia], axis=1) / np.median(b[ib], axis=1)
    return float(np.median(a) / np.median(b)), q(r, 2.5), q(r, 97.5)


# =====================================================================
# Experiment 1: accuracy (base build gcc_O3_native)
# =====================================================================
acc = collections.defaultdict(list)  # (dt, kind, n, algo) -> [(err_u, exact, cond)]
for r in csv.DictReader(open("results/acc_gcc_O3_native.csv")):
    acc[(r["dtype"], r["kind"], int(r["n"]), r["algo"])].append(
        (float(r["rel_err_u"]), int(r["exact_round"]), float(r["cond"])))
sizes = sorted({k[2] for k in acc})

with open(f"{OUT}/T1_accuracy.csv", "w", newline="") as fh:
    w = csv.writer(fh)
    w.writerow(["dtype", "kind", "n", "runs", "algo", "median_u", "q25_u", "q75_u", "max_u",
                "exact_round_pct", "median_err_over_cond_u"])
    for dt in "fd":
        for kind in KINDS:
            for n in sizes:
                for a in ALGOS:
                    v = acc.get((dt, kind, n, a))
                    if not v:
                        continue
                    e = np.array([x[0] for x in v])
                    c = np.array([x[2] for x in v])
                    w.writerow([dt, kind, n, len(v), a,
                                f"{np.median(e):.4g}", f"{q(e, 25):.4g}", f"{q(e, 75):.4g}", f"{e.max():.4g}",
                                f"{100 * np.mean([x[1] for x in v]):.0f}", f"{np.median(e / c):.4g}"])


def med(dt, kind, n, a):
    return float(np.median([x[0] for x in acc[(dt, kind, n, a)]]))


def rat(x, y):
    return f"{x / y:.3g}" if y > 0 else "inf"


say("== Exp1: accuracy gain = median error of naive / pairwise divided by that of kahan / neumaier")
say(f"{'dt':2s} {'kind':8s} {'n':>9s} {'naive/kahan':>12s} {'naive/neum':>11s} {'pw/kahan':>9s} {'pw/neum':>8s}")
for dt in "fd":
    for kind in ["positive", "mixed"]:
        for n in sizes:
            nv, pw, k, nm = (med(dt, kind, n, a) for a in ["naive", "pairwise", "kahan", "neumaier"])
            say(f"{dt:2s} {kind:8s} {n:9d} {rat(nv, k):>12s} {rat(nv, nm):>11s} {rat(pw, k):>9s} {rat(pw, nm):>8s}")

say("\n== Exp1: ill-conditioned data, median of error/cond (u); the bound for Kahan is about 2u")
say(f"{'dt':2s} {'n':>9s}" + "".join(f"{a:>12s}" for a in ALGOS))
for dt in "fd":
    for n in sizes:
        row = [np.median([x[0] / x[2] for x in acc[(dt, "illcond", n, a)]]) for a in ALGOS]
        say(f"{dt:2s} {n:9d}" + "".join(f"{v:12.3g}" for v in row))

# ---- Figure 1: error vs n ----
fig, axs = plt.subplots(2, 3, figsize=(13, 7.4), sharex=True)
for i, dt in enumerate("fd"):
    for j, kind in enumerate(KINDS):
        ax = axs[i][j]
        for a in ALGOS:
            ys, lo, hi = [], [], []
            for n in sizes:
                v = acc[(dt, kind, n, a)]
                e = np.array([x[0] for x in v])
                if kind == "illcond":
                    e = np.maximum(e / np.array([x[2] for x in v]), FLOOR_COND)
                else:
                    e = np.maximum(e, FLOOR_ERR)
                ys.append(np.median(e)); lo.append(q(e, 25)); hi.append(q(e, 75))
            ax.plot(sizes, ys, marker="o", ms=3, label=a)
            ax.fill_between(sizes, lo, hi, alpha=0.15)
        ax.set_xscale("log"); ax.set_yscale("log")
        ax.set_title(f"{dtname(dt)}, {kind}")
        ax.set_ylabel("error / cond (u)" if kind == "illcond" else "relative error (u)")
        if i == 1:
            ax.set_xlabel("n")
fig.legend(*axs[0][0].get_legend_handles_labels(), loc="lower center", ncol=6, fontsize=8)
fig.text(0.5, 0.045, f"illcond panels: exact results (error 0) are drawn at {FLOOR_COND:g}; "
                     "lines = median, bands = interquartile range",
         ha="center", fontsize=7, color="gray")
fig.tight_layout(rect=(0, 0.07, 1, 1))
fig.savefig(f"{OUT}/F1_accuracy.png", dpi=200); plt.close(fig)

# =====================================================================
# Experiment 2: cost
# =====================================================================
bench = load_bench(glob.glob("results/bench_*.csv"))
builds = sorted({k[0] for k in bench})

T2 = {}
with open(f"{OUT}/T2_slowdown.csv", "w", newline="") as fh:
    w = csv.writer(fh)
    w.writerow(["build", "dtype", "level", "impl", "ratio", "ci95_lo", "ci95_hi", f"almost_free_{THR}"])
    for b in builds:
        for dt in "fd":
            for l in LEVELS:
                for impl, (ka, na) in PAIRS.items():
                    r, lo, hi = boot_ratio(bench[(b, dt, l, ka)], bench[(b, dt, l, na)])
                    v = "yes" if hi <= THR else ("no" if lo > THR else "inconclusive")
                    T2[(b, dt, l, impl)] = (r, lo, hi, v)
                    w.writerow([b, dt, l, impl, f"{r:.3f}", f"{lo:.3f}", f"{hi:.3f}", v])

with open(f"{OUT}/T3_time_abs.csv", "w", newline="") as fh:
    w = csv.writer(fh)
    w.writerow(["build", "dtype", "level", "algo", "median_ns", "q25_ns", "q75_ns", "cycles_per_elem"])
    for (b, dt, l, a), v in sorted(bench.items()):
        w.writerow([b, dt, l, a, f"{np.median(v):.4f}", f"{q(v, 25):.4f}", f"{q(v, 75):.4f}",
                    f"{np.median(v) * GHZ:.3f}"])

say(f"\n== Exp2: kahan_multi / naive_multi, median ratio [95% bootstrap CI]; "
    f"* = almost free (CI upper <= {THR}), ? = inconclusive (CI contains {THR})")
say(f"{'build':22s} dt " + "".join(f"{l:>22s}" for l in LEVELS))
for b in builds:
    if "fast" in b:
        continue
    for dt in "fd":
        cells = []
        for l in LEVELS:
            r, lo, hi, v = T2[(b, dt, l, "multi")]
            mark = {"yes": "*", "inconclusive": "?"}.get(v, " ")
            cells.append(f"{r:5.2f} [{lo:.2f}-{hi:.2f}]{mark}")
        say(f"{b:22s} {dt}  " + "".join(f"{c:>22s}" for c in cells))
sc = [T2[k][0] for k in T2 if k[3] == "scalar" and "fast" not in k[0]]
say(f"scalar kahan/naive, all strict builds and levels: {min(sc):.2f} .. {max(sc):.2f}")

say(f"\n== Exp2: cells with a wide CI (> {WIDE:.0%} of the ratio), strict builds; "
    "raw repetitions in measurement order (ns/elem)")
nw = 0
for (b, dt, l, impl), (r, lo, hi, v) in sorted(T2.items()):
    if "fast" in b or (hi - lo) / r <= WIDE:
        continue
    nw += 1
    ka, na = PAIRS[impl]
    say(f"{b} {dt} {l} {impl}: ratio {r:.2f} [{lo:.2f}-{hi:.2f}]")
    for a in (na, ka):
        say(f"    {a:12s} " + " ".join(f"{x:.3f}" for x in bench[(b, dt, l, a)]))
if nw == 0:
    say("   none")

conf_paths = sorted(glob.glob("results/confirm/bench_*.csv"))
if conf_paths:
    conf = load_bench(conf_paths)
    say("\n== Exp2: confirmation runs (results/confirm), median ratios; not merged into the tables above")
    say("   build with an original run:    kahan_multi/naive_multi   original -> confirmation")
    say("   build without an original run: scalar kahan/naive | multi;  plus L1 ns/elem of naive and kahan")
    for b in sorted({k[0] for k in conf}):
        for dt in "fd":
            cells = []
            for l in LEVELS:
                cm = np.median(conf[(b, dt, l, "kahan_multi")]) / np.median(conf[(b, dt, l, "naive_multi")])
                if (b, dt, l, "multi") in T2:
                    cells.append(f"{T2[(b, dt, l, 'multi')][0]:.2f}->{cm:.2f}")
                else:
                    cs = np.median(conf[(b, dt, l, "kahan")]) / np.median(conf[(b, dt, l, "naive")])
                    cells.append(f"{cs:.2f}|{cm:.2f}")
            extra = ""
            if (b, dt, "L1", "multi") not in T2:
                extra = (f"   L1: naive {np.median(conf[(b, dt, 'L1', 'naive')]):.3f} ns, "
                         f"kahan {np.median(conf[(b, dt, 'L1', 'kahan')]):.3f} ns")
            say(f"{b:24s} {dt}  " + "".join(f"{c:>14s}" for c in cells) + extra)

# ---- Figure 2: slowdown vs memory level ----
x = np.arange(len(LEVELS))
cfgs = [("clang_O3_native_v2", "clang v2"), ("clang_O3_native_v4", "clang v4"), ("clang_O3_native_v6", "clang v6"),
        ("gcc_O3_native_v2", "gcc v2"), ("gcc_O3_native_v4p", "gcc v4p"), ("gcc_O3_native_v6p", "gcc v6p")]
fig, axs = plt.subplots(1, 2, figsize=(11, 4.6), sharey=True)
for ax, dt in zip(axs, "fd"):
    for i, (b, lab) in enumerate(cfgs):
        if (b, dt, "L1", "multi") not in T2:
            continue
        r = [T2[(b, dt, l, "multi")] for l in LEVELS]
        ax.errorbar(x + (i - 2.5) * 0.05, [t[0] for t in r],
                    yerr=[[t[0] - t[1] for t in r], [t[2] - t[0] for t in r]],
                    marker="o", ms=4, capsize=2, label=f"multi, {lab}")
    ax.plot(x, [T2[("gcc_O3_native", dt, l, "scalar")][0] for l in LEVELS], "k--",
            label="scalar (gcc O3 native)")
    ax.axhline(THR, color="red", lw=1, ls=":", label=f"threshold {THR}x")
    ax.axhline(1, color="gray", lw=0.5)
    ax.set_xticks(x, LEVELS)
    ax.set_title(dtname(dt))
    ax.set_ylabel("slowdown  Kahan / naive")
fig.legend(*axs[0].get_legend_handles_labels(), loc="lower center", ncol=4, fontsize=8)
fig.tight_layout(rect=(0, 0.13, 1, 1))
fig.savefig(f"{OUT}/F2_slowdown.png", dpi=200); plt.close(fig)

# ---- Figure 3: absolute time per element, base build ----
b, wbar = "gcc_O3_native", 0.13
fig, axs = plt.subplots(1, 2, figsize=(11, 4.4), sharey=True)
for ax, dt in zip(axs, "fd"):
    for i, a in enumerate(ALGOS):
        ax.bar(x + (i - 2.5) * wbar, [np.median(bench[(b, dt, l, a)]) for l in LEVELS], wbar, label=a)
    ax.set_yscale("log")
    ax.set_xticks(x, LEVELS)
    ax.set_title(f"{b}, {dtname(dt)}")
    ax.set_ylabel("ns per element")
fig.legend(*axs[0].get_legend_handles_labels(), loc="lower center", ncol=6, fontsize=8)
fig.tight_layout(rect=(0, 0.08, 1, 1))
fig.savefig(f"{OUT}/F3_time_abs.png", dpi=200); plt.close(fig)

# =====================================================================
# Experiment 3: single components of -ffast-math
# =====================================================================
say("\n== Exp3: single flag sets, median error (u), positive+mixed, n <= 1e5")
for p in sorted(glob.glob("results/flags_*.csv")):
    e = collections.defaultdict(list)
    for r in csv.DictReader(open(p)):
        if r["kind"] != "illcond":
            e[r["algo"]].append(float(r["rel_err_u"]))
    say(f"{p[len('results/flags_'):-4]:26s} naive {np.median(e['naive']):8.3g}   "
        f"kahan {np.median(e['kahan']):8.3g}   neumaier {np.median(e['neumaier']):8.3g}")

report.close()
print(f"\nwrote {OUT}/: summary.txt, T1_accuracy.csv, T2_slowdown.csv, T3_time_abs.csv, "
      "F1_accuracy.png, F2_slowdown.png, F3_time_abs.png")
