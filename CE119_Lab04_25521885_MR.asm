# ==============================================================================
# TRƯỜNG ĐẠI HỌC CÔNG NGHỆ THÔNG TIN - ĐHQG-HCM
# KHOA KỸ THUẬT MÁY TÍNH
# CE119 - THỰC HÀNH KIẾN TRÚC MÁY TÍNH (LAB 04 - PHẦN MỞ RỘNG)
# Họ và tên: Trần Thị Bảo Trâm - MSSV: 25521885
# File nộp: CE119_Lab04_25521885_MR.asm
# ==============================================================================

.data
    buffer:     .space 32
    msg_div:    .asciiz "--- KIEM THU CHIA CO DAU (BANG 16) ---\n"
    msg_itoa:   .asciiz "\n--- KIEM THU ITOA (DOI SO CO DAU SANG CHUOI) ---\n"
    newline:    .asciiz "\n"

.text
.globl main

main:
    # --------------------------------------------------------------------------
    # 1. KIỂM THỬ BẢNG 16: CHIA CÓ DẤU (div_sw va div)
    # --------------------------------------------------------------------------
    li      $v0, 4
    la      $a0, msg_div
    syscall

    # Cặp 1: 7 : 2
    li      $a0, 7
    li      $a1, 2
    jal     test_signed_div

    # Cặp 2: -7 : 2
    li      $a0, -7
    li      $a1, 2
    jal     test_signed_div

    # Cặp 3: 7 : -2
    li      $a0, 7
    li      $a1, -2
    jal     test_signed_div

    # Cặp 4: -7 : -2
    li      $a0, -7
    li      $a1, -2
    jal     test_signed_div

    # Cặp 5: 0x80000000 : -1
    li      $a0, 0x80000000
    li      $a1, -1
    jal     test_signed_div

    # --------------------------------------------------------------------------
    # 2. KIỂM THỬ ITOA (Chuyển số có dấu sang chuỗi thập phân)
    # --------------------------------------------------------------------------
    li      $v0, 4
    la      $a0, msg_itoa
    syscall

    # Test itoa với số dương
    li      $a0, 25521885
    la      $a1, buffer
    jal     itoa
    jal     print_string_result

    # Test itoa với số âm
    li      $a0, -25521885
    la      $a1, buffer
    jal     itoa
    jal     print_string_result

    # Test itoa với số đặc biệt -2147483648 (0x80000000)
    li      $a0, 0x80000000
    la      $a1, buffer
    jal     itoa
    jal     print_string_result

    # Thoát chương trình
    li      $v0, 10
    syscall


# ==============================================================================
# THỦ TỤC TRỢ GIÚP KIỂM THỬ CHIA CÓ DẤU
# ==============================================================================
test_signed_div:
    addi    $sp, $sp, -12
    sw      $ra, 8($sp)
    sw      $s0, 4($sp)
    sw      $s1, 0($sp)

    move    $s0, $a0
    move    $s1, $a1

    # In dòng div_sw
    jal     div_sw
    move    $a0, $v0
    move    $a1, $v1
    jal     print_pair

    # In dòng div phần cứng
    div     $s0, $s1
    mflo    $a0
    mfhi    $a1
    jal     print_pair

    lw      $s1, 0($sp)
    lw      $s0, 4($sp)
    lw      $ra, 8($sp)
    addi    $sp, $sp, 12
    jr      $ra

print_string_result:
    la      $a0, buffer
    li      $v0, 4
    syscall
    la      $a0, newline
    li      $v0, 4
    syscall
    jr      $ra


# ==============================================================================
# THỦ TỤC KHÔNG LÁ: div_sw
# Chia hai số 32-bit có dấu bù 2 (gọi divu_sw trên hai trị tuyệt đối)
# Tham số: $a0 = Số bị chia, $a1 = Số chia
# Trả về : $v0 = Thương, $v1 = Số dư
# ==============================================================================
div_sw:
    addi    $sp, $sp, -20
    sw      $ra, 16($sp)
    sw      $s0, 12($sp)
    sw      $s1, 8($sp)
    sw      $s2, 4($sp)         # Dấu thương
    sw      $s3, 0($sp)         # Dấu số dư

    # Dấu thương = bit31(A) XOR bit31(B)
    srl     $t0, $a0, 31
    srl     $t1, $a1, 31
    xor     $s2, $t0, $t1

    # Dấu số dư = bit31(A) (cùng dấu với số bị chia A)
    srl     $s3, $a0, 31

    # Lấy trị tuyệt đối của A
    move    $s0, $a0
    bgez    $s0, abs_B_div
    subu    $s0, $zero, $s0

abs_B_div:
    # Lấy trị tuyệt đối của B
    move    $s1, $a1
    bgez    $s1, call_divu_sw
    subu    $s1, $zero, $s1

call_divu_sw:
    move    $a0, $s0
    move    $a1, $s1
    jal     divu_sw             # $v0 = thương không dấu, $v1 = dư không dấu

    # Đổi dấu Thương nếu $s2 == 1
    beq     $s2, $zero, check_rem_sign
    subu    $v0, $zero, $v0

