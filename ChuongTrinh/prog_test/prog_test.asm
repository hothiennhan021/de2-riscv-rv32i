# Chuong trinh kiem tra 16 lenh - RISC-V don chu ky (CE118)
# RARS: Settings > Memory Configuration > "Compact, Text at Address 0"
.text
        addi x0, x0, 5          # ghi vao x0 phai bi bo qua -> x0 = 0
        addi x1, x0, 0          # sum = 0
        addi x2, x0, 10         # n = 10
loop:   add  x1, x1, x2         # sum += n
        addi x2, x2, -1         # n--
        bne  x2, x0, loop       # lap khi n != 0  (re nhanh lui)
        lui  x3, 0x2            # x3 = 0x2000 (vung du lieu)
        sw   x1, 0(x3)          # Mem[0x2000] = 55
        sw   x2, 4(x3)          # Mem[0x2004] = 0
        lw   x4, 0(x3)          # x4 = 55
        sub  x5, x4, x1         # x5 = 0
        beq  x5, x0, ok1        # nhay toi (re nhanh toi)
        addi x31, x0, 1         # KHONG duoc chay
ok1:    beq  x1, x0, fail       # khong nhay
        addi x6, x0, -7         # x6 = -7
        slt  x7, x6, x1         # -7 < 55  -> 1
        slti x8, x1, -1         # 55 < -1  -> 0
        slti x9, x6, -6         # -7 < -6  -> 1
        and  x10, x1, x6        # 55 & -7
        or   x11, x1, x6
        xor  x12, x1, x6
        andi x13, x1, 15        # 7
        ori  x14, x0, -2048     # 0xFFFFF800 (ori cung mo rong dau)
        addi x15, x0, -1024     # bit 30 cua lenh = 1, phai la cong chu khong phai tru
        jal  x16, skip          # x16 = dia chi lenh ke tiep
        addi x31, x0, 2         # KHONG duoc chay
skip:   lui  x17, 0xABCDE
        addi x17, x17, 0x123    # x17 = 0xABCDE123
        lui  x18, 0x8
        addi x18, x18, -256     # x18 = 0x7F00 (vung IO)
        lw   x19, 8(x18)        # x19 = SW
        sw   x19, 4(x18)        # LEDR = SW
        lw   x20, 4(x18)        # doc lai LEDR
        lw   x21, 4(x3)         # x21 = Mem[0x2004] = 0
        sw   x1, 0(x18)         # HEX = 55 -> hien 00000037
        lw   x22, 0(x18)        # doc lai HEX = 55
end:    jal  x0, end            # dung tai day
fail:   addi x31, x0, 3
        jal  x0, fail
