.text
    .globl _start
_start:
    # Set the stack before calling the saved-register functions.
    li      sp, 0x10000

    # Each pair of breakpoints brackets one implementation call.
    la      a0, matrix
    li      a1, 8
    li      a2, 8
    ebreak
    jal     ra, sum_columns
    la      t0, sum
    lw      s0, 0(t0)
    lw      s1, 4(t0)
    lw      s2, 8(t0)
    lw      s3, 12(t0)
    lw      s4, 16(t0)
    lw      s5, 20(t0)
    lw      s6, 24(t0)
    lw      s7, 28(t0)
    ebreak

    la      a0, matrix
    li      a1, 8
    li      a2, 8
    ebreak
    jal     ra, sum_columns_part2
    la      t0, sum
    lw      s0, 0(t0)
    lw      s1, 4(t0)
    lw      s2, 8(t0)
    lw      s3, 12(t0)
    lw      s4, 16(t0)
    lw      s5, 20(t0)
    lw      s6, 24(t0)
    lw      s7, 28(t0)
    ebreak

    la      a0, matrix
    li      a1, 8
    li      a2, 8
    ebreak
    jal     ra, sum_columns_part1_hw
    la      t0, sum
    lw      s0, 0(t0)
    lw      s1, 4(t0)
    lw      s2, 8(t0)
    lw      s3, 12(t0)
    lw      s4, 16(t0)
    lw      s5, 20(t0)
    lw      s6, 24(t0)
    lw      s7, 28(t0)
    ebreak

    la      a0, matrix
    li      a1, 8
    li      a2, 8
    ebreak
    jal     ra, sum_columns_part2_hw
    la      t0, sum
    lw      s0, 0(t0)
    lw      s1, 4(t0)
    lw      s2, 8(t0)
    lw      s3, 12(t0)
    lw      s4, 16(t0)
    lw      s5, 20(t0)
    lw      s6, 24(t0)
    lw      s7, 28(t0)
    ebreak

benchmark_complete:
    j       benchmark_complete

do_add:
    # Add by propagating carries with bitwise operations; a1 reports carry-out.
    # t0: partial sum; t1: carry; t2: scratch
    # a0: input and result; a1: input then overflow flag
    xor     t0, a0, a1
    and     t1, a0, a1
    li      a1, 0

add_carry_loop:
    # Shift carries left until no further bit positions need updating.
    beq     t1, zero, add_complete
    srli    t2, t1, 31
    or      a1, a1, t2
    slli    t1, t1, 1
    and     t2, t0, t1
    xor     t0, t0, t1
    mv      t1, t2
    j       add_carry_loop

add_complete:
    mv      a0, t0
    ret


sum_columns:
    # Walk each matrix column, accumulating its rows through do_add.
    # a0: matrix; a1: row count; a2: column count
    # s0-s7: column pointer, stride, row count, column count, sum pointer, total, row pointer, rows left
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

column_loop:
    # Start a fresh total and row traversal for the next column.
    beq     s3, zero, sum_columns_done
    mv      s5, zero
    mv      s6, s0
    mv      s7, s2

row_loop:
    # Add this row's element, then advance to the same column in the next row.
    beq     s7, zero, column_done
    lw      a1, 0(s6)
    mv      a0, s5
    jal     ra, do_add
    mv      s5, a0

    mv      a0, s6
    mv      a1, s1
    jal     ra, do_add
    mv      s6, a0
    addi    s7, s7, -1
    j       row_loop

column_done:
    # Save this column's total and move to the next column and output slot.
    sw      s5, 0(s4)
    addi    s0, s0, 4
    addi    s4, s4, 4
    addi    s3, s3, -1
    j       column_loop

sum_columns_done:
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


    .globl sum_columns_part2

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


    .globl sum_columns_part1_hw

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


    .globl sum_columns_part2_hw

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




    .data
    .globl sum
sum:    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
matrix:
    .word 0, 1, 2, 3, 4, 5, 6, 7
    .word 8, 9, 10, 11, 12, 13, 14, 15
    .word 16, 17, 18, 19, 20, 21, 22, 23
    .word 24, 25, 26, 27, 28, 29, 30, 31
    .word 32, 33, 34, 35, 36, 37, 38, 39
    .word 40, 41, 42, 43, 44, 45, 46, 47
    .word 48, 49, 50, 51, 52, 53, 54, 55
    .word 56, 57, 58, 59, 60, 61, 62, 63

