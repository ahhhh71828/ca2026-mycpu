// SPDX-License-Identifier: MIT
// T4 Q3: two loops of 1000 iterations that read mhpmcounter7 with csrr in every iteration.
// Loop A only reads it. Loop B adds the value to a sum in the next instruction, a younger
// instruction that reads the csrr's result. mhpmevent7 resets to 0 ("no event") and only
// bench_mark_start programs the events, which this program does not call, so every csrr reads 0;
// the cycles do not depend on the value. The loop counter is decremented first, so the branch
// makes no stall of its own. The output does not depend on the counter: main prints a fixed
// line and returns 0.
//
// Every program is built for every ARCH, also without Zicsr, where this one is never run: the two
// csrr are assembled with Zicsr enabled locally, as in programs/perf.

    .text
    .globl main
    .type main, @function
main:
    addi    sp, sp, -16
    sw      ra, 12(sp)
    li      t0, 1000
    nop
    nop
    nop
    nop
loop_a:
    addi    t0, t0, -1
    .option push
    .option arch, +zicsr
    csrr    a0, mhpmcounter7
    .option pop
    bnez    t0, loop_a
    nop
    nop
    nop
    nop
    li      t0, 1000
    li      a1, 0
    nop
    nop
    nop
    nop
loop_b:
    addi    t0, t0, -1
    .option push
    .option arch, +zicsr
    csrr    a0, mhpmcounter7
    .option pop
    add     a1, a1, a0
    bnez    t0, loop_b
    nop
    nop
    nop
    nop
    la      a0, message
    call    puts
    li      a0, 0
    lw      ra, 12(sp)
    addi    sp, sp, 16
    ret
    .size main, . - main

    .section .rodata
message:
    .string "csrloop: 2 loops of 1000"
