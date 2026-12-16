.text
.section .text.bootstrap
.global _bootstrap

_bootstrap:
    // setup stack
    ldr r13, =hw_wram_stack_addr
    ldr r13, [r13]

    mov r0, sp
    mov r1, lr
    b main

.balign 4
hw_wram_stack_addr:
    .long 0x03007F00

vram_addr:
    .long 0x06000000

reg_dispcnt_addr:
    .long 0x04000000

reg_dispcnt_config:
    .word 0x0403
