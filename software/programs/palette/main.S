// SPDX-License-Identifier: MIT
// T5 Q3: stores to a VGA palette entry against stores to the RAM. Two loops of 1000 iterations,
// each with 4 stores in a row: loop D stores to palette entry 1 (VGA base + VGA_PALETTE + 4),
// loop R to a word of the RAM. The loop counter is decremented first, so the branch makes no
// stall of its own. main checks that the palette entry reads back what was stored (bits 23:0) and
// returns 0.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    li      t3, 0x20000000      // VGA_BASE: t3, a temporary, so main saves nothing
    la      t2, cell
    li      a1, 0x123456
    li      t0, 1000
    nop
    nop
    nop
    nop
loop_d:
    addi    t0, t0, -1
    sw      a1, 0x44(t3)        // VGA_PALETTE + 4: entry 1
    sw      a1, 0x44(t3)
    sw      a1, 0x44(t3)
    sw      a1, 0x44(t3)
    bnez    t0, loop_d
    nop
    nop
    nop
    nop
    li      t0, 1000
    nop
    nop
    nop
    nop
loop_r:
    addi    t0, t0, -1
    sw      a1, 0(t2)
    sw      a1, 0(t2)
    sw      a1, 0(t2)
    sw      a1, 0(t2)
    bnez    t0, loop_r
    nop
    nop
    nop
    nop
    lw      a0, 0x44(t3)
    bne     a0, a1, fail
    la      a0, message
    call    puts
    li      a0, 0
    j       out
fail:
    li      a0, 1
out:
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .data
    .balign 16
cell:
    .word 0, 0, 0, 0

    .section .rodata
message:
    .string "palette: 4000 stores to each"
