OUTPUT_FORMAT("elf32-littlearm","elf32-bigarm","elf32-littlearm")
OUTPUT_ARCH(arm)
ENTRY(_bootstrap)

MEMORY {
    rom (rx) : ORIGIN = 0x080000c0, LENGTH = 32M
}

SECTIONS {
    /* Force the origin to be at the start of the ROM */
    . = ORIGIN(rom);

    __rom_start = .;

    .text : {
        KEEP(*(.text.bootstrap));
        KEEP(*(.text));
    } > rom

    .rodata : {
        KEEP(*(.rodata));
    } > rom

    __rom_end = .;
}

__text_size = SIZEOF(.text);
__rodata_size = SIZEOF(.rodata);
