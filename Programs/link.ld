/*
 * The compiler does not know the final addresses of _start or main.
 * Write the resolved address of _start into the ELF entry point.
 */
ENTRY(_start)

SECTIONS
{
    /*
     * Set the linker's location counter to address 0.
     * This matches the CPU's reset PC.
     */
    . = 0x00000000;

    .text : {
        /*
         * The wildcard (*) matches all input object files.
         * Place the .text.start section from start.S first.
         */
        *(.text.start)

        /* Collect all remaining code sections. */
        *(.text*)
    }
}