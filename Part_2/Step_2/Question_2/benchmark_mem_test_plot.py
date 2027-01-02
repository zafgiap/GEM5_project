"""Plot the two gem5 ranked.csv files. Requires Python 3 and matplotlib."""
import argparse
import csv
from pathlib import Path
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Rectangle

BENCHES = ("jacobi2d", "gapbs_pr")
# Align by experiment, since each ranked.csv is independently sorted by CPI.
FACTORS = [
    ("l1i_size", "L1I size", "L1I_KiB", " KiB", (32, 128)),
    ("l1i_assoc", "L1I ways", "L1I_ways", "", (1, 8)),
    ("l1d_size", "L1D size", "L1D_KiB", " KiB", (32, 128)),
    ("l1d_assoc", "L1D ways", "L1D_ways", "", (1, 8)),
    ("l2_size", "L2 size", "L2_KiB", " KiB", (512, 4096)),
    ("l2_assoc", "L2 ways", "L2_ways", "", (2, 16)),
    ("cacheline_size", "Line size", "line_B", " B", (32, 128)),
]
TESTS = [("reference", "Reference")]
for prefix, label, field, unit, levels in FACTORS:
    TESTS.extend((f"{prefix}_{v}", f"{label}   {v}{unit}") for v in levels)
TESTS += [("pdf_example", "Assignment example")]
TESTS += [(f"large_{v}", f"Large caches   {v} B") for v in (32, 64, 128)]
TESTS.append(("combined", "Combined"))
METRICS = {
    "simInsts": ("Executed instructions", 0),
    "L1I_miss_rate": ("L1 instruction miss rate", 4),
    "L1D_miss_rate": ("L1 data miss rate", 2),
    "L2_miss_rate": ("L2 miss rate", 2),
}
INK, MUTED = "#142f46", "#455f74"

def read_runs(path):
    with path.open(encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f))
    runs = {r["test"]: r for r in rows}
    if len(rows) != len(TESTS) or set(runs) != dict(TESTS).keys():
        raise ValueError(f"{path}: expected the 20 distinct Step 2 tests")
    for r in rows:
        if float(r["CPI"]) <= 0 or int(r["simInsts"]) <= 0:
            raise ValueError(f"{path}: invalid CPI or instruction count")
        for m in list(METRICS)[1:]:
            if not 0 <= float(r[m]) <= 1:
                raise ValueError(f"{path}: invalid {m}")
    return runs

def plot(metric, data, dest):
    title, digits = METRICS[metric]
    counts = metric == "simInsts"
    fig, ax = plt.subplots(figsize=(15, 10.8))
    fig.subplots_adjust(left=.035, right=.97, top=.87, bottom=.102)
    ax.set(xlim=(0, 100), ylim=(19.65, -1.65))
    ax.axis("off")
    fig.text(.035, .946, title, size=23, weight="bold", color=INK)
    note = ("Bars show instructions above the minimum count. Labels show exact totals."
            if counts else "Bars show the percentage of accesses that missed at this cache. Both panels use the same scale.")
    fig.text(.035, .907, note, color=MUTED, size=12)
    values = [float(r[metric]) for runs in data.values() for r in runs.values()]
    base = min(values) if counts else 0
    span = max(values) - base or 1
    for i, (_, label) in enumerate(TESTS):
        if i in (0, 19) or i in (3, 4, 7, 8, 11, 12, 16, 17, 18):
            ax.add_patch(Rectangle((0, i-.5), 100, 1, color="#e2edf4" if i in (0,19) else "#f2f6f9"))
        ax.text(.4, i, f"{i+1:02}", size=10, va="center", color=MUTED)
        ax.text(3, i, label, va="center", size=11, color=INK,
                weight="bold" if i in (0,19) else "normal")
    ax.text(.4, -1, "Configuration", color=INK, size=12, weight="bold", va="center")
    for y in (-.5, .5, 14.5, 18.5):
        ax.axhline(y, color="#c5d5df", lw=.85)
    for bench, x, color in zip(BENCHES, (21, 61), ("#256293", "#00796d")):
        runs = data[bench]
        ref = float(runs["reference"]["CPI"])
        ax.text(x, -1, bench, color=color, size=15, weight="bold", va="center")
        for dx, name in [(29, "CPI"), (38, "CPI change")]:
            ax.text(x+dx, -1, name, ha="right", va="center", weight="bold", size=10, color=INK)
        for i, (test, _) in enumerate(TESTS):
            r = runs[test]
            v, cpi = float(r[metric]), float(r["CPI"])
            change = 100 * (cpi / ref - 1)
            width = (v - base) / span * (13 if counts else 16)
            ax.barh(i, width, left=x, height=.42, color=color)
            ax.plot(x, i, "|", color=color, ms=10)
            label = f"{int(v):,}" if counts else f"{100*v:.{digits}f}%"
            for dx, text, col in [(23.5, label, color), (29, f"{cpi:.4f}", INK),
                                  (38, "base" if i==0 else f"{change:+.2f}%" if abs(change)>=.005 else "0.00%", MUTED)]:
                ax.text(x+dx, i, text, ha="right", va="center", color=col, size=10, family="monospace")
    fig.text(.035,.058,"CPI change is relative to each benchmark’s reference. Negative values mean fewer cycles per instruction.",size=11,color=INK)
    fig.text(.035,.029,"Rows 02–15 vary one setting at a time. Rows 16–20 test combinations. The combined settings differ by benchmark.",size=10,color=MUTED)
    fig.savefig(dest / f"{metric}.png", dpi=155, facecolor="white")
    plt.close(fig)

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("root", nargs="?", type=Path, default=Path("P2_S2_benchmark_mem_res"),
                        help="Directory containing jacobi2d/ and gapbs_pr/")
    parser.add_argument("--out", type=Path, default=Path("figures"))
    args = parser.parse_args()
    data = {b: read_runs(args.root / b / "ranked.csv") for b in BENCHES}
    args.out.mkdir(parents=True, exist_ok=True)
    for metric in METRICS:
        plot(metric, data, args.out)

if __name__ == "__main__":
    main()
