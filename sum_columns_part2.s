    .text
    .globl sum_columns_part2
    .type sum_columns_part2, @function

sum_columns_part2:
    # Part 1 walks down one column at a time; Part 2 walks rows for sequential matrix access.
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

    # Clear the output first so repeated calls start with fresh totals.
    mv      s5, s3
    mv      s6, s2
clear_sums:
    beq     s6, zero, rows_start
    sw      zero, 0(s5)
    addi    s5, s5, 4
    addi    s6, s6, -1
    j       clear_sums

rows_start:
    beq     s1, zero, part2_done
    mv      s4, s0
    mv      s5, s3
    mv      s6, s2

column_loop_part2:
    beq     s6, zero, row_done_part2
    lw      a0, 0(s5)
    lw      a1, 0(s4)
    jal     ra, do_add
    sw      a0, 0(s5)
    addi    s4, s4, 4
    addi    s5, s5, 4
    addi    s6, s6, -1
    j       column_loop_part2

row_done_part2:
    # Advance by one row; inner-loop loads remain contiguous in memory.
    mv      a0, s0
    mv      a1, s7
    jal     ra, do_add
    mv      s0, a0
    addi    s1, s1, -1
    j       rows_start

part2_done:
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

    .size sum_columns_part2, .-sum_columns_part2
