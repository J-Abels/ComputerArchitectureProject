    .data
    .align 2
    .globl sum
sum:
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    .word 0, 0, 0, 0, 0, 0, 0, 0
    # One unsigned total for each of the Part 3 limit of 256 columns.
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
    .word 0, 0, 0, 0, 0, 0, 0, 0

    .text
    .globl do_add
    .type do_add, @function

    .globl sum_columns
    .type sum_columns, @function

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

    .size do_add, .-do_add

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

    .size sum_columns, .-sum_columns
