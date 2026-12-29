
OUTPUT_ARCH(riscv)
ENTRY(main)

MEMORY
{
    IMEM (rx)  : ORIGIN = 0x00000000, LENGTH = 1K
    DMEM (rw)  : ORIGIN = 0x00000400, LENGTH = 1K
}

SECTIONS
{
    .text :
    {
        *(.text.start)
        *(.text*)
        *(.rodata*)
    } > IMEM

    .data :
    {
        *(.data*)
        *(.sdata*)
    } > DMEM

    .bss :
    {
        *(.bss*)
        *(.sbss*)
        *(COMMON)
    } > DMEM
}
