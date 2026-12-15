# Fibonacci: tinh F(21) = 10946 (0x2AC2), hien len HEX
.text
        addi x1, x0, 0          # F(k-1)
        addi x2, x0, 1          # F(k)
        addi x3, x0, 20         # so vong lap
        lui  x10, 0x2           # vung du lieu 0x2000
loop:   add  x4, x1, x2         # F(k+1)
        addi x1, x2, 0
        addi x2, x4, 0
        addi x3, x3, -1
        bne  x3, x0, loop
        sw   x2, 0(x10)         # Mem[0x2000] = F(21)
        lui  x18, 0x8
        addi x18, x18, -256     # 0x7F00
        sw   x2, 0(x18)         # HEX = 00002AC2
end:    jal  x0, end
