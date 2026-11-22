# ==============================================================================
# THỰC HÀNH LAB 03 - TN2: ĐẢO THỨ TỰ TỪ TẠI CHỖ
# Họ và tên: Trần Thị Bảo Trâm - MSSV: 25521885
# ==============================================================================

.data
    str1:   .asciiz "kien truc may tinh"
    str2:   .asciiz "mips"
    str3:   .asciiz ""
    str4:   .asciiz "a bc def"
    str_Sd: .asciiz "dao chuoi tai cho tiet kiem bo nho"

    bar:    .asciiz "|"
    newline:.asciiz "\n"

.text
.globl main
main:
    # Test 1
    la      $a0, str1
    jal     test_and_print

    # Test 2
    la      $a0, str2
    jal     test_and_print

    # Test 3
    la      $a0, str3
    jal     test_and_print

    # Test 4
    la      $a0, str4
    jal     test_and_print

    # Test S(d)
    la      $a0, str_Sd
    jal     test_and_print

    # Thoát
    li      $v0, 10
    syscall

test_and_print:
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    sw      $s0, 0($sp)

    move    $s0, $a0

    # Đảo từ tại chỗ
    jal     reverse_words

    # In ra dạng |str|
    li      $v0, 4
    la      $a0, bar
    syscall

    move    $a0, $s0
    li      $v0, 4
    syscall

    li      $v0, 4
    la      $a0, bar
    syscall

    li      $v0, 4
    la      $a0, newline
    syscall

    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra

# ------------------------------------------------------------------------------
# 1. strlen(str): Thủ tục lá đếm độ dài chuỗi (không bao gồm byte 0)
# ------------------------------------------------------------------------------
strlen:
    li      $v0, 0
strlen_loop:
    lb      $t0, 0($a0)
    beq     $t0, $zero, strlen_done
    addi    $v0, $v0, 1
    addi    $a0, $a0, 1
    j       strlen_loop
strlen_done:
    jr      $ra

# ------------------------------------------------------------------------------
# 2. rev_range(start, end): Thủ tục lá đảo ngược đoạn ký tự [$a0, $a1]
# ------------------------------------------------------------------------------
rev_range:
rev_loop:
    bge     $a0, $a1, rev_done
    lb      $t0, 0($a0)
    lb      $t1, 0($a1)
    sb      $t1, 0($a0)
    sb      $t0, 0($a1)
    addi    $a0, $a0, 1
    addi    $a1, $a1, -1
    j       rev_loop
rev_done:
    jr      $ra

# ------------------------------------------------------------------------------
# 3. reverse_words(str): Thủ tục không lá đảo thứ tự từ tại chỗ
# ------------------------------------------------------------------------------
reverse_words:
    # Prologue: Cấp phát khung ngăn xếp 16 byte
    addi    $sp, $sp, -16
    sw      $ra, 12($sp)
    sw      $s0, 8($sp)
    sw      $s1, 4($sp)
    sw      $s2, 0($sp)

    move    $s0, $a0                # $s0 = địa chỉ đầu chuỗi

    # Bước 1: Tính độ dài chuỗi bằng strlen
    jal     strlen
    move    $t0, $v0                # $t0 = len
    beq     $t0, $zero, rw_done     # Nếu chuỗi rỗng -> thoát

    # Bước 2: Đảo toàn bộ chuỗi từ $s0 đến ($s0 + len - 1)
    move    $a0, $s0
    add     $a1, $s0, $t0
    addi    $a1, $a1, -1            # $a1 = địa chỉ ký tự cuối chuỗi
    jal     rev_range

    # Bước 3: Đảo lại từng từ
    move    $s1, $s0                # $s1 = con trỏ duyệt (p_start)

rw_word_loop:
    lb      $t1, 0($s1)
    beq     $t1, $zero, rw_done     # Đã đến cuối chuỗi -> hoàn thành

    # Tìm ký tự cuối của từ hiện tại (trước khoảng trắng hoặc byte 0)
    move    $s2, $s1                # $s2 = p_end
rw_find_space:
    lb      $t2, 0($s2)
    beq     $t2, $zero, rw_found_word
    beq     $t2, 32, rw_found_word  # ASCII 32 = ' '
    addi    $s2, $s2, 1
    j       rw_find_space

rw_found_word:
    # Đảo đoạn từ $s1 đến ($s2 - 1)
    move    $a0, $s1
    addi    $a1, $s2, -1
    jal     rev_range

    # Chuyển $s1 sang từ tiếp theo
    lb      $t2, 0($s2)
    beq     $t2, $zero, rw_done
    addi    $s1, $s2, 1             # Nhảy qua dấu cách
    j       rw_word_loop

rw_done:
    # Epilogue: Khôi phục thanh ghi và thu hồi khung ngăn xếp
    lw      $s2, 0($sp)
    lw      $s1, 4($sp)
    lw      $s0, 8($sp)
    lw      $ra, 12($sp)
    addi    $sp, $sp, 16
    jr      $ra