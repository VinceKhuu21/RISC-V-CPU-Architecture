# Variables
# ?= assign this value only if the variable isnt defined(default basically)
TB ?= Programs_tb
# 00 is the optimization level
OPT ?= -O0

#terminal command names for convienence
CC = riscv-none-elf-gcc
OBJCOPY = riscv-none-elf-objcopy
OBJDUMP = riscv-none-elf-objdump

#Compiler args
#-march=rv32i sets architecture
#-mabi=ilp32 how many bits, and convewntions established
#-freestanding, run GCC everything where a standard os and library isnt garaunteed
#-nostdlib no startup files or lib
CFLAGS = -march=rv32i -mabi=ilp32 $(OPT) -ffreestanding -nostdlib

#.PHONY forces it run the file no matter if its up to date or doesnt exist
.PHONY: all compile hex sim run dump

#no command so it runs by default
all: run

# Compile C and startup assembly
#-T is where link script is
#-o is output
compile:

	$(CC) $(CFLAGS) -T Programs/link.ld Programs/test.S Programs/main.c -o Programs/main.elf

# Convert ELF to HEX
#run compile dependancy before executing hex 
#-O verilog is the format, width=4 is to group data into 4 byte words, -j.text extract executable code
hex: compile
	$(OBJCOPY) -O verilog --verilog-data-width=4 -j .text Programs/main.elf Programs/programs.hex

# Compile SystemVerilog, self explanatory 
sim:
	iverilog -g2012 -Wall -s $(TB) -o sims/$(TB)_sim -f sources.f

# Run simulation
#run everything but dump, since there are hex and sim as dependancies which run pretty much everything
run: hex sim

	vvp sims/$(TB)_sim

# View assembly
#-d disassembles, -M options for it, no-alias(display actual code, no pseudo), numeric(display numeric registers)
dump: compile
	$(OBJDUMP) -d -M no-aliases,numeric Programs/main.elf