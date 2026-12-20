// SPDX-License-Identifier: MIT
// quiz-arith: write the routines of Problem C of the quiz here, in RV32I
// assembly. The contracts are in quiz-arith.h; the checks in main.c say what each
// routine must compute, and `make -C <task> quiz` prints what it costs.
//
// Rules: base RV32I only (no M, no CSR, no ecall: scripts/quiz-check.py reads this
// object file); a0 and a1 carry the arguments and the results; s0 to s11 and sp
// must come back as they were; a routine may call another one of this file.

// CLZ dst, src, ta, tb: dst = the leading zeros of src (src != 0), from the
// byte table below: find the highest byte that is not zero, then look it up.
// ta and tb are scratch; src is kept unless it is dst.
    .macro CLZ dst, src, ta, tb
    srli    \ta, \src, 16
    beqz    \ta, 101f
    srli    \tb, \src, 24
    beqz    \tb, 102f
    lui     \ta, %hi(clz8_table)       # top byte
    add     \ta, \ta, \tb
    lbu     \dst, %lo(clz8_table)(\ta)
    j       104f
102: lui     \tb, %hi(clz8_table)      # byte 2: index src >> 16
    add     \tb, \tb, \ta
    lbu     \dst, %lo(clz8_table)(\tb)
    addi    \dst, \dst, 8
    j       104f
101: srli    \tb, \src, 8
    beqz    \tb, 103f
    lui     \ta, %hi(clz8_table)       # byte 1: index src >> 8
    add     \ta, \ta, \tb
    lbu     \dst, %lo(clz8_table)(\ta)
    addi    \dst, \dst, 16
    j       104f
103: lui     \ta, %hi(clz8_table)      # byte 0
    add     \ta, \ta, \src
    lbu     \dst, %lo(clz8_table)(\ta)
    addi    \dst, \dst, 24
104:
    .endm

    .text

    .globl quiz_mulu
    .type quiz_mulu, @function
quiz_mulu:                      # a0 = a * b modulo 2^32, a = a0, b = a1
    # Unrolled shift and add over the 32 bits of b: a bit that is set adds a << k.
    # The mask of each bit is made two bits ahead, and every four bits the loop
    # leaves once the bits of b that are left are all zero.
    srli    t6, a1, 11
    srli    a2, a1, 22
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
    andi    t2, t6, 0x20
    andi    t5, t6, -32
    beqz    t1, 715f
    slli    t4, a0, 15
    add     t0, t0, t4
715:
    andi    t3, t6, 0x40
    beqz    t5, 9f
    beqz    t2, 716f
    slli    t4, a0, 16
    add     t0, t0, t4
716:
    andi    t1, t6, 0x80
    beqz    t3, 717f
    slli    t4, a0, 17
    add     t0, t0, t4
717:
    andi    t2, t6, 0x100
    beqz    t1, 718f
    slli    t4, a0, 18
    add     t0, t0, t4
718:
    andi    t3, t6, 0x200
    andi    t5, t6, -512
    beqz    t2, 719f
    slli    t4, a0, 19
    add     t0, t0, t4
719:
    andi    t1, t6, 0x400
    beqz    t5, 9f
    beqz    t3, 720f
    slli    t4, a0, 20
    add     t0, t0, t4
720:
    andi    t2, a2, 0x1
    beqz    t1, 721f
    slli    t4, a0, 21
    add     t0, t0, t4
721:
    andi    t3, a2, 0x2
    beqz    t2, 722f
    slli    t4, a0, 22
    add     t0, t0, t4
722:
    andi    t1, a2, 0x4
    andi    t5, a2, -4
    beqz    t3, 723f
    slli    t4, a0, 23
    add     t0, t0, t4
723:
    andi    t2, a2, 0x8
    beqz    t5, 9f
    beqz    t1, 724f
    slli    t4, a0, 24
    add     t0, t0, t4
724:
    andi    t3, a2, 0x10
    beqz    t2, 725f
    slli    t4, a0, 25
    add     t0, t0, t4
725:
    andi    t1, a2, 0x20
    beqz    t3, 726f
    slli    t4, a0, 26
    add     t0, t0, t4
