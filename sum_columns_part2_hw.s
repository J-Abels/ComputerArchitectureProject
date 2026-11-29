    .text
    .globl sum_columns_part2_hw
    .type sum_columns_part2_hw, @function

sum_columns_part2_hw:
    # Part 3 control: keep Part 2's row-first traversal, use hardware addition.
    # a0: matrix; a1: row count; a2: column count
    # s0-s7: row pointer, row count, column count, sum base, cursors, and row stride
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
    mv      s1, a1
    mv      s2, a2
    slli    s7, a2, 2
    la      s3, sum

    # Clear output to make each measured call start from the same state.
    mv      s5, s3
    mv      s6, s2
clear_sums_part2_hw:
    beq     s6, zero, rows_start_part2_hw
    sw      zero, 0(s5)
    addi    s5, s5, 4
    addi    s6, s6, -1
    j       clear_sums_part2_hw

rows_start_part2_hw:
    beq     s1, zero, part2_hw_done
    mv      s4, s0
    mv      s5, s3
    mv      s6, s2

column_loop_part2_hw:
    beq     s6, zero, row_done_part2_hw
    lw      t0, 0(s5)
    lw      t1, 0(s4)
    add     t0, t0, t1
    sw      t0, 0(s5)
    addi    s4, s4, 4
    addi    s5, s5, 4
    addi    s6, s6, -1
    j       column_loop_part2_hw

row_done_part2_hw:
    add     s0, s0, s7
    addi    s1, s1, -1
    j       rows_start_part2_hw

part2_hw_done:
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

    .size sum_columns_part2_hw, .-sum_columns_part2_hw
