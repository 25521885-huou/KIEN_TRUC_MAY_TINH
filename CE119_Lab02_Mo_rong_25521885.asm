# =================================================================
# BÀI THỰC HÀNH LAB 02 - MỞ RỘNG: VẼ BIỂU ĐỒ PHỔ ĐIỂM (draw_hist)
# MSSV: 25521885
# =================================================================

.data
    # 1. Mảng điểm cá nhân T1 (n = 12)
    S:          .word 0, 8, 2, 3, 7, 10, 1, 7, 0, 3, 9, 8
    n:          .word 12

    # 2. Bảng tra grade_tab (11 byte)
    grade_tab:  .byte 0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 3

    # 3. Mảng đếm tần số hist (4 word)
    hist:       .word 0, 0, 0, 0

    # 4. Các nhãn phục vụ vẽ biểu đồ trong draw_hist
    lbl_g0:     .asciiz "g0: "
    lbl_g1:     .asciiz "g1: "
    lbl_g2:     .asciiz "g2: "
    lbl_g3:     .asciiz "g3: "
    lbl_list:   .word lbl_g0, lbl_g1, lbl_g2, lbl_g3

    str_title:  .asciiz "=== PHO DIEM SINH VIEN (HISTOGRAM) ===\n"

.text
.globl main

# =================================================================
# CHƯƠNG TRÌNH CHÍNH (MAIN) - BẮT BỘC NẰM ĐẦU PHẦN .TEXT
# =================================================================
main:
    # --- Step 1: Gọi histogram(S, n, grade_tab, hist) ---
    la      $a0, S
    lw      $a1, n
    la      $a2, grade_tab
    la      $a3, hist
    jal     histogram

    # --- Step 2: In tiêu đề ---
    li      $v0, 4
    la      $a0, str_title
    syscall

    # --- Step 3: Gọi draw_hist(hist, 4) để vẽ biểu đồ ---
    la      $a0, hist
    li      $a1, 4              # Số nhóm = 4
    jal     draw_hist

    # --- Step 4: Kết thúc chương trình ---
    li      $v0, 10
    syscall


# =================================================================
# THỦ TỤC 1: draw_hist
# =================================================================
draw_hist:
    move    $t0, $a0            # $t0 = địa chỉ mảng hist
    move    $t1, $a1            # $t1 = số nhóm (4)
    li      $t2, 0              # $t2 = chỉ số nhóm i (0..3)

dh_group_loop:
    bge     $t2, $t1, dh_done   # Nếu i >= 4 thì hoàn thành

    # 1. In nhãn nhóm "gi: "
    la      $t3, lbl_list       # $t3 = địa chỉ bảng danh sách nhãn
    sll     $t4, $t2, 2         # offset = i * 4
    add     $t3, $t3, $t4
    lw      $a0, 0($t3)         # $a0 = địa chỉ chuỗi "gi: "
    li      $v0, 4              # Syscall 4: print_string
    syscall

    # 2. Lấy số lượng sinh viên trong nhóm: count = hist[i]
    add     $t5, $t0, $t4       # $t5 = địa chỉ hist + i*4
    lw      $t6, 0($t5)         # $t6 = hist[i]

    # 3. Vòng lặp in $t6 ký tự '|'
    li      $t7, 0              # j = 0
dh_bar_loop:
    bge     $t7, $t6, dh_bar_done

    li      $a0, 124            # Mã ASCII của ký tự '|' là 124
    li      $v0, 11             # Syscall 11: print_character
    syscall

    addi    $t7, $t7, 1         # j++
    j       dh_bar_loop

dh_bar_done:
    # 4. In ký tự xuống dòng '\n' (ASCII 10)
    li      $a0, 10             # Mã ASCII của '\n'
    li      $v0, 11             # Syscall 11: print_character
    syscall

    addi    $t2, $t2, 1         # i++ (chuyển sang nhóm tiếp theo)
    j       dh_group_loop

dh_done:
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
    lw      $t2, 0($t1)         # $t2 = điểm s

    add     $t3, $a2, $t2       # tra bảng grade_tab
    lbu     $t4, 0($t3)         # $t4 = nhóm g

    sll     $t5, $t4, 2
    add     $t5, $a3, $t5
    lw      $t6, 0($t5)
    addi    $t6, $t6, 1
    sw      $t6, 0($t5)         # tăng hist[g]

    addi    $t0, $t0, 1
    j       hist_loop

hist_done:
    jr      $ra