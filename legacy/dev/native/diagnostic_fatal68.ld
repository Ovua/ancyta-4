OUTPUT_FORMAT(elf32-i386)
ENTRY(diag_install68)
SECTIONS {
 .report 0x0da0 : { *(.report) }
 .trap 0x3e00 : { *(.text) }
 .aux 0xfe80 : { *(.aux) }
 /DISCARD/ : { *(.data) *(.bss) *(.comment) }
}
ASSERT(SIZEOF(.report) <= 0x120, "reporter exceeds F000:0DA0..0EBF")
ASSERT(SIZEOF(.trap) <= 0x140, "trap code exceeds F000:3E00..3F3F")
ASSERT(SIZEOF(.aux) <= 0x80, "LCD writer/data exceeds F000:FE80..FEFF")
