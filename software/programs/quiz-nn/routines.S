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

// The products are unrolled shift and add: bit k of the multiplier, when it is set,
// adds the multiplicand << k. The mask of each bit is made two bits ahead, so that no
// branch waits for its operand on a pipeline, and every four bits the code leaves once
// the bits of the multiplier that are left are all zero.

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
    slli    t1, a0, 1
    lui     t2, %hi(quiz_states)
    add     t0, t0, t1
    addi    t2, t2, %lo(quiz_states)
    add     a0, t0, t2
    ret
    .size quiz_slot, .-quiz_slot

    .globl quiz_state_copy
    .type quiz_state_copy, @function
quiz_state_copy:                # element dst = element src, dst = a0, src = a1 (even)
    beq     a0, a1, 9f          # an element copied onto itself: nothing changes
    # Ordered for a core without forwarding: the address of src first, the one of dst
    # between the first loads, and every word stored 13 instructions after its load.
    lui     t0, %hi(quiz_states)
    slli    t1, a1, 7
    slli    t2, a1, 1
    addi    t0, t0, %lo(quiz_states)
    slli    t3, a0, 7
    add     t1, t1, t2
    slli    t4, a0, 1
    add     a1, t1, t0
    add     t3, t3, t4
    lw      a2, 0(a1)
    add     a0, t3, t0
    lw      a3, 4(a1)
    lw      a4, 8(a1)
    lw      a5, 12(a1)
    lw      a6, 16(a1)
    lw      a7, 20(a1)
    lw      t5, 24(a1)
    lw      t6, 28(a1)
    lw      t0, 32(a1)
    lw      t1, 36(a1)
    lw      t2, 40(a1)
    lw      t3, 44(a1)
    lw      t4, 48(a1)
    sw      a2, 0(a0)
    sw      a3, 4(a0)
    sw      a4, 8(a0)
    sw      a5, 12(a0)
    sw      a6, 16(a0)
    sw      a7, 20(a0)
    sw      t5, 24(a0)
    sw      t6, 28(a0)
    sw      t0, 32(a0)
    sw      t1, 36(a0)
    sw      t2, 40(a0)
    sw      t3, 44(a0)
    sw      t4, 48(a0)
    lw      a2, 52(a1)
    lw      a3, 56(a1)
    lw      a4, 60(a1)
    lw      a5, 64(a1)
    lw      a6, 68(a1)
    lw      a7, 72(a1)
    lw      t5, 76(a1)
    lw      t6, 80(a1)
    lw      t0, 84(a1)
    lw      t1, 88(a1)
    lw      t2, 92(a1)
    lw      t3, 96(a1)
    lw      t4, 100(a1)
    sw      a2, 52(a0)
    sw      a3, 56(a0)
    sw      a4, 60(a0)
    sw      a5, 64(a0)
    sw      a6, 68(a0)
    sw      a7, 72(a0)
    sw      t5, 76(a0)
    sw      t6, 80(a0)
    sw      t0, 84(a0)
    sw      t1, 88(a0)
    sw      t2, 92(a0)
    sw      t3, 96(a0)
    sw      t4, 100(a0)
    lw      a2, 104(a1)
    lw      a3, 108(a1)
    lw      a4, 112(a1)
    lw      a5, 116(a1)
    lw      a6, 120(a1)
    lw      a7, 124(a1)
    lh      t6, 128(a1)
    sw      a2, 104(a0)
    sw      a3, 108(a0)
    sw      a4, 112(a0)
    sw      a5, 116(a0)
    sw      a6, 120(a0)
    sw      a7, 124(a0)
    sh      t6, 128(a0)
9:  ret
    .size quiz_state_copy, .-quiz_state_copy

    .globl quiz_mul16
    .type quiz_mul16, @function
quiz_mul16:                     # a0 = a * b, a = a0, b = a1 from -4096 to 4096
    srai    a2, a1, 31          # b < 0: multiply by -b, then negate
    xor     a1, a1, a2
    sub     a1, a1, a2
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
    beqz    t5, 9f
    beqz    t1, 712f
    slli    t4, a0, 12
    add     t0, t0, t4
712:
9:  xor     t0, t0, a2
    sub     a0, t0, a2
    ret
    .size quiz_mul16, .-quiz_mul16

    .globl quiz_net
    .type quiz_net, @function
quiz_net:                       # a0 = the sine of u in Q4.12, u = a0, tables at a1
    # The three products of a neuron are inlined shift and add loops (see quiz_mul16).
    mv      a2, a0              # u, 0 to 4096
    mv      a3, a1              # &W[j]
    addi    a4, a1, 16          # &W[8]: the end
    addi    a6, a1, 50          # TAB
    lh      a5, 48(a1)          # acc = B2 * 4096
    srli    t6, a2, 11          # u >> 11, the same for every W[j] * u
    slli    a5, a5, 12
1:  lh      a0, 0(a3)           # z = ((W[j] * u) >> 12) + B[j]
    andi    t1, a2, 0x1
    andi    t2, a2, 0x2
    li      t0, 0
    beqz    t1, 70f
    add     t0, t0, a0
70:
    andi    t3, a2, 0x4
    beqz    t2, 71f
    slli    t4, a0, 1
    add     t0, t0, t4
71:
    andi    t1, a2, 0x8
    beqz    t3, 72f
    slli    t4, a0, 2
    add     t0, t0, t4
72:
    andi    t2, a2, 0x10
    andi    t5, a2, -16
    beqz    t1, 73f
    slli    t4, a0, 3
    add     t0, t0, t4
