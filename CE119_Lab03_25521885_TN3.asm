.data
    n:          .word 20                    # Khai báo giá trị n = 20
    msg_res:    .asciiz "Fibonacci("
    msg_eq:     .asciiz ") = "

.text
.globl main
main:
    # 1. Đọc n = 20 từ bộ nhớ vào thanh ghi $a0
    lw      $a0, n

    # 2. Gọi thủ tục đệ quy fib_rec
    jal     fib_rec
    move    $s0, $v0            # Lưu kết quả F(20) vào $s0

    # 3. In chuỗi "Fibonacci(20) = "
    li      $v0, 4
    la      $a0, msg_res
    syscall

    lw      $a0, n
    li      $v0, 1
    syscall

    li      $v0, 4
    la      $a0, msg_eq
    syscall

    # 4. In kết quả F(20) = 6765
    move    $a0, $s0
    li      $v0, 1
    syscall

    # 5. Thoát chương trình
    li      $v0, 10
    syscall

fib_rec:
    # Điều kiện dừng: if (n < 2) return n;
    slti    $t0, $a0, 2
    beq     $t0, $zero, fr_recursive
    move    $v0, $a0
    jr      $ra

fr_recursive:
    # Prologue: Cấp phát 12 bytes trên ngăn xếp
    addi    $sp, $sp, -12
    sw      $ra, 8($sp)
    sw      $s0, 4($sp)
    sw      $a0, 0($sp)

    # Lời gọi đệ quy 1: fib_rec(n - 1)
    addi    $a0, $a0, -1
    jal     fib_rec
    move    $s0, $v0            # $s0 = fib_rec(n - 1)

    # Lời gọi đệ quy 2: fib_rec(n - 2)
    lw      $a0, 0($sp)         # Khôi phục n ban đầu từ ngăn xếp
    addi    $a0, $a0, -2
    jal     fib_rec             # $v0 = fib_rec(n - 2)

    # $v0 = fib_rec(n - 1) + fib_rec(n - 2)
    add     $v0, $s0, $v0

    # Epilogue: Khôi phục thanh ghi và thu hồi khung ngăn xếp
    lw      $a0, 0($sp)
    lw      $s0, 4($sp)
    lw      $ra, 8($sp)
    addi    $sp, $sp, 12
    jr      $ra