726:
    andi    t2, a2, 0x40
    andi    t5, a2, -64
    beqz    t1, 727f
    slli    t4, a0, 27
    add     t0, t0, t4
727:
    andi    t3, a2, 0x80
    beqz    t5, 9f
    beqz    t2, 728f
    slli    t4, a0, 28
    add     t0, t0, t4
728:
    andi    t1, a2, 0x100
    beqz    t3, 729f
    slli    t4, a0, 29
    add     t0, t0, t4
729:
    andi    t2, a2, 0x200
    beqz    t1, 730f
    slli    t4, a0, 30
    add     t0, t0, t4
730:
    beqz    t2, 731f
    slli    t4, a0, 31
    add     t0, t0, t4
731:
9:  mv      a0, t0
    ret
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, a tie away from zero
    srai    a3, a0, 31          # |a| and |b|, and the sign of the product
    srai    a4, a1, 31
    xor     a2, a0, a1
    xor     a0, a0, a3
    xor     a1, a1, a4
    srai    a2, a2, 31
    sub     a0, a0, a3
    sub     a1, a1, a4
    lui     t0, 0x4             # |p| + 0x4000, then >> 15: rounds a tie away from zero
    srli    t6, a1, 11
    andi    t1, a1, 0x1
    andi    t2, a1, 0x2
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
9:  srli    t0, t0, 15
    xor     t0, t0, a2
    sub     a0, t0, a2
    ret
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n / d, a1 = n % d (unsigned, d != 0)
    # q has at most clz(d) + 1 bits: D = d << clz(d) and m = 1 << clz(d), then one
    # unrolled step per bit from there down, entered through .Ludiv_entry.
    CLZ     t2, a1, t0, t1
    slli    t3, t2, 2
    lui     t0, %hi(.Ludiv_entry)
    add     t0, t0, t3
    lw      t0, %lo(.Ludiv_entry)(t0)
    sll     a3, a1, t2          # D
    li      a4, 1
    sll     a4, a4, t2          # m
    li      a2, 0               # q
    jr      t0
.Ludiv_b31:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b30:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b29:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b28:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b27:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b26:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b25:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b24:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b23:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b22:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b21:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b20:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b19:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b18:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b17:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b16:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b15:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b14:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b13:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b12:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b11:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b10:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b9:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b8:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b7:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b6:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b5:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b4:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b3:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b2:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b1:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    srli    a3, a3, 1
    srli    a4, a4, 1
.Ludiv_b0:
    bltu    a0, a3, 1f
    sub     a0, a0, a3
    or      a2, a2, a4
1:
    mv      a1, a0
    mv      a0, a2
    ret
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0
    # res and x as in the quiz, one unrolled step for each bit of the root, entered at
    # the highest power of 4 <= x (.Lisqrt_entry); the bit is an immediate in each step.
    beqz    a0, 8f
    CLZ     t2, a0, t0, t1
    andi    t2, t2, -2          # 2 * (15 - k): the first step is k
    slli    t3, t2, 1
    lui     t0, %hi(.Lisqrt_entry)
    add     t0, t0, t3
    lw      t0, %lo(.Lisqrt_entry)(t0)
    li      a2, 0               # res
    jr      t0
