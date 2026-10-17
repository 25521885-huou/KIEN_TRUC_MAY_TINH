.data
    notes:       .byte 64, 64, 65, 67, 67, 65, 64, 62, 60, 60, 62, 64, 64, 62, 62
    durations:   .byte 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 3, 1, 4
    num_notes:   .word 15

    pitch_shift: .word 5        # a = 5
    tempo_unit:  .word 230      # 150 + 10*8 = 230 ms
    instrument:  .word 0        # b % 4 = 0 (Piano)
    volume:      .word 100

    msg_start:   .asciiz "Bat dau phat giai dieu Ode to Joy...\n"
    msg_end:     .asciiz "\nHoan tat!\n"
    msg_proj:    .asciiz "Tong du kien (ms): "
    msg_meas:    .asciiz "Thoi gian do duoc (ms): "
    space:       .asciiz " "
    newline:     .asciiz "\n"

.text
main:
    li      $v0, 4
    la      $a0, msg_start
    syscall

    # Đo thời gian bắt đầu (Syscall 30)
    li      $v0, 30
    syscall
    move    $s6, $a0            # $s6 = t_start

    li      $s0, 0              # i = 0
    lw      $s1, num_notes
    li      $s7, 0              # $s7 = tổng dự kiến tích lũy

play_loop:
    bge     $s0, $s1, end_play

    # 1. Cao độ = pitch + a
    lbu     $t0, notes($s0)
    lw      $t1, pitch_shift
    add     $s2, $t0, $t1       # $s2 = pitch_actual

    # 2. Thời lượng = nhịp * 230
    lbu     $t0, durations($s0)
    lw      $t1, tempo_unit
    mul     $s3, $t0, $t1       # $s3 = duration_ms
    add     $s7, $s7, $s3       # Tích lũy tổng dự kiến

    # In ra dòng <cao do> <ms>
    li      $v0, 1
    move    $a0, $s2
    syscall

    li      $v0, 4
    la      $a0, space
    syscall

    li      $v0, 1
    move    $a0, $s3
    syscall

    li      $v0, 4
    la      $a0, newline
    syscall

    # Phát nốt (Syscall 33)
    move    $a0, $s2
    move    $a1, $s3
    lw      $a2, instrument
    lw      $a3, volume
    li      $v0, 33
    syscall

    addi    $s0, $s0, 1
    j       play_loop

end_play:
    # Đo thời gian kết thúc (Syscall 30)
    li      $v0, 30
    syscall
    sub     $s5, $a0, $s6       # $s5 = t_measured = t_end - t_start

    # In tổng dự kiến
    li      $v0, 4
    la      $a0, msg_proj
    syscall

    li      $v0, 1
    move    $a0, $s7
    syscall

    li      $v0, 4
    la      $a0, newline
    syscall

    # In thời gian đo được
    li      $v0, 4
    la      $a0, msg_meas
    syscall

    li      $v0, 1
    move    $a0, $s5
    syscall

    li      $v0, 4
    la      $a0, msg_end
    syscall

    li      $v0, 10
    syscall