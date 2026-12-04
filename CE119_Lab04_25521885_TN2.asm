# ==============================================================================
# TRUONG DAI HOC CONG NGHE THONG TIN - DHQG-HCM
# KHOA KY THUAT MAY TINH
# CE119 - THUC HANH KIEN TRUC MAY TINH (LAB 04 - TN2)
# Ho va ten: Tran Thi Bao Tram - MSSV: 25521885
# ==============================================================================

.data
    # 5 cap kiem thu theo Bang 10 (Buoc 2.3) voi N = 25521885 (0x018579FD):
    # Cap 1: 0xFFFFFFFF x 0xFFFFFFFF
    # Cap 2: 0x80000000 x 0x80000000
    # Cap 3: 0x7FFFFFFF x 0x80000000
    # Cap 4: N x N           (25521885 x 25521885)
    # Cap 5: (-N) x N        (-25521885 x 25521885)
    pairs:      .word 0xFFFFFFFF, 0xFFFFFFFF
                .word 0x80000000, 0x80000000
                .word 0x7FFFFFFF, 0x80000000
                .word 25521885,   25521885
                .word -25521885,  25521885

    num_pairs:  .word 5

.text
.globl main

main:
    # --------------------------------------------------------------------------
    # BUOC 2.2: Goi thu multu_sw voi x(5) = 11 (0x0B), y(5) = 8 (0x08)
    # Dat breakpoint tai nhan 'multu_loop' de quan sat 4 vong dau (Bang 9)
    # --------------------------------------------------------------------------
    li      $a0, 11             # x(5) = 5 + 6 = 11 (0x0B)
    li      $a1, 8              # y(5) = 13 - 5 = 8 (0x08)
    jal     multu_sw

    # --------------------------------------------------------------------------
    # BUOC 2.3: Duyet mang 5 cap so trong Bang 10, in 4 dong cho moi cap:
    #           multu_sw, multu, mult_sw, mult
    # --------------------------------------------------------------------------
    la      $s0, pairs          # $s0 = Dia chi mang 5 cap so
    lw      $s1, num_pairs      # $s1 = So cap (5)
    li      $s2, 0              # $s2 = Chi so i = 0

loop_test:
    bge     $s2, $s1, end_main  # Neu i >= 5 -> Ket thuc

    lw      $s3, 0($s0)         # $s3 = A (giu qua cac loi goi ham)
    lw      $s4, 4($s0)         # $s4 = B (giu qua cac loi goi ham)

    # 1. Goi multu_sw(A, B) -> In (cao, thap)
    move    $a0, $s3
    move    $a1, $s4
    jal     multu_sw
    move    $a0, $v1            # Nua cao 32 bit
    move    $a1, $v0            # Nua thap 32 bit
    jal     print_pair

    # 2. Lenh phan cung multu A, B -> In (hi, lo)
    multu   $s3, $s4
    mfhi    $a0
    mflo    $a1
    jal     print_pair

    # 3. Goi mult_sw(A, B) -> In (cao, thap)
    move    $a0, $s3
    move    $a1, $s4
    jal     mult_sw
    move    $a0, $v1            # Nua cao 32 bit
    move    $a1, $v0            # Nua thap 32 bit
    jal     print_pair

    # 4. Lenh phan cung mult A, B -> In (hi, lo)
    mult    $s3, $s4
    mfhi    $a0
    mflo    $a1
    jal     print_pair

    # In them 1 dong trong de de phan biet giua cac cap
    li      $a0, 10
    li      $v0, 11
    syscall

    addi    $s0, $s0, 8         # Sang cap tiep theo
    addi    $s2, $s2, 1
    j       loop_test

end_main:
    li      $v0, 10
    syscall


# ==============================================================================
# THU TUC LA: multu_sw
# Mo ta    : Nhan hai so nguyen 32-bit khong dau bang giai thuat dich-cong (32 vong)
# Tham so  : $a0 = so bi nhan (32 bit), $a1 = so nhan (32 bit)
# Tra ve   : $v0 = 32 bit thap cua tich, $v1 = 32 bit cao cua tich
# Thanh ghi: $t0 (so bi nhan thap), $t1 (so bi nhan cao), $t2 (so nhan),
#            $t3 (dem vong), $t4, $t5 (tam)
# ==============================================================================
multu_sw:
    move    $t0, $a0            # $t0 = 32 bit thap cua so bi nhan (64-bit)
    li      $t1, 0              # $t1 = 32 bit cao cua so bi nhan (64-bit)
    move    $t2, $a1            # $t2 = so nhan (32 bit)
    li      $v0, 0              # $v0 = 32 bit thap cua tich = 0
    li      $v1, 0              # $v1 = 32 bit cao cua tich = 0
    li      $t3, 32             # $t3 = bien dem 32 vong lap

