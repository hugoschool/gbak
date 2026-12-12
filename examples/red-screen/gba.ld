OUTPUT_FORMAT("elf32-littlearm","elf32-bigarm","elf32-littlearm")
OUTPUT_ARCH(arm)
ENTRY(_bootstrap)

MEMORY {
    rom (rx) : ORIGIN = 0x080000c0, LENGTH = 32M
}

SECTIONS {
    .text : {
        KEEP(*(.text.bootstrap));
        KEEP(*(.text));
    } > rom

    .rodata : {
        KEEP(*(.rodata));
    } > rom
}
