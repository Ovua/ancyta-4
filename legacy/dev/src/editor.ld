OUTPUT_FORMAT(elf32-i386)
SECTIONS {
 .primary 0 : { *(.primary) }
 .text : { *(.text) }
 .extra 0x9790 : { *(.extra) }
 .spare 0x9f70 : { *(.spare) }
 .warm 0xaa10 : { *(.warm) }
 .extension 0xd400 : { *(.extension) }
 .tail 0xef50 : { *(.tail) }
 /DISCARD/ : { *(.data) *(.bss) }
}