73:
    andi    t3, a2, 0x20
    beqz    t5, 2f
    beqz    t2, 74f
    slli    t4, a0, 4
    add     t0, t0, t4
74:
    andi    t1, a2, 0x40
    beqz    t3, 75f
    slli    t4, a0, 5
    add     t0, t0, t4
75:
    andi    t2, a2, 0x80
    beqz    t1, 76f
    slli    t4, a0, 6
    add     t0, t0, t4
76:
    andi    t3, a2, 0x100
    andi    t5, a2, -256
    beqz    t2, 77f
    slli    t4, a0, 7
    add     t0, t0, t4
77:
    andi    t1, a2, 0x200
    beqz    t5, 2f
    beqz    t3, 78f
    slli    t4, a0, 8
    add     t0, t0, t4
78:
    andi    t2, a2, 0x400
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
    beqz    t5, 2f
    beqz    t1, 712f
    slli    t4, a0, 12
    add     t0, t0, t4
712:
2:  lh      t1, 16(a3)
    srai    t0, t0, 12
    add     t0, t0, t1
    lui     t1, 0x4             # t = z + 16384, clamped to 0..32767
    add     t0, t0, t1
    bgez    t0, 3f
    li      t0, 0
3:  srli    t1, t0, 15
    beqz    t1, 4f
    li      t0, 32767
4:  srli    t1, t0, 10          # i = t >> 10, f = t & 1023
    andi    a1, t0, 1023
    slli    t1, t1, 1
    add     t1, t1, a6
    lh      a7, 0(t1)           # tab[i]
    lh      a0, 2(t1)
    sub     a0, a0, a7          # (tab[i + 1] - tab[i]) * f
    andi    t1, a1, 0x1
    andi    t2, a1, 0x2
    li      t0, 0
    beqz    t1, 80f
    add     t0, t0, a0
80:
    andi    t3, a1, 0x4
    beqz    t2, 81f
    slli    t4, a0, 1
    add     t0, t0, t4
81:
    andi    t1, a1, 0x8
    beqz    t3, 82f
    slli    t4, a0, 2
    add     t0, t0, t4
82:
    andi    t2, a1, 0x10
    andi    t5, a1, -16
    beqz    t1, 83f
    slli    t4, a0, 3
    add     t0, t0, t4
83:
    andi    t3, a1, 0x20
    beqz    t5, 5f
    beqz    t2, 84f
    slli    t4, a0, 4
    add     t0, t0, t4
84:
    andi    t1, a1, 0x40
    beqz    t3, 85f
    slli    t4, a0, 5
    add     t0, t0, t4
85:
    andi    t2, a1, 0x80
    beqz    t1, 86f
    slli    t4, a0, 6
    add     t0, t0, t4
86:
    andi    t3, a1, 0x100
    andi    t5, a1, -256
    beqz    t2, 87f
    slli    t4, a0, 7
    add     t0, t0, t4
87:
    andi    t1, a1, 0x200
    beqz    t5, 5f
    beqz    t3, 88f
    slli    t4, a0, 8
    add     t0, t0, t4
88:
    beqz    t1, 89f
    slli    t4, a0, 9
    add     t0, t0, t4
89:
5:  srai    t0, t0, 10
    add     a1, t0, a7          # act
    lh      a0, 32(a3)          # acc += V[j] * act: |act| times V[j] with the sign of act
    srai    a7, a1, 31
    xor     a1, a1, a7
    xor     a0, a0, a7
    sub     a1, a1, a7
    sub     a0, a0, a7
    srli    a7, a1, 11
    andi    t1, a1, 0x1
    andi    t2, a1, 0x2
    li      t0, 0
    beqz    t1, 90f
    add     t0, t0, a0
90:
    andi    t3, a1, 0x4
    beqz    t2, 91f
    slli    t4, a0, 1
    add     t0, t0, t4
91:
    andi    t1, a1, 0x8
    beqz    t3, 92f
    slli    t4, a0, 2
    add     t0, t0, t4
92:
    andi    t2, a1, 0x10
    andi    t5, a1, -16
    beqz    t1, 93f
    slli    t4, a0, 3
    add     t0, t0, t4
93:
    andi    t3, a1, 0x20
    beqz    t5, 6f
    beqz    t2, 94f
    slli    t4, a0, 4
    add     t0, t0, t4
94:
    andi    t1, a1, 0x40
    beqz    t3, 95f
    slli    t4, a0, 5
    add     t0, t0, t4
95:
    andi    t2, a1, 0x80
    beqz    t1, 96f
    slli    t4, a0, 6
    add     t0, t0, t4
96:
    andi    t3, a1, 0x100
    andi    t5, a1, -256
    beqz    t2, 97f
    slli    t4, a0, 7
    add     t0, t0, t4
97:
    andi    t1, a1, 0x200
    beqz    t5, 6f
    beqz    t3, 98f
    slli    t4, a0, 8
    add     t0, t0, t4
98:
    andi    t2, a1, 0x400
    beqz    t1, 99f
    slli    t4, a0, 9
    add     t0, t0, t4
99:
    andi    t3, a7, 0x1
    beqz    t2, 910f
    slli    t4, a0, 10
    add     t0, t0, t4
910:
    andi    t1, a7, 0x2
    andi    t5, a7, -2
    beqz    t3, 911f
    slli    t4, a0, 11
    add     t0, t0, t4
911:
    beqz    t5, 6f
    beqz    t1, 912f
    slli    t4, a0, 12
    add     t0, t0, t4
912:
6:  add     a5, a5, t0
    addi    a3, a3, 2
    bne     a3, a4, 1b
    srai    a0, a5, 12
    ret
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
