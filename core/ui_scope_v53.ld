OUTPUT_FORMAT(binary)
SECTIONS
{
    . = 0x1D20;
    .all : { *(.entry) *(.text*) *(.rodata*) *(.data*) *(.bss*) *(COMMON) }
    /DISCARD/ : { *(.comment) *(.note*) *(.eh_frame*) }
}
