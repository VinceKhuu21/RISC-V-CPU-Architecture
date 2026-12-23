//Put code into special exec section
.section .text.start
//Start symbol is visible globally
.global _start

//Linker literally tells you how the main.c and the assembly links up and uses each other
//Label
_start:
    //Init the stack pointer, theres 128 instruction slots, so 128*4
    li sp, 512
    //Jump to the main() and save return add
    call main
    //Execution environment
    ecall
    //Infinite fallback loop, j halt jumps back to halt:
    //Needed to stall program after instructions done, if this wasnt here it would keep running and 
    //Have unintended memory errors
halt:
    j halt