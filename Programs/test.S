.section .text.start
.global _start

_start:
    li sp, 512
    call main
    ecall

halt:
    j halt