// SPDX-License-Identifier: MIT
// quiz-nn: write the routines of Problem E of the quiz here, in RV32I assembly.
// The contracts are in quiz-nn.h; the checks in main.c say what each routine
// must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// quiz_states (the array of states) is defined by main.c: use
// lui/addi with %hi(quiz_states) and %lo(quiz_states). The tables of the network
// come in through the pointer in a1 of quiz_net.

// MUL4: a0 += t0 * a1 by shift and add, four bits of a1 a turn, until a1 is 0;
// t0 is shifted and t1 is scratch, nothing else is touched.
    .macro MUL4
201: andi    t1, a1, 1
    beqz    t1, 202f
    add     a0, a0, t0
202: slli    t0, t0, 1
    andi    t1, a1, 2
    beqz    t1, 203f
    add     a0, a0, t0
203: slli    t0, t0, 1
    andi    t1, a1, 4
    beqz    t1, 204f
    add     a0, a0, t0
204: slli    t0, t0, 1
    andi    t1, a1, 8
    beqz    t1, 205f
    add     a0, a0, t0
205: slli    t0, t0, 1
    srli    a1, a1, 4
    bnez    a1, 201b
    .endm

    .text

    .globl quiz_rank
    .type quiz_rank, @function
quiz_rank:                      # a0 = p * 1197 + o, p = a0, o = a1
    slli    t0, a0, 3           # 1197 = 19 * 63, 19 = 2 * 9 + 1
    add     t0, t0, a0          # 9p
    slli    t0, t0, 1
    add     t0, t0, a0          # 19p
    slli    a0, t0, 6
    sub     a0, a0, t0          # 63 * 19p
    add     a0, a0, a1
    ret
    .size quiz_rank, .-quiz_rank

    .globl quiz_slot
    .type quiz_slot, @function
quiz_slot:                      # a0 = quiz_states + 130 * i, i = a0
    slli    t0, a0, 7           # 130i = 128i + 2i
    slli    a0, a0, 1
    add     a0, a0, t0
    lui     t0, %hi(quiz_states)
    add     a0, a0, t0
    addi    a0, a0, %lo(quiz_states)
    ret
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)
    lui     t0, %hi(quiz_states)
    addi    t0, t0, %lo(quiz_states)
    slli    t1, a0, 7           # dst + 130 * a0
    slli    a0, a0, 1
    add     a0, a0, t1
    add     a0, a0, t0
    slli    t1, a1, 7           # src + 130 * a1
    slli    a1, a1, 1
    add     a1, a1, t1
    add     a1, a1, t0
    lw      t0, 0(a1)
    lw      t1, 4(a1)
    lw      t2, 8(a1)
    lw      t3, 12(a1)
    lw      t4, 16(a1)
    lw      t5, 20(a1)
    lw      t6, 24(a1)
    lw      a2, 28(a1)
    lw      a3, 32(a1)
    lw      a4, 36(a1)
    lw      a5, 40(a1)
    lw      a6, 44(a1)
    lw      a7, 48(a1)
    sw      t0, 0(a0)
    sw      t1, 4(a0)
    sw      t2, 8(a0)
    sw      t3, 12(a0)
    sw      t4, 16(a0)
    sw      t5, 20(a0)
    sw      t6, 24(a0)
    sw      a2, 28(a0)
    sw      a3, 32(a0)
    sw      a4, 36(a0)
    sw      a5, 40(a0)
    sw      a6, 44(a0)
    sw      a7, 48(a0)
    lw      t0, 52(a1)
    lw      t1, 56(a1)
    lw      t2, 60(a1)
    lw      t3, 64(a1)
    lw      t4, 68(a1)
    lw      t5, 72(a1)
    lw      t6, 76(a1)
    lw      a2, 80(a1)
    lw      a3, 84(a1)
    lw      a4, 88(a1)
    lw      a5, 92(a1)
    lw      a6, 96(a1)
    lw      a7, 100(a1)
    sw      t0, 52(a0)
    sw      t1, 56(a0)
    sw      t2, 60(a0)
    sw      t3, 64(a0)
    sw      t4, 68(a0)
    sw      t5, 72(a0)
    sw      t6, 76(a0)
    sw      a2, 80(a0)
    sw      a3, 84(a0)
    sw      a4, 88(a0)
    sw      a5, 92(a0)
    sw      a6, 96(a0)
    sw      a7, 100(a0)
    lw      t0, 104(a1)
    lw      t1, 108(a1)
    lw      t2, 112(a1)
    lw      t3, 116(a1)
    lw      t4, 120(a1)
    lw      t5, 124(a1)
    sw      t0, 104(a0)
    sw      t1, 108(a0)
    sw      t2, 112(a0)
    sw      t3, 116(a0)
    sw      t4, 120(a0)
    sw      t5, 124(a0)
    lh      t0, 128(a1)
    sh      t0, 128(a0)
    ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096
    srai    t2, a1, 31          # b < 0: multiply by -b, then negate
    xor     a1, a1, t2
    sub     a1, a1, t2
    mv      t0, a0
    li      a0, 0
    beqz    a1, 9f
    MUL4
9:  xor     a0, a0, t2
    sub     a0, a0, t2
    ret
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1
    mv      t6, ra              # quiz_mul16 touches a0, a1, t0, t1, t2 only
    mv      a2, a0              # u
    mv      a3, a1              # &W[j]
    addi    a4, a1, 16          # &W[8]: the end
    addi    a6, a1, 50          # TAB
    lh      a5, 48(a1)          # acc = B2 * 4096
    slli    a5, a5, 12
1:  lh      a0, 0(a3)           # z = ((W[j] * u) >> 12) + B[j]
    mv      a1, a2
    jal     quiz_mul16
    srai    a0, a0, 12
    lh      t3, 16(a3)
    add     a0, a0, t3
    lui     t3, 0x4             # t = z + 16384, clamped to 0..32767
    add     a0, a0, t3
    bgez    a0, 2f
    li      a0, 0
2:  srli    t3, a0, 15
    beqz    t3, 3f
    li      a0, 32767
3:  srli    t4, a0, 10          # i = t >> 10, f = t & 1023
    andi    a1, a0, 1023
    slli    t4, t4, 1
    add     t4, t4, a6
    lh      t3, 0(t4)           # tab[i]
    lh      a0, 2(t4)
    sub     a0, a0, t3          # (tab[i + 1] - tab[i]) * f
    jal     quiz_mul16
    srai    a0, a0, 10
    add     a1, a0, t3          # act
    lh      a0, 32(a3)          # acc += V[j] * act
    jal     quiz_mul16
    add     a5, a5, a0
    addi    a3, a3, 2
    bne     a3, a4, 1b
    srai    a0, a5, 12
    jr      t6
    .size quiz_net, .-quiz_net

    .globl quiz_dfs
    .type quiz_dfs, @function
quiz_dfs:                       # a0 = sum over m = n..0 of (x ^ m), n = a0, x = a1
    li      a2, 0               # a2: the sum of the levels above
.Ldfs:
    xor     t0, a0, a1          # this level: x ^ m
    add     a2, a2, t0
    beqz    a0, 1f
    addi    sp, sp, -16         # a frame for the level below: ra
    sw      ra, 0(sp)
    addi    a0, a0, -1
    jal     .Ldfs
    lw      ra, 0(sp)
    addi    sp, sp, 16
    ret
1:  mv      a0, a2
    ret
    .size quiz_dfs, .-quiz_dfs
