    .text
    .globl sum_columns_part1_hw
    .type sum_columns_part1_hw, @function

sum_columns_part1_hw:
    # Part 3 control: keep Part 1's column-first memory order, use hardware addition.
    # a0: matrix; a1: row count; a2: column count
    # s0-s7: column pointer, stride, counts, cursors, and accumulator
    addi    sp, sp, -48
    sw      ra, 44(sp)
    sw      s0, 40(sp)
    sw      s1, 36(sp)
    sw      s2, 32(sp)
    sw      s3, 28(sp)
    sw      s4, 24(sp)
    sw      s5, 20(sp)
    sw      s6, 16(sp)
    sw      s7, 12(sp)
    mv      s0, a0
    slli    s1, a2, 2
    mv      s2, a1
    mv      s3, a2
    la      s4, sum

column_loop_part1_hw:
    beq     s3, zero, part1_hw_done
    mv      s5, zero
    mv      s6, s0
    mv      s7, s2

row_loop_part1_hw:
    beq     s7, zero, column_done_part1_hw
    lw      a1, 0(s6)
    add     s5, s5, a1
    add     s6, s6, s1
    addi    s7, s7, -1
    j       row_loop_part1_hw

column_done_part1_hw:
    sw      s5, 0(s4)
    addi    s0, s0, 4
    addi    s4, s4, 4
    addi    s3, s3, -1
    j       column_loop_part1_hw

part1_hw_done:
    lw      ra, 44(sp)
    lw      s0, 40(sp)
    lw      s1, 36(sp)
    lw      s2, 32(sp)
    lw      s3, 28(sp)
    lw      s4, 24(sp)
    lw      s5, 20(sp)
    lw      s6, 16(sp)
    lw      s7, 12(sp)
    addi    sp, sp, 48
    ret

    .size sum_columns_part1_hw, .-sum_columns_part1_hw