.Lisqrt_k15:
    lui     t1, 0x40000
    add     t0, a2, t1
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    add     a2, a2, t1
1:
.Lisqrt_k14:
    lui     t1, 0x10000
    add     t0, a2, t1
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    add     a2, a2, t1
1:
.Lisqrt_k13:
    lui     t1, 0x4000
    add     t0, a2, t1
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    add     a2, a2, t1
1:
.Lisqrt_k12:
    lui     t1, 0x1000
    add     t0, a2, t1
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    add     a2, a2, t1
1:
.Lisqrt_k11:
    lui     t1, 0x400
    add     t0, a2, t1
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    add     a2, a2, t1
1:
.Lisqrt_k10:
    lui     t1, 0x100
    add     t0, a2, t1
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    add     a2, a2, t1
1:
.Lisqrt_k9:
    lui     t1, 0x40
    add     t0, a2, t1
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    add     a2, a2, t1
1:
.Lisqrt_k8:
    lui     t1, 0x10
    add     t0, a2, t1
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    add     a2, a2, t1
1:
.Lisqrt_k7:
    lui     t1, 0x4
    add     t0, a2, t1
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    add     a2, a2, t1
1:
.Lisqrt_k6:
    lui     t1, 0x1
    add     t0, a2, t1
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    add     a2, a2, t1
1:
.Lisqrt_k5:
    addi    t0, a2, 1024
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    addi    a2, a2, 1024
1:
.Lisqrt_k4:
    addi    t0, a2, 256
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    addi    a2, a2, 256
1:
.Lisqrt_k3:
    addi    t0, a2, 64
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    addi    a2, a2, 64
1:
.Lisqrt_k2:
    addi    t0, a2, 16
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    addi    a2, a2, 16
1:
.Lisqrt_k1:
    addi    t0, a2, 4
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    addi    a2, a2, 4
1:
.Lisqrt_k0:
    addi    t0, a2, 1
    srli    a2, a2, 1
    bltu    a0, t0, 1f
    sub     a0, a0, t0
    addi    a2, a2, 1
1:
    mv      a1, a0
    mv      a0, a2
    ret
8:  li      a1, 0
    ret
    .size quiz_isqrt, .-quiz_isqrt

    .globl quiz_smin
    .type quiz_smin, @function
quiz_smin:                      # a0 = the smaller of a0 and a1 (signed)
    blt     a0, a1, 1f
    mv      a0, a1
1:  ret
    .size quiz_smin, .-quiz_smin

    .globl quiz_clz5
    .type quiz_clz5, @function
quiz_clz5:                      # a0 = the leading zeros of a0 (a0 != 0)
    CLZ     a0, a0, t0, t1
    ret
    .size quiz_clz5, .-quiz_clz5

// The entry of quiz_udivmod for clz(d) = 0..31, and of quiz_isqrt for k = 15..0.
    .section .rodata
    .balign 4
.Ludiv_entry:
    .word   .Ludiv_b0
    .word   .Ludiv_b1
    .word   .Ludiv_b2
    .word   .Ludiv_b3
    .word   .Ludiv_b4
    .word   .Ludiv_b5
    .word   .Ludiv_b6
    .word   .Ludiv_b7
    .word   .Ludiv_b8
    .word   .Ludiv_b9
    .word   .Ludiv_b10
    .word   .Ludiv_b11
    .word   .Ludiv_b12
    .word   .Ludiv_b13
    .word   .Ludiv_b14
    .word   .Ludiv_b15
    .word   .Ludiv_b16
    .word   .Ludiv_b17
    .word   .Ludiv_b18
    .word   .Ludiv_b19
    .word   .Ludiv_b20
    .word   .Ludiv_b21
    .word   .Ludiv_b22
    .word   .Ludiv_b23
    .word   .Ludiv_b24
    .word   .Ludiv_b25
    .word   .Ludiv_b26
    .word   .Ludiv_b27
    .word   .Ludiv_b28
    .word   .Ludiv_b29
    .word   .Ludiv_b30
    .word   .Ludiv_b31
.Lisqrt_entry:
    .word   .Lisqrt_k15
    .word   .Lisqrt_k14
    .word   .Lisqrt_k13
    .word   .Lisqrt_k12
    .word   .Lisqrt_k11
    .word   .Lisqrt_k10
    .word   .Lisqrt_k9
    .word   .Lisqrt_k8
    .word   .Lisqrt_k7
    .word   .Lisqrt_k6
    .word   .Lisqrt_k5
    .word   .Lisqrt_k4
    .word   .Lisqrt_k3
    .word   .Lisqrt_k2
    .word   .Lisqrt_k1
    .word   .Lisqrt_k0

// clz8_table[v] = the leading zeros of the byte v (8 for v = 0, never read)
    .section .rodata
clz8_table:
    .byte 8, 7, 6, 6, 5, 5, 5, 5, 4, 4, 4, 4, 4, 4, 4, 4
    .byte 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
    .byte 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
