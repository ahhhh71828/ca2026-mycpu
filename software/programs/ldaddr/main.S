// SPDX-License-Identifier: MIT
// T4 Q2: the sequence load-nop-store (address), `lw a1, 8(t2); nop; sw t1, 4(a1)`, in a loop
// of 1000 iterations. The store's address comes from the load, two instructions earlier.
// t2 = the address of cell, and cell + 8 holds that same address, so the store writes 7 to
// cell + 4 in every iteration. The loop counter is decremented first, so the branch reads a value
// three instructions old and makes no stall of its own. main checks the stored word and
// returns 0.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    li      t1, 7
    la      t2, cell
    sw      t2, 8(t2)
    li      t0, 1000
    nop
    nop
    nop
    nop
loop:
    addi    t0, t0, -1
    lw      a1, 8(t2)
    nop
    sw      t1, 4(a1)
    bnez    t0, loop
    nop
    nop
    nop
    nop
    lw      a0, 4(t2)
    li      a1, 7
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
    .word 9, 0, 0, 0

    .section .rodata
message:
    .string "ldaddr: 1000 iterations"
