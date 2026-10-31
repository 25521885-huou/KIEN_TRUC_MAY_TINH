# =================================================================
# BÀI THỰC HÀNH LAB 02 - THỦ TỤC VÀ MẢNG: THỐNG KÊ ĐIỂM (T1, T2, T3)
# MSSV: 25521885
# =================================================================

.data
    # 1. Bộ dữ liệu T1: Mảng cá nhân (n = 12)
    S1:         .word 0, 8, 2, 3, 7, 10, 1, 7, 0, 3, 9, 8
    n1:         .word 12

    # 2. Bộ dữ liệu T2 (n = 1)
    S2:         .word 10
    n2:         .word 1

    # 3. Bộ dữ liệu T3 (n = 5)
    S3:         .word 4, 4, 4, 4, 4
    n3:         .word 5

    # Bảng tra nhóm điểm grade_tab (11 byte)
    grade_tab:  .byte 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 3

    # Mảng đếm tần số hist (4 word)
    hist:       .word 0, 0, 0, 0

    # Các chuỗi in định dạng
    str_t1:     .asciiz "--- BO DU LIEU T1 ---\n"
    str_t2:     .asciiz "\n--- BO DU LIEU T2 ---\n"
    str_t3:     .asciiz "\n--- BO DU LIEU T3 ---\n"
    str_min:    .asciiz "min="
    str_max:    .asciiz " max="
    str_g0:     .asciiz "\ng0="
    str_g1:     .asciiz " g1="
    str_g2:     .asciiz " g2="
    str_g3:     .asciiz " g3=\n"

.text
main:
    # --- CHẠY BỘ T1 ---
    li      $v0, 4
    la      $a0, str_t1
    syscall

    la      $a0, S1
    lw      $a1, n1
    jal     run_test

    # --- CHẠY BỘ T2 ---
    li      $v0, 4
    la      $a0, str_t2
    syscall

    la      $a0, S2
    lw      $a1, n2
    jal     run_test

    # --- CHẠY BỘ T3 ---
    li      $v0, 4
    la      $a0, str_t3
    syscall

    la      $a0, S3
    lw      $a1, n3
    jal     run_test

    # Kết thúc chương trình
    li      $v0, 10
    syscall


# =================================================================
# THỦ TỤC PHỤ: run_test
# Tự động xóa mảng hist về 0, gọi stats và histogram rồi in kết quả
# =================================================================
run_test:
    addi    $sp, $sp, -20
    sw      $ra, 16($sp)
    sw      $s0, 12($sp)
    sw      $s1, 8($sp)
    sw      $s2, 4($sp)
    sw      $s3, 0($sp)

    move    $s2, $a0            # $s2 = địa chỉ mảng S
    move    $s3, $a1            # $s3 = n

    # Reset mảng hist về 0 trước mỗi lần chạy
    la      $t0, hist
    sw      $zero, 0($t0)
    sw      $zero, 4($t0)
    sw      $zero, 8($t0)
    sw      $zero, 12($t0)

    # Gọi stats
    move    $a0, $s2
    move    $a1, $s3
    jal     stats
    move    $s0, $v0            # $s0 = min
    move    $s1, $v1            # $s1 = max

    # Gọi histogram
    move    $a0, $s2
    move    $a1, $s3
    la      $a2, grade_tab
    la      $a3, hist
    jal     histogram

    # In min, max
    li      $v0, 4
    la      $a0, str_min
    syscall

    li      $v0, 1
    move    $a0, $s0
    syscall

    li      $v0, 4
    la      $a0, str_max
    syscall

    li      $v0, 1
    move    $a0, $s1
    syscall

    # In g0, g1, g2, g3
    la      $t0, hist

    li      $v0, 4
    la      $a0, str_g0
    syscall
    li      $v0, 1
    lw      $a0, 0($t0)
    syscall

    li      $v0, 4
    la      $a0, str_g1
    syscall
    li      $v0, 1
    lw      $a0, 4($t0)
    syscall

    li      $v0, 4
    la      $a0, str_g2
    syscall
    li      $v0, 1
    lw      $a0, 8($t0)
    syscall

    li      $v0, 4
    la      $a0, str_g3
    syscall
    li      $v0, 1
    lw      $a0, 12($t0)
    syscall

    # Khôi phục thanh ghi và trả về
    lw      $s3, 0($sp)
    lw      $s2, 4($sp)
    lw      $s1, 8($sp)
    lw      $s0, 12($sp)
    lw      $ra, 16($sp)
    addi    $sp, $sp, 20
    jr      $ra


# =================================================================
# THỦ TỤC 1: stats
# =================================================================
stats:
    lw      $v0, 0($a0)         # min = S[0]
    lw      $v1, 0($a0)         # max = S[0]
    li      $t0, 1              # i = 1

stats_loop:
    bge     $t0, $a1, stats_done
    sll     $t1, $t0, 2
    add     $t1, $a0, $t1
    lw      $t2, 0($t1)

    bge     $t2, $v0, check_max
    move    $v0, $t2

check_max:
    ble     $t2, $v1, next_elem
    move    $v1, $t2

next_elem:
    addi    $t0, $t0, 1
    j       stats_loop

stats_done:
    jr      $ra


# =================================================================
# THỦ TỤC 2: histogram
# =================================================================
histogram:
    li      $t0, 0              # i = 0

hist_loop:
    bge     $t0, $a1, hist_done
    sll     $t1, $t0, 2
    add     $t1, $a0, $t1
    lw      $t2, 0($t1)

    add     $t3, $a2, $t2
    lbu     $t4, 0($t3)

    sll     $t5, $t4, 2
    add     $t5, $a3, $t5
    lw      $t6, 0($t5)
    addi    $t6, $t6, 1
    sw      $t6, 0($t5)

    addi    $t0, $t0, 1
    j       hist_loop

hist_done:
    jr      $ra