    .text
    .globl do_add
    .type do_add, @function

do_add:
    # t0: partial sum; t1: shifted carry; t2-t3: scratch
    # a0: input and result; a1: input then overflow flag
    xor     t0, a0, a1
    and     t1, a0, a1
    li      a1, 0

add_carry_loop:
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