check_rem_sign:
    # Đổi dấu Số dư nếu $s3 == 1
    beq     $s3, $zero, div_sw_done
    subu    $v1, $zero, $v1

div_sw_done:
    lw      $s3, 0($sp)
    lw      $s2, 4($sp)
    lw      $s1, 8($sp)
    lw      $s0, 12($sp)
    lw      $ra, 16($sp)
    addi    $sp, $sp, 20
    jr      $ra


# ==============================================================================
# THỦ TỤC KHÔNG LÁ: itoa
# Đổi số nguyên có dấu bù 2 sang chuỗi thập phân
# Tham số: $a0 = giá trị có dấu, $a1 = địa chỉ bộ đệm
# Trả về : $v0 = số chữ số/ký tự
# ==============================================================================
itoa:
    addi    $sp, $sp, -12
    sw      $ra, 8($sp)
    sw      $s0, 4($sp)
    sw      $s1, 0($sp)

    move    $s0, $a0
    move    $s1, $a1

    # Nếu $a0 >= 0, gọi thẳng utoa
    bgez    $s0, itoa_pos

    # Nếu $a0 < 0: Ghi dấu '-' vào bộ đệm
    li      $t0, 45             # ASCII '-' = 45
    sb      $t0, 0($s1)
    addi    $a1, $s1, 1         # Bộ đệm cho utoa dời sang phải 1 byte

    # Lấy trị tuyệt đối của A (dùng subu xử lý đúng 0x80000000)
    subu    $a0, $zero, $s0
    jal     utoa

    addi    $v0, $v0, 1         # Cộng thêm 1 ký tự dấu '-'
    j       itoa_done

itoa_pos:
    jal     utoa

itoa_done:
    lw      $s1, 0($sp)
    lw      $s0, 4($sp)
    lw      $ra, 8($sp)
    addi    $sp, $sp, 12
    jr      $ra


# ==============================================================================
# THỦ TỤC TÁI SỬ DỤNG TỪ TN3: divu_sw, utoa, rev_range, print_pair
# ==============================================================================
divu_sw:
    bne     $a1, $zero, divu_start
    li      $v0, 0xFFFFFFFF
    move    $v1, $a0
    jr      $ra

divu_start:
    li      $v0, 0
    move    $v1, $a0
    li      $t0, 0
    move    $t1, $a1
    li      $t2, 0
    li      $t3, 33

divu_loop:
    beq     $t3, $zero, divu_done
    sltu    $t4, $t0, $t1
    bne     $t4, $zero, divu_no_sub
    sltu    $t4, $t1, $t0
    bne     $t4, $zero, divu_do_sub
    sltu    $t4, $v1, $t2
    bne     $t4, $zero, divu_no_sub

divu_do_sub:
    sltu    $t4, $v1, $t2
    subu    $v1, $v1, $t2
    subu    $t0, $t0, $t1
    subu    $t0, $t0, $t4
    sll     $v0, $v0, 1
    ori     $v0, $v0, 1
    j       divu_shift_divisor

divu_no_sub:
    sll     $v0, $v0, 1

divu_shift_divisor:
    andi    $t4, $t1, 1
    srl     $t1, $t1, 1
    srl     $t2, $t2, 1
    sll     $t4, $t4, 31
    or      $t2, $t2, $t4
    addi    $t3, $t3, -1
    j       divu_loop

divu_done:
    jr      $ra

utoa:
    addi    $sp, $sp, -20
    sw      $ra, 16($sp)
    sw      $s0, 12($sp)
    sw      $s1, 8($sp)
    sw      $s2, 4($sp)

    move    $s0, $a0
    move    $s1, $a1
    move    $s2, $a1

utoa_loop:
    move    $a0, $s0
    li      $a1, 10
    jal     divu_sw

    addi    $v1, $v1, 48
    sb      $v1, 0($s2)
    addi    $s2, $s2, 1

    move    $s0, $v0
    bne     $s0, $zero, utoa_loop

    sb      $zero, 0($s2)

    move    $a0, $s1
    li      $a1, 0
    subu    $a2, $s2, $s1
    addi    $a2, $a2, -1
    jal     rev_range

    subu    $v0, $s2, $s1

    lw      $s2, 4($sp)
    lw      $s1, 8($sp)
    lw      $s0, 12($sp)
    lw      $ra, 16($sp)
    addi    $sp, $sp, 20
    jr      $ra

rev_range:
    add     $t0, $a0, $a1
    add     $t1, $a0, $a2
rev_loop:
    bge     $t0, $t1, rev_done
    lbu     $t2, 0($t0)
    lbu     $t3, 0($t1)
    sb      $t3, 0($t0)
    sb      $t2, 0($t1)
    addi    $t0, $t0, 1
    addi    $t1, $t1, -1
    j       rev_loop
rev_done:
    jr      $ra

print_pair:
    move    $t9, $a1
    li      $v0, 34
    syscall
    li      $a0, 32
    li      $v0, 11
    syscall
    move    $a0, $t9
    li      $v0, 34
    syscall
    li      $a0, 10
    li      $v0, 11
    syscall
    jr      $ra