import pandas as pd
import matplotlib.pyplot as plt

df = pd.read_csv("results.csv")



df["memory_accesses"] = df["loads"] + df["stores"]
df["memory_pct"] =df["memory_accesses"] /df["instructions"]*100
df["alu_pct"] = df["alu_ops"] / df["instructions"]*100
df["branch_pct"] = df["branches"] / df["instructions"] * 100
df["jump_pct"] = df["jumps"] / df["instructions"] * 100
#if branches is 0, then replace it with NAN to make it undefined
df["taken_pct"] = df["branches_taken"] / df["branches"].replace(0, float("nan")) * 100
df["upper_pct"] = df["upper_immediate"] / df["instructions"] * 100
df["other_pct"] = df["other_ops"] / df["instructions"] * 100

cycles_table = df.pivot(
    index="program",
    columns="optimization",
    values="cycles"
)

cycles_table.plot(
    kind="bar",
    figsize=(12, 6),
    rot=0
)

plt.title("Impact of GCC Optimization on RV32I Execution Cycles")
plt.xlabel("Benchmark")
plt.ylabel("Execution Cycles")
plt.legend(title="GCC Optimization")
plt.grid(axis="y", alpha=0.3)
plt.yscale("log")
plt.tight_layout()

plt.savefig("execution_cycles.png", dpi=300)
plt.show()

speedup = cycles_table.rdiv(
    cycles_table["-O0"],
    axis=0
)
speedup.plot(
    kind="bar",
    figsize=(12, 6),
    rot=0
)

plt.axhline(y=1, color="black", linestyle="--", alpha=0.6)

plt.title("RV32I Execution Speedup Relative to -O0")
plt.xlabel("Benchmark")
plt.ylabel("Speedup (×)")
plt.legend(title="GCC Optimization")
plt.grid(axis="y", alpha=0.3)
plt.tight_layout()

plt.savefig("speedup.png", dpi=300)
plt.show()