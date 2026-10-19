OUTPUT_FORMAT(elf32-i386)
SECTIONS {
 .primary 0 : { *(.primary) }
 .text : { *(.text) }
 .extra 0x9790 : { *(.extra) }
 .warm 0xaa10 : { *(.warm) }
 .extension 0xd400 : { *(.extension) }
 /DISCARD/ : { *(.data) *(.bss) }
}
