# RISC-V-CPU-Architecture

RISC-V Architecture (Single Cycled) study
Implemented 40/40 instructions, working towards RV32I compliance

Ran benchmarks on how GCD, Recursive & Iterative Fibonacci sequence, Bubble Sort, Binary Search, Array Sum would be affected by GCC's optimization levels
Used python + pandas + matlib to display and format data

-In SystemVerilog with Icarus and GTKwave in VScode

Based off - Digital Design and Computer Architecture, RISC-V Edition, Book by David Harris and Sarah Harris
    -Video Lectures: https://www.youtube.com/playlist?list=PLihpcYZvHnUsBJMHoQdI4Lbn2AMYBMOy_
    https://www.youtube.com/playlist?list=PLLiBa0fPYZ26icHJgycB1T5QLUMqYP9To
Documentation from the website
    https://docs.riscv.org/reference/isa/v20260120/unpriv/rv32.html
Holy core's RISC V Cpu course
    https://github.com/0BAB1/HOLY_CORE_COURSE
Green sheet/truth table for instructions
    https://www.cs.sfu.ca/~ashriram/Courses/CS295/assets/notebooks/RISCV/RISCV_GREEN_CARD.pdf
    https://github.com/0BAB1/HOLY_CORE_COURSE/blob/master/user_docs/docs/images/RV32_base_types.png

Quick Note:
The map pkg, decoders, and control resembles holy core's since I built it off of holy core's truthtable sheet https://github.com/0BAB1/HOLY_CORE_COURSE/blob/master/user_docs/docs/images/RV32_base_types.png
and used same method of switch statements with named variables that represent various instructions

Rest of the CPU shouldn't look as close to holy since I made these through looking at single cycle diagrams and lecture vids

TODO:
Automation, better testbenches, documentation etc
