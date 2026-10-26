OUTPUT_FORMAT(elf32-i386)
SECTIONS {
 .diag_entry 0x07c8 : SUBALIGN(1) { *(.diag_entry) }
 .diag_text1 0x09ab : SUBALIGN(1) { *(.diag_text1) }
 .diag_text2 0x0aa3 : SUBALIGN(1) { *(.diag_text2) }
 .diag_errors1 0x0bac : SUBALIGN(1) { *(.diag_errors1) }
 .diag_table 0x0c55 : SUBALIGN(1) { *(.diag_table) }
 .diag_errors2 0x0cb8 : SUBALIGN(1) { *(.diag_errors2) }
 .diag_stages 0x0d3a : SUBALIGN(1) { *(.diag_stages) }
 .diag_verify 0x3f42 : SUBALIGN(1) { *(.diag_verify) }
 .diag_marker 0xff74 : SUBALIGN(1) { *(.diag_marker) }
 ASSERT(SIZEOF(.diag_entry)<=0x38,"diag entry overflow")
 ASSERT(SIZEOF(.diag_text1)<=0x55,"diag text1 overflow")
 ASSERT(SIZEOF(.diag_text2)<=0x5d,"diag text2 overflow")
 ASSERT(SIZEOF(.diag_errors1)<=0x54,"diag errors1 overflow")
 ASSERT(SIZEOF(.diag_table)<=0x2b,"diag table overflow")
 ASSERT(SIZEOF(.diag_errors2)<=0x48,"diag errors2 overflow")
 ASSERT(SIZEOF(.diag_stages)<=0x46,"diag stages overflow")
 ASSERT(SIZEOF(.diag_verify)<=0xae,"diag verify overflow")
 ASSERT(SIZEOF(.diag_marker)<=0x7c,"diag marker overflow")
 /DISCARD/ : SUBALIGN(1) { *(.text) *(.data) *(.bss) }
}
