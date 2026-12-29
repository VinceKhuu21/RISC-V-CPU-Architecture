import subprocess
import pandas as pd

# GCC optimization levels
optimizations = ["-O0", "-O1", "-O2", "-O3", "-Os"]

# Program configurations
programs = [
    {"program": "BubbleSort",         "input": 16, "input2": 0,  "expected": 1},
    {"program": "RecursiveFibonacci", "input": 10, "input2": 0,  "expected": 55},
    {"program": "Fibonacci",          "input": 10, "input2": 0,  "expected": 55},
    {"program": "ArraySum",           "input": 16, "input2": 0,  "expected": 136},
    {"program": "BinarySearch",       "input": 16, "input2": 16, "expected": 15},
    {"program": "GCD",                "input": 48, "input2": 18, "expected": 6}
]

# Recognized numerical outputs from SystemVerilog
metrics = [
    "CYCLES",
    "INSTRUCTIONS",
    "LOADS",
    "STORES",
    "BRANCHES",
    "BRANCHES_TAKEN",
    "JUMPS",
    "ALU_OPS",
    "UPPER_IMMEDIATE",
    "OTHER_OPS",
    "RETURN_VALUE",
    "TRAP_CAUSE"
]

# Store one dictionary per simulation
rows = []

total = len(programs) * len(optimizations)
count = 0

# Iterate through every program
for config in programs:

    # Test every optimization level
    for opt in optimizations:

        count += 1

        print(f"[{count}/{total}] Running {config['program']} {opt}")

        # Execute Makefile
        result = subprocess.run(
            [
                "mingw32-make",
                f"PROGRAM={config['program']}",
                f"INPUT={config['input']}",
                f"INPUT2={config['input2']}",
                f"EXPECTED={config['expected']}",
                f"OPT={opt}"
            ],
            capture_output=True,
            text=True,
            timeout=120
        )

        # Stop if compilation or simulation fails
        if result.returncode != 0:
            print(result.stdout)
            print(result.stderr)
            raise RuntimeError(
                f"Simulation failed: {config['program']} {opt}"
            )

        # Create dictionary for current simulation
        stats = {
            "program": config["program"],
            "input": config["input"],
            "input2": config["input2"],
            "expected": config["expected"],
            "optimization": opt
        }

        # Extract performance counters
        for line in result.stdout.splitlines():

            if "=" not in line:
                continue

            key, value = line.split("=", 1)

            key = key.strip()
            value = value.strip()

            # Only accept recognized measurements
            if key in metrics:
                stats[key.lower()] = int(value)

            elif key == "STATUS":
                stats["status"] = value

        # Verify all counters were received
        for metric in metrics:
            if metric.lower() not in stats:
                raise ValueError(f"Missing metric: {metric}")

        # Ensure testbench actually verified the result
        if stats.get("status") != "PASS":
            raise RuntimeError(
                f"Verification failed: {config['program']} {opt}"
            )

        # Append completed simulation results
        rows.append(stats)

        print(f"PASS | Cycles: {stats['cycles']}")

print("All simulations completed successfully!")

# Convert list of dictionaries into DataFrame
df = pd.DataFrame(rows)

print(df)

# Export measurements
df.to_csv("results.csv", index=False)