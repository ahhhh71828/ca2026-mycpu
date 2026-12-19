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
    bgeu    a0, a1, 1f          # the smaller one is the multiplier: fewer turns
    mv      t0, a0
    mv      a0, a1
    mv      a1, t0
1:  mv      t0, a0              # t0 = multiplicand, shifted one place per bit
    li      a0, 0
    beqz    a1, 9f
20: andi    t1, a1, 1
    beqz    t1, 21f
    add     a0, a0, t0
21: slli    t0, t0, 1
    andi    t1, a1, 2
    beqz    t1, 22f
    add     a0, a0, t0
22: slli    t0, t0, 1
    andi    t1, a1, 4
    beqz    t1, 23f
    add     a0, a0, t0
23: slli    t0, t0, 1
    andi    t1, a1, 8
    beqz    t1, 24f
    add     a0, a0, t0
24: slli    t0, t0, 1
    srli    a1, a1, 4
    bnez    a1, 20b
9:  ret
    .size quiz_mulu, .-quiz_mulu

    .globl quiz_qmul15
    .type quiz_qmul15, @function
quiz_qmul15:                    # a0 = a * b in Q15, rounded, a tie away from zero
    xor     t2, a0, a1          # bit 31 of t2: the sign of the product
    srai    t0, a0, 31          # |a| and |b|
    xor     a0, a0, t0
    sub     a0, a0, t0
    srai    t0, a1, 31
    xor     a1, a1, t0
    sub     a1, a1, t0
    bgeu    a0, a1, 1f
    mv      t0, a0
    mv      a0, a1
    mv      a1, t0
1:  mv      t0, a0
    li      a0, 0
    beqz    a1, 9f
20: andi    t1, a1, 1
    beqz    t1, 21f
    add     a0, a0, t0
21: slli    t0, t0, 1
    andi    t1, a1, 2
    beqz    t1, 22f
    add     a0, a0, t0
22: slli    t0, t0, 1
    andi    t1, a1, 4
    beqz    t1, 23f
    add     a0, a0, t0
23: slli    t0, t0, 1
    andi    t1, a1, 8
    beqz    t1, 24f
    add     a0, a0, t0
24: slli    t0, t0, 1
    srli    a1, a1, 4
    bnez    a1, 20b
    lui     t1, 0x4             # |p| + 0x4000, then >> 15: rounds a tie away from zero
    add     a0, a0, t1
    srli    a0, a0, 15
    bgez    t2, 9f
    neg     a0, a0
9:  ret
    .size quiz_qmul15, .-quiz_qmul15

    .globl quiz_udivmod
    .type quiz_udivmod, @function
quiz_udivmod:                   # a0 = n / d, a1 = n % d (unsigned, d != 0)
    bltu    a0, a1, 8f          # n < d: q = 0, r = n
    CLZ     t2, a1, t0, t1      # k = clz(d) - clz(n): the quotient has k + 1 bits
    CLZ     t3, a0, t0, t1
    sub     t2, t2, t3
    sll     a1, a1, t2          # d << k
    li      t3, 1
    sll     t3, t3, t2          # the quotient bit of this step
    li      t2, 0               # q
1:  bltu    a0, a1, 2f
    sub     a0, a0, a1
    or      t2, t2, t3
2:  srli    a1, a1, 1
    srli    t3, t3, 1
    bnez    t3, 1b
    mv      a1, a0
    mv      a0, t2
    ret
8:  mv      a1, a0
    li      a0, 0
    ret
    .size quiz_udivmod, .-quiz_udivmod

    .globl quiz_isqrt
    .type quiz_isqrt, @function
quiz_isqrt:                     # a0 = floor(sqrt(x)), a1 = x - a0 * a0
    beqz    a0, 8f
    CLZ     t2, a0, t0, t1      # the first bit: the highest power of 4 <= x
    andi    t2, t2, -2
    lui     t3, 0x40000
    srl     t3, t3, t2          # t3 = bit
    li      t2, 0               # t2 = res
1:  add     t0, t2, t3
    srli    t2, t2, 1
    bltu    a0, t0, 2f
    sub     a0, a0, t0
    add     t2, t2, t3
2:  srli    t3, t3, 2
    bnez    t3, 1b
    mv      a1, a0
    mv      a0, t2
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
