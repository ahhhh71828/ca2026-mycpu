// SPDX-License-Identifier: MIT
// quiz-sine: write the routines of Problem D of the quiz here, in RV32I
// assembly. The contracts are in quiz-sine.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.
// The harness gives no table: the coefficients A, B and C of quiz_sinq are yours
// to derive and to place (quiz-sine.h says how), and so is Q = 1024.

// B and C from A = 51421, A - B + C = 2^15 and A - 3B + 5C = 0:
// B = A + C - 2^15 = 18653 + C, then 51421 - 3 * 18653 + 2C = 0, so C = 2269
// and B = 20922.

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

    .globl quiz_f32_to_bf16
    .type quiz_f32_to_bf16, @function
quiz_f32_to_bf16:               # a0 = the BF16 pattern of the binary32 pattern a0 (no NaN)
    lui     t0, 0x8             # w = u + 0x8000
    add     a0, a0, t0
    srli    t0, a0, 16          # w - bit 16 of w: on a tie (low half of w zero) that
    andi    t0, t0, 1           # takes back the round up when the kept part is even;
    sub     a0, a0, t0          # otherwise it does not change the top half
    srli    a0, a0, 16
    ret
    .size quiz_f32_to_bf16, .-quiz_f32_to_bf16

    .globl quiz_fold
    .type quiz_fold, @function
quiz_fold:                      # a0 = r (0 to Q), a1 = 1 when the sine of the angle a0 is negative
    srli    a1, a0, 11          # neg = the half turn bit
    andi    a1, a1, 1
    andi    a0, a0, 0x7ff       # p = angle mod 2Q
    li      t0, 1024
    bleu    a0, t0, 1f
    sub     a0, t0, a0          # 2Q - p = (Q - p) + Q
    addi    a0, a0, 1024
1:  ret
    .size quiz_fold, .-quiz_fold

    .globl quiz_mulq15
    .type quiz_mulq15, @function
quiz_mulq15:                    # a0 = (a0 * a1) >> 15, unsigned, the product below 2^32
    bgeu    a0, a1, 1f          # the smaller one is the multiplier
    mv      t0, a0
    mv      a0, a1
    mv      a1, t0
1:  mv      t0, a0
    li      a0, 0
    beqz    a1, 9f
    MUL4
9:  srli    a0, a0, 15
    ret
    .size quiz_mulq15, .-quiz_mulq15

    .globl quiz_sinq
    .type quiz_sinq, @function
quiz_sinq:                      # a0 = P(x / Q) in Q15, x = a0 from 0 to Q
    mv      t6, ra              # quiz_mulq15 keeps a2, a3, t3 and t6
    slli    a0, a0, 5           # u = x * 2^15 / Q
    mv      a2, a0
    mv      a1, a0
    jal     quiz_mulq15         # u2 = (u * u) >> 15
    mv      a3, a0
    li      a1, 2269            # C
    jal     quiz_mulq15
    li      t3, 20922           # t = B - ((C * u2) >> 15)
    sub     a1, t3, a0
    mv      a0, a3
    jal     quiz_mulq15
    li      t3, 51421           # t = A - ((u2 * t) >> 15)
    sub     a1, t3, a0
    mv      a0, a2
    jal     quiz_mulq15         # p = (u * t) >> 15
    jr      t6
    .size quiz_sinq, .-quiz_sinq
