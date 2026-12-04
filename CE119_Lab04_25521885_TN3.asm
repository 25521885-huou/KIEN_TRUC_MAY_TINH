# ==============================================================================
# TRƯỜNG ĐẠI HỌC CÔNG NGHỆ THÔNG TIN - ĐHQG-HCM
# KHOA KỸ THUẬT MÁY TÍNH
# CE119 - THỰC HÀNH KIẾN TRÚC MÁY TÍNH (LAB 04 - TN3)
# Họ và tên: Trần Thị Bảo Trâm - MSSV: 25521885
# ==============================================================================

.data
    buffer:     .space 32
    slash_str:  .asciiz " / "
    newline:    .asciiz "\n"

.text
.globl main

main:
    # --------------------------------------------------------------------------
    # BƯỚC 3.2: Kiểm thử phép chia divu_sw và divu phần cứng
    # --------------------------------------------------------------------------
    # 1. 100 : 7
    li      $a0, 100
    li      $a1, 7
    jal     test_div

    # 2. 0xFFFFFFFF : 10
    li      $a0, 0xFFFFFFFF
    li      $a1, 10
    jal     test_div

    # 3. 7 : 10
    li      $a0, 7
    li      $a1, 10
    jal     test_div

    # 4. N : 10 (N = 25521885)
    li      $a0, 25521885
    li      $a1, 10
    jal     test_div

    # 5. 12345 : 0 (Chia cho 0)
    li      $a0, 12345
    li      $a1, 0
    jal     test_div

    # --------------------------------------------------------------------------
    # BƯỚC 3.3: Kiểm thử utoa đổi số sang chuỗi thập phân
    # --------------------------------------------------------------------------
    li      $a0, 25521885       # Test N với utoa
    la      $a1, buffer
    jal     utoa

    # In chuỗi kết quả
    la      $a0, buffer
    li      $v0, 4
    syscall

    # Thoát chương trình
    li      $v0, 10
    syscall

# ==============================================================================
# THỦ TỤC TRỢ GIÚP: test_div
# ==============================================================================
test_div:
    addi    $sp, $sp, -12
    sw      $ra, 8($sp)
    sw      $s0, 4($sp)
    sw      $s1, 0($sp)

    move    $s0, $a0
    move    $s1, $a1

    # Call divu_sw
    jal     divu_sw
    move    $a0, $v0            # Thương
    move    $a1, $v1            # Số dư
    jal     print_pair

    # Call divu phần cứng
    beq     $s1, $zero, div_zero_hw
    divu    $s0, $s1
    mflo    $a0
    mfhi    $a1
    j       print_hw

div_zero_hw:
    li      $a0, 0
    move    $a1, $s0

print_hw:
    jal     print_pair

    lw      $s1, 0($sp)
    lw      $s0, 4($sp)
    lw      $ra, 8($sp)
    addi    $sp, $sp, 12
    jr      $ra

# ==============================================================================
# THỦ TỤC LÁ: divu_sw
# Chia hai số 32-bit không dấu bằng giải thuật dịch-cộng (33 bước)
# Tham số: $a0 = Số bị chia, $a1 = Số chia
# Trả về : $v0 = Thương, $v1 = Số dư
# ==============================================================================
divu_sw:
    # Kiểm tra chia cho 0
    bne     $a1, $zero, divu_start
    li      $v0, 0xFFFFFFFF
    move    $v1, $a0
    jr      $ra

divu_start:
    li      $v0, 0              # Thương = 0
    move    $v1, $a0            # Số dư = Số bị chia (32-bit thấp)
    li      $t0, 0              # Số dư 32-bit cao = 0
    move    $t1, $a1            # Số chia 32-bit cao = Số chia
    li      $t2, 0              # Số chia 32-bit thấp = 0
    li      $t3, 33             # Đếm 33 bước lặp

divu_loop:
    beq     $t3, $zero, divu_done

    # So sánh Số chia 64-bit ($t1:$t2) với Số dư 64-bit ($t0:$v1)
    sltu    $t4, $t0, $t1
    bne     $t4, $zero, divu_no_sub
    sltu    $t4, $t1, $t0
    bne     $t4, $zero, divu_do_sub
    sltu    $t4, $v1, $t2
    bne     $t4, $zero, divu_no_sub

divu_do_sub:
    # Số dư = Số dư - Số chia
    sltu    $t4, $v1, $t2
    subu    $v1, $v1, $t2
    subu    $t0, $t0, $t1
    subu    $t0, $t0, $t4

    # Dịch trái Thương và gán bit 0 = 1
    sll     $v0, $v0, 1
    ori     $v0, $v0, 1
    j       divu_shift_divisor

divu_no_sub:
    # Dịch trái Thương
    sll     $v0, $v0, 1

divu_shift_divisor:
    # Dịch phải Số chia 64-bit ($t1:$t2) 1 bit
    andi    $t4, $t1, 1
    srl     $t1, $t1, 1
    srl     $t2, $t2, 1
    sll     $t4, $t4, 31
    or      $t2, $t2, $t4

    addi    $t3, $t3, -1
    j       divu_loop

divu_done:
    jr      $ra

# ==============================================================================
# THỦ TỤC KHÔNG LÁ: utoa
# Đổi số nguyên không dấu sang chuỗi thập phân
# ==============================================================================
utoa:
    addi    $sp, $sp, -20
    sw      $ra, 16($sp)
    sw      $s0, 12($sp)
    sw      $s1, 8($sp)
    sw      $s2, 4($sp)

    move    $s0, $a0            # Giá trị
    move    $s1, $a1            # Bộ đệm
    move    $s2, $a1            # Con trỏ ghi

utoa_loop:
    move    $a0, $s0
    li      $a1, 10
    jal     divu_sw             # $v0 = thương, $v1 = dư

    addi    $v1, $v1, 48        # Đổi chữ số sang ASCII
    sb      $v1, 0($s2)
    addi    $s2, $s2, 1

    move    $s0, $v0
    bne     $s0, $zero, utoa_loop

    sb      $zero, 0($s2)       # Byte kết thúc null

    # Đảo ngược chuỗi chữ số
    move    $a0, $s1
    li      $a1, 0
    subu    $a2, $s2, $s1
    addi    $a2, $a2, -1
    jal     rev_range

    subu    $v0, $s2, $s1       # Trả về số chữ số

    lw      $s2, 4($sp)
    lw      $s1, 8($sp)
    lw      $s0, 12($sp)
    lw      $ra, 16($sp)
    addi    $sp, $sp, 20
    jr      $ra

# ==============================================================================
# THỦ TỤC LÁ: rev_range (Đảo chuỗi tại chỗ)
# ==============================================================================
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

# ==============================================================================
# THỦ TỤC CẤP SẴN: print_pair (Bước 0.2)
# ==============================================================================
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