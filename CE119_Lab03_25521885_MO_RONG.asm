.data
    n:        .word 20
    msg:      .asciiz "Fibonacci toi uu (20) = "

.text
.globl main
main:
    lw      $a0, n
    jal     fib_opt
    move    $s0, $v0

    # In kết quả
    li      $v0, 4
    la      $a0, msg
    syscall

    move    $a0, $s0
    li      $v0, 1
    syscall

    li      $v0, 10
    syscall

fib_opt:
    # 1. KIỂM TRA TRƯỜNG HỢP CƠ SỞ TRƯỚC (Không cấp khung ngăn xếp)
    slti    $t0, $a0, 2
    beq     $t0, $zero, fo_prologue
    move    $v0, $a0            # return n (0 hoặc 1)
    jr      $ra                 # Thoát ngay lập tức (không tốn stack)

fo_prologue:
    # 2. CHỈ CẤP KHUNG KHI THỰC SỰ CẦN GỌI ĐỆ QUY (n >= 2)
    addi    $sp, $sp, -12
    sw      $ra, 8($sp)
    sw      $s0, 4($sp)
    sw      $a0, 0($sp)

    # Lời gọi 1: fib_opt(n - 1)
    addi    $a0, $a0, -1
    jal     fib_opt
    move    $s0, $v0

    # Lời gọi 2: fib_opt(n - 2)
    lw      $a0, 0($sp)
    addi    $a0, $a0, -2
    jal     fib_opt

    add     $v0, $s0, $v0

    # Epilogue: Thu hồi khung
    lw      $a0, 0($sp)
    lw      $s0, 4($sp)
    lw      $ra, 8($sp)
    addi    $sp, $sp, 12
    jr      $ra