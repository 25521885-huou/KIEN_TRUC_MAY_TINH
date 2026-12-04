# ==============================================================================
# TRƯỜNG ĐẠI HỌC CÔNG NGHỆ THÔNG TIN - ĐHQG-HCM
# KHOA KỸ THUẬT MÁY TÍNH
# CE119 - THỰC HÀNH KIẾN TRÚC MÁY TÍNH (LAB 04 - TN1)
# Họ và tên: Trần Thị Bảo Trâm - MSSV: 25521885
# ==============================================================================

.data
    # Dãy 5 cặp số từ Bảng 5 (gồm 10 từ nhớ)
    # Cặp 1: 0x7FFFFFFF, 0x00000001
    # Cặp 2: 0xFFFFFFFF, 0x00000001
    # Cặp 3: 0x80000000, 0x80000000
    # Cặp 4: 0x00000001, 0x00000002
    # Cặp 5 (P5): 0x80000000, 0xFFFFFFFF
    pairs:      .word 0x7FFFFFFF, 0x00000001
                .word 0xFFFFFFFF, 0x00000001
                .word 0x80000000, 0x80000000
                .word 0x00000001, 0x00000002
                .word 0x80000000, 0xFFFFFFFF

    num_pairs:  .word 5

.text
.globl main

main:
    # --------------------------------------------------------------------------
    # BƯỚC 1.2: Thử nghiệm lệnh addu và add trên 2 cặp đầu tiên
    # --------------------------------------------------------------------------
    # 1. Cặp 1 với addu (không sinh ngoại lệ)
    li      $t0, 0x7FFFFFFF
    li      $t1, 0x00000001
    addu    $t2, $t0, $t1       # $t2 = 0x80000000

    # 2. Cặp 2 với addu (không sinh ngoại lệ)
    li      $t0, 0xFFFFFFFF
    li      $t1, 0x00000001
    addu    $t2, $t0, $t1       # $t2 = 0x00000000

    # Lưu ý: Nếu muốn thử lệnh 'add' gây bẫy ngoại lệ overflow ở Bước 1.2:
    # Bỏ dấu comment lệnh 'add' dưới đây khi chạy kiểm chứng Bảng 6.
    # add   $t2, $t0, $t1

    # --------------------------------------------------------------------------
    # BƯỚC 1.3: Duyệt mảng 5 cặp số, gọi add_flags và in bảng print_pair
    # --------------------------------------------------------------------------
    la      $s0, pairs          # $s0 = Địa chỉ con trỏ mảng cặp số
    lw      $s1, num_pairs      # $s1 = Số lượng cặp (5)
    li      $s2, 0              # $s2 = Chỉ số i = 0

loop_pairs:
    bge     $s2, $s1, end_pairs # Nếu i >= 5 -> Kết thúc vòng lặp

    # Nạp A và B từ mảng
    lw      $a0, 0($s0)         # $a0 = A
    lw      $a1, 4($s0)         # $a1 = B

    # Gọi thủ tục add_flags (trả về $v0 = Tong, $v1 = C + 2V)
    jal     add_flags

    # Chuẩn bị tham số in cho print_pair ($a0 = Tong, $a1 = Ma co)
    move    $a0, $v0            # $a0 = Tổng 32-bit
    move    $a1, $v1            # $a1 = Mã cờ (C + 2V)
    jal     print_pair

    # Tăng con trỏ và chỉ số
    addi    $s0, $s0, 8         # Mỗi cặp chiếm 2 words (8 bytes)
    addi    $s2, $s2, 1
    j       loop_pairs

end_pairs:
    # Thoát chương trình
    li      $v0, 10
    syscall


# ==============================================================================
# THỦ TỤC LÁ: add_flags
# Tham số : $a0 = A, $a1 = B
# Kết quả : $v0 = 32 bit thấp của A + B
#           $v1 = C + 2V (mã cờ: 0, 1, 2 hoặc 3)
# Ràng buộc: Không rẽ nhánh/nhảy (trừ jr $ra), không dùng add/addi/sub. Tối đa 10 lệnh.
# ==============================================================================
add_flags:
    addu    $v0, $a0, $a1       # 1. Tính tổng 32-bit (v0 = A + B)
    sltu    $t0, $v0, $a0       # 2. Tính cờ nhớ C (t0 = 1 nếu v0 < A, ngược lại = 0)
    xor     $t1, $a0, $a1       # 3. Kiem tra khac dau A va B
    xor     $t2, $a0, $v0       # 4. Kiem tra khac dau A va Tong V
    nor     $t1, $t1, $zero     # 5. Dao bit: t1 bit 31 = 1 neu A va B cung dau
    and     $t1, $t1, $t2       # 6. t1 bit 31 = 1 neu xay ra tran Overflow
    srl     $t1, $t1, 31        # 7. Dich bit 31 ve bit 0 -> t1 = cờ V (0 hoac 1)
    sll     $t1, $t1, 1         # 8. Tính 2 * V
    addu    $v1, $t0, $t1       # 9. Ma co v1 = C + 2*V
    jr      $ra                 # 10. Tro ve


# ==============================================================================
# THỦ TỤC CẤP SẴN: print_pair (Bước 0.2)
# In $a0 va $a1 dang hex, cach nhau dau cach, roi xuong dong
# Vào: $a0, $a1; Dùng: $t9, $v0; Không gọi thủ tục khác
# ==============================================================================
print_pair:
    move    $t9, $a1
    li      $v0, 34             # In so nguyen dang hex
    syscall
    li      $a0, 32             # In dau cach (ASCII 32)
    li      $v0, 11
    syscall
    move    $a0, $t9
    li      $v0, 34             # In so nguyen dang hex
    syscall
    li      $a0, 10             # In dau xuong dong (ASCII 10)
    li      $v0, 11
    syscall
    jr      $ra