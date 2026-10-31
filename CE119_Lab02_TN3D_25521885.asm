.data
    # Chuỗi thử nghiệm (dùng cho Bước 3.5 với 8 ngoặc mở)
    str_test: .asciiz "(((((((())))))))"
    # str_test: .asciiz "{k * (a[i] + b)}"   # Thêm dấu # ở đầu dòng này để tránh bị trùng nhãn    

    str_v1:     .asciiz "Ma loi (v1) = "
    str_v0:     .asciiz "\nVi tri  (v0) = "

.text
.globl main
main:
    # --- 1. Truyền địa chỉ chuỗi vào $a0 và gọi thủ tục ---
    la      $a0, str_test
    jal     check_brackets

    # Lưu kết quả trả về
    move    $s0, $v0            # $s0 = vị trí lỗi
    move    $s1, $v1            # $s1 = mã lỗi

    # --- 2. In kết quả ra Run I/O ---
    li      $v0, 4
    la      $a0, str_v1
    syscall

    li      $v0, 1
    move    $a0, $s1
    syscall

    li      $v0, 4
    la      $a0, str_v0
    syscall

    li      $v0, 1
    move    $a0, $s0
    syscall

    # --- 3. Kết thúc chương trình ---
    li      $v0, 10
    syscall


# =================================================================
# THỦ TỤC: check_brackets
# =================================================================
check_brackets:
    move    $t0, $sp            # $t0 = LƯU $sp BAN ĐẦU
    move    $t1, $a0            # $t1 = con trỏ duyệt chuỗi
    li      $t2, 0              # $t2 = vị trí ký tự (index = 0)

cb_loop:
    lb      $t3, 0($t1)         # $t3 = ký tự hiện tại
    beq     $t3, $zero, cb_end_string

    addi    $t2, $t2, 1         # index++
    addi    $t1, $t1, 1         # ptr++

    # --- 1. Kiểm tra ngoặc mở: '(', '[', '{' ---
    beq     $t3, 40, cb_push
    beq     $t3, 91, cb_push
    beq     $t3, 123, cb_push

    # --- 2. Kiểm tra ngoặc đóng: ')', ']', '}' ---
    beq     $t3, 41, cb_check_close
    beq     $t3, 93, cb_check_close
    beq     $t3, 125, cb_check_close

    j       cb_loop

cb_push:
    addi    $sp, $sp, -4
    sw      $t3, 0($sp)
    j       cb_loop

cb_check_close:
    beq     $sp, $t0, cb_err_empty

    lw      $t4, 0($sp)
    addi    $sp, $sp, 4

    beq     $t3, 41, match_paren
    beq     $t3, 93, match_bracket
    beq     $t3, 125, match_brace

match_paren:
    bne     $t4, 40, cb_err_mismatch
    j       cb_loop

match_bracket:
    bne     $t4, 91, cb_err_mismatch
    j       cb_loop

match_brace:
    bne     $t4, 123, cb_err_mismatch
    j       cb_loop

# --- CÁC TRƯỜNG HỢP BÁO LỖI VÀ THOÁT ---
cb_err_mismatch:
    move    $v0, $t2            # vị trí ngoặc đóng
    li      $v1, 1              # mã lỗi 1
    j       cb_exit

cb_err_empty:
    move    $v0, $t2            # vị trí ngoặc đóng
    li      $v1, 2              # mã lỗi 2
    j       cb_exit

cb_end_string:
    bne     $sp, $t0, cb_err_unclosed
    li      $v0, 0              # hợp lệ
    li      $v1, 0
    j       cb_exit

cb_err_unclosed:
    addi    $v0, $t2, 1         # độ dài chuỗi + 1
    li      $v1, 3              # mã lỗi 3

cb_exit:
    move    $sp, $t0            # Khôi phục $sp
    jr      $ra