multu_loop:
    # --- Buoc 1: Kiem tra bit 0 cua so nhan ($t2) ---
    andi    $t4, $t2, 1         # Lay bit 0 cua so nhan
    beq     $t4, $zero, multu_shift

    # Neu bit 0 == 1: Cong 64-bit Tich ($v1:$v0) += So bi nhan ($t1:$t0)
    addu    $t5, $v0, $t0       # Tam tinh 32 bit thap moi
    sltu    $t4, $t5, $v0       # Co nho C = 1 neu tran 32 bit thap
    move    $v0, $t5            # Cap nhat 32 bit thap cua tich
    addu    $v1, $v1, $t1       # Cong phan cao
    addu    $v1, $v1, $t4       # Cong them co nho C tu nua thap

multu_shift:
    # --- Buoc 2: Dich trai 64-bit So bi nhan ($t1:$t0) sang trai 1 bit ---
    srl     $t4, $t0, 31        # Lay bit 31 cua $t0 de chuyen sang bit 0 cua $t1
    sll     $t1, $t1, 1         # Dich trai nua cao 1 bit
    or      $t1, $t1, $t4       # Noi bit 31 cua $t0 vao bit 0 cua $t1
    sll     $t0, $t0, 1         # Dich trai nua thap 1 bit

    # --- Buoc 3: Dich phai logic So nhan ($t2) sang phai 1 bit ---
    srl     $t2, $t2, 1

    # Giam bien dem va lap lai du 32 vong
    addi    $t3, $t3, -1
    bne     $t3, $zero, multu_loop

    jr      $ra


# ==============================================================================
# THU TUC KHONG LA: mult_sw
# Mo ta    : Nhan hai so nguyen 32-bit co dau bu 2 bang cach goi multu_sw
# Tham so  : $a0 = so bi nhan (co dau), $a1 = so nhan (co dau)
# Tra ve   : $v0 = 32 bit thap cua tich, $v1 = 32 bit cao cua tich
# Thanh ghi: $s0 (luu dau ket qua), $ra (dia chi tro ve)
# ==============================================================================
mult_sw:
    # Cap phat khung ngan xep 8 byte de cat $ra va $s0
    addi    $sp, $sp, -8
    sw      $ra, 4($sp)
    sw      $s0, 0($sp)

    # Xac dinh dau cua tich: bit 31 cua ($a0 xor $a1) == 1 neu trai dau
    xor     $s0, $a0, $a1       # Bit 31 cua $s0 = 1 neu A va B khac dau

    # Lay tri tuyet doi |A| neu A < 0
    bgez    $a0, check_b_sign
    subu    $a0, $zero, $a0     # $a0 = -A

check_b_sign:
    # Lay tri tuyet doi |B| neu B < 0
    bgez    $a1, call_multu
    subu    $a1, $zero, $a1     # $a1 = -B

call_multu:
    # Goi multu_sw(|A|, |B|) -> ket qua 64-bit o ($v1:$v0)
    jal     multu_sw

    # Neu A va B cung dau ($s0 >= 0) thi giu nguyen tich
    bgez    $s0, mult_sw_done

    # Neu A va B trai dau ($s0 < 0): Lay bu 2 cua so 64-bit ($v1:$v0)
    # Bu 2 (64-bit) = Dao bit (~$v1, ~$v0) roi cong 1
    nor     $v0, $v0, $zero     # Dao tat ca bit nua thap
    nor     $v1, $v1, $zero     # Dao tat ca bit nua cao
    addu    $t0, $v0, 1         # Cong 1 vao nua thap
    sltu    $t1, $t0, $v0       # Co nho C = 1 neu $v0 ban dau la 0xFFFFFFFF
    move    $v0, $t0            # Cap nhat nua thap
    addu    $v1, $v1, $t1       # Cong co nho C vao nua cao

mult_sw_done:
    # Khoi phuc thanh ghi va thu hoi khung ngan xep
    lw      $s0, 0($sp)
    lw      $ra, 4($sp)
    addi    $sp, $sp, 8
    jr      $ra


# ==============================================================================
# THU TUC CAP SAN: print_pair (Buoc 0.2)
# ==============================================================================
print_pair:
    move    $t9, $a1
    li      $v0, 34             # in so nguyen dang hex
    syscall
    li      $a0, 32             # dau cach
    li      $v0, 11
    syscall
    move    $a0, $t9
    li      $v0, 34
    syscall
    li      $a0, 10             # xuong dong
    li      $v0, 11
    syscall
    jr      $ra