mTB = ADDI_tb

.PHONY: test
test:
	iverilog -g2012 -Wall -s $(TB) -o sims/$(TB)_sim -f sources.f
	vvp sims/$(TB)_sim