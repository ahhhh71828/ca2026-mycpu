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

// The products are unrolled shift and add: bit k of the multiplier, when it is set,
// adds the multiplicand << k. The mask of each bit is made two bits ahead, so that no
// branch waits for its operand on a pipeline, and every four bits the code leaves once
// the bits of the multiplier that are left are all zero.

    .text

    .globl quiz_f32_to_bf16
    .type quiz_f32_to_bf16, @function
quiz_f32_to_bf16:               # a0 = the BF16 pattern of the binary32 pattern a0 (no NaN)
    # (u + 0x7FFF + the lowest kept bit) >> 16, as (u - 1) + 0x8000 + bit 16 of u:
    # two short chains instead of one long one, for a core without forwarding.
    srli    t1, a0, 16
    lui     t0, 0x8
    addi    a0, a0, -1
    andi    t1, t1, 1
    add     a0, a0, t0
    add     a0, a0, t1
    srli    a0, a0, 16
    ret
    .size quiz_f32_to_bf16, .-quiz_f32_to_bf16

    .globl quiz_fold
    .type quiz_fold, @function
quiz_fold:                      # a0 = r (0 to Q), a1 = 1 when the sine of the angle a0 is negative
    li      t0, 1024            # Q, made first: the branch does not wait for it
    srli    a1, a0, 11          # neg = the half turn bit
    andi    a0, a0, 0x7ff       # p = angle mod 2Q
    andi    a1, a1, 1
    bleu    a0, t0, 1f
    sub     a0, t0, a0          # 2Q - p = (Q - p) + Q
    addi    a0, a0, 1024
1:  ret
    .size quiz_fold, .-quiz_fold

    .globl quiz_mulq15
    .type quiz_mulq15, @function
quiz_mulq15:                    # a0 = (a0 * a1) >> 15, unsigned, the product below 2^32
    bgeu    a0, a1, 1f          # the smaller one is the multiplier: below 2^16
    mv      t0, a0
    mv      a0, a1
    mv      a1, t0
1:
    srli    t6, a1, 11
    andi    t1, a1, 0x1
    andi    t2, a1, 0x2
    li      t0, 0
    beqz    t1, 70f
    add     t0, t0, a0
70:
    andi    t3, a1, 0x4
    beqz    t2, 71f
    slli    t4, a0, 1
    add     t0, t0, t4
71:
    andi    t1, a1, 0x8
    beqz    t3, 72f
    slli    t4, a0, 2
    add     t0, t0, t4
72:
    andi    t2, a1, 0x10
    andi    t5, a1, -16
    beqz    t1, 73f
    slli    t4, a0, 3
    add     t0, t0, t4
73:
    andi    t3, a1, 0x20
    beqz    t5, 9f
    beqz    t2, 74f
    slli    t4, a0, 4
    add     t0, t0, t4
74:
    andi    t1, a1, 0x40
    beqz    t3, 75f
    slli    t4, a0, 5
    add     t0, t0, t4
75:
    andi    t2, a1, 0x80
    beqz    t1, 76f
    slli    t4, a0, 6
    add     t0, t0, t4
76:
    andi    t3, a1, 0x100
    andi    t5, a1, -256
    beqz    t2, 77f
    slli    t4, a0, 7
    add     t0, t0, t4
77:
    andi    t1, a1, 0x200
    beqz    t5, 9f
    beqz    t3, 78f
    slli    t4, a0, 8
    add     t0, t0, t4
78:
    andi    t2, a1, 0x400
    beqz    t1, 79f
    slli    t4, a0, 9
    add     t0, t0, t4
79:
    andi    t3, t6, 0x1
    beqz    t2, 710f
    slli    t4, a0, 10
    add     t0, t0, t4
710:
    andi    t1, t6, 0x2
    andi    t5, t6, -2
    beqz    t3, 711f
    slli    t4, a0, 11
    add     t0, t0, t4
711:
    andi    t2, t6, 0x4
    beqz    t5, 9f
    beqz    t1, 712f
    slli    t4, a0, 12
    add     t0, t0, t4
712:
    andi    t3, t6, 0x8
    beqz    t2, 713f
    slli    t4, a0, 13
    add     t0, t0, t4
713:
    andi    t1, t6, 0x10
    beqz    t3, 714f
    slli    t4, a0, 14
    add     t0, t0, t4
714:
    beqz    t1, 715f
    slli    t4, a0, 15
    add     t0, t0, t4
715:
9:  srli    a0, t0, 15
    ret
    .size quiz_mulq15, .-quiz_mulq15

    .globl quiz_sinq
    .type quiz_sinq, @function
quiz_sinq:                      # a0 = P(x / Q) in Q15, x = a0 from 0 to Q
    # u = 32x, so u2 = (u * u) >> 15 = (x * x) >> 5 and p = (u * t) >> 15 = (x * t) >> 10
    andi    t1, a0, 0x1
    andi    t2, a0, 0x2
    li      t0, 0
    beqz    t1, 70f
    add     t0, t0, a0
70:
    andi    t3, a0, 0x4
    beqz    t2, 71f
    slli    t4, a0, 1
    add     t0, t0, t4
71:
    andi    t1, a0, 0x8
    beqz    t3, 72f
    slli    t4, a0, 2
    add     t0, t0, t4
72:
    andi    t2, a0, 0x10
    andi    t5, a0, -16
    beqz    t1, 73f
    slli    t4, a0, 3
    add     t0, t0, t4
73:
    andi    t3, a0, 0x20
    beqz    t5, 2f
    beqz    t2, 74f
    slli    t4, a0, 4
    add     t0, t0, t4
