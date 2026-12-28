import subprocess
import pandas as pd

#searches
size = 16
#5 optimizations
optimizations = ["-O0", "-O1", "-O2", "-O3", "-Os"]

#6 programs
programNames = ["BubbleSort", "RecursiveFibonacci", "Fibonacci", "ArraySum", "BinarySort", "GCD"]

result = subprocess.run(
    ["mingw32-make", "PROGRAM=","INPUT=","EXPECTED="],
    capture_output=True,
    text=True

)
rows = []
#populate dataframe with results
for program in programNames:
    for opt in optimizations:
        rows.append(){
            "Results": subprocess.run(

                    ["mingw32-make", "PROGRAM=f{program}","INPUT=","EXPECTED="],
                    capture_output=True,
                    text=True

            )
        }


print("Output:", result.stdout)       # Standard output