74:
    andi    t1, a0, 0x40
    beqz    t3, 75f
    slli    t4, a0, 5
    add     t0, t0, t4
75:
    andi    t2, a0, 0x80
    beqz    t1, 76f
    slli    t4, a0, 6
    add     t0, t0, t4
76:
    andi    t3, a0, 0x100
    andi    t5, a0, -256
    beqz    t2, 77f
    slli    t4, a0, 7
    add     t0, t0, t4
77:
    andi    t1, a0, 0x200
    beqz    t5, 2f
    beqz    t3, 78f
    slli    t4, a0, 8
    add     t0, t0, t4
78:
    andi    t2, a0, 0x400
    beqz    t1, 79f
    slli    t4, a0, 9
    add     t0, t0, t4
79:
    beqz    t2, 710f
    slli    t4, a0, 10
    add     t0, t0, t4
710:
2:  srli    a2, t0, 5           # u2, 0 to 32768
    slli    t1, a2, 11          # C * u2, C = 2269 = 2^11 + 2^8 - 2^5 - 2^2 + 1
    slli    t2, a2, 8
    slli    t3, a2, 5
    slli    t4, a2, 2
    li      t5, 20922           # B
    add     t1, t1, t2
    add     t3, t3, t4
    sub     t1, t1, t3
    add     t1, t1, a2
    srli    t1, t1, 15
    sub     a1, t5, t1          # t = B - ((C * u2) >> 15)
    srli    t6, a2, 11
    andi    t1, a2, 0x1
    andi    t2, a2, 0x2
    li      t0, 0
    beqz    t1, 80f
    add     t0, t0, a1
80:
    andi    t3, a2, 0x4
    beqz    t2, 81f
    slli    t4, a1, 1
    add     t0, t0, t4
81:
    andi    t1, a2, 0x8
    beqz    t3, 82f
    slli    t4, a1, 2
    add     t0, t0, t4
82:
    andi    t2, a2, 0x10
    andi    t5, a2, -16
    beqz    t1, 83f
    slli    t4, a1, 3
    add     t0, t0, t4
83:
    andi    t3, a2, 0x20
    beqz    t5, 3f
    beqz    t2, 84f
    slli    t4, a1, 4
    add     t0, t0, t4
84:
    andi    t1, a2, 0x40
    beqz    t3, 85f
    slli    t4, a1, 5
    add     t0, t0, t4
85:
    andi    t2, a2, 0x80
    beqz    t1, 86f
    slli    t4, a1, 6
    add     t0, t0, t4
86:
    andi    t3, a2, 0x100
    andi    t5, a2, -256
    beqz    t2, 87f
    slli    t4, a1, 7
    add     t0, t0, t4
87:
    andi    t1, a2, 0x200
    beqz    t5, 3f
    beqz    t3, 88f
    slli    t4, a1, 8
    add     t0, t0, t4
88:
    andi    t2, a2, 0x400
    beqz    t1, 89f
    slli    t4, a1, 9
    add     t0, t0, t4
89:
    andi    t3, t6, 0x1
    beqz    t2, 810f
    slli    t4, a1, 10
    add     t0, t0, t4
810:
    andi    t1, t6, 0x2
    andi    t5, t6, -2
    beqz    t3, 811f
    slli    t4, a1, 11
    add     t0, t0, t4
811:
    andi    t2, t6, 0x4
    beqz    t5, 3f
    beqz    t1, 812f
    slli    t4, a1, 12
    add     t0, t0, t4
812:
    andi    t3, t6, 0x8
    beqz    t2, 813f
    slli    t4, a1, 13
    add     t0, t0, t4
813:
    andi    t1, t6, 0x10
    beqz    t3, 814f
    slli    t4, a1, 14
    add     t0, t0, t4
814:
    beqz    t1, 815f
    slli    t4, a1, 15
    add     t0, t0, t4
815:
3:  srli    t0, t0, 15
    li      t1, 51421           # A
    sub     a1, t1, t0          # t = A - ((u2 * t) >> 15)
    andi    t1, a0, 0x1
    andi    t2, a0, 0x2
    li      t0, 0
    beqz    t1, 90f
    add     t0, t0, a1
90:
    andi    t3, a0, 0x4
    beqz    t2, 91f
    slli    t4, a1, 1
    add     t0, t0, t4
91:
    andi    t1, a0, 0x8
    beqz    t3, 92f
    slli    t4, a1, 2
    add     t0, t0, t4
92:
    andi    t2, a0, 0x10
    andi    t5, a0, -16
    beqz    t1, 93f
    slli    t4, a1, 3
    add     t0, t0, t4
93:
    andi    t3, a0, 0x20
    beqz    t5, 4f
    beqz    t2, 94f
    slli    t4, a1, 4
    add     t0, t0, t4
94:
    andi    t1, a0, 0x40
    beqz    t3, 95f
    slli    t4, a1, 5
    add     t0, t0, t4
95:
    andi    t2, a0, 0x80
    beqz    t1, 96f
    slli    t4, a1, 6
    add     t0, t0, t4
96:
    andi    t3, a0, 0x100
    andi    t5, a0, -256
    beqz    t2, 97f
    slli    t4, a1, 7
    add     t0, t0, t4
97:
    andi    t1, a0, 0x200
    beqz    t5, 4f
    beqz    t3, 98f
    slli    t4, a1, 8
    add     t0, t0, t4
98:
    andi    t2, a0, 0x400
    beqz    t1, 99f
    slli    t4, a1, 9
    add     t0, t0, t4
99:
    beqz    t2, 910f
    slli    t4, a1, 10
    add     t0, t0, t4
910:
4:  srli    a0, t0, 10
    ret
    .size quiz_sinq, .-quiz_sinq
