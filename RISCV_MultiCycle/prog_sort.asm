# Sap xep noi bot 8 so trong bo nho, ghep ket qua thanh 8 chu so hex len HEX
# Mong doi: HEX = 013579CF
.text
        lui  x10, 0x2           # mang a[] tai 0x2000
        addi x1, x0, 9
        sw   x1, 0(x10)
        addi x1, x0, 3
        sw   x1, 4(x10)
        addi x1, x0, 15
        sw   x1, 8(x10)
        addi x1, x0, 0
        sw   x1, 12(x10)
        addi x1, x0, 7
        sw   x1, 16(x10)
        addi x1, x0, 12
        sw   x1, 20(x10)
        addi x1, x0, 5
        sw   x1, 24(x10)
        addi x1, x0, 1
        sw   x1, 28(x10)
        addi x5, x0, 7          # vong ngoai: 7 luot
outer:  addi x6, x0, 0          # offset = 0
        addi x7, x0, 7          # vong trong: 7 cap
inner:  add  x8, x10, x6
        lw   x1, 0(x8)          # a[i]
        lw   x2, 4(x8)          # a[i+1]
        slt  x3, x2, x1         # a[i+1] < a[i] ?
        beq  x3, x0, noswap
        sw   x2, 0(x8)          # doi cho
        sw   x1, 4(x8)
noswap: addi x6, x6, 4
        addi x7, x7, -1
        bne  x7, x0, inner
        addi x5, x5, -1
        bne  x5, x0, outer
        addi x9, x0, 0          # ghep 8 so thanh 1 word
        addi x6, x0, 0
        addi x7, x0, 8
pack:   add  x9, x9, x9         # x9 <<= 4 (khong co lenh dich: nhan doi 4 lan)
        add  x9, x9, x9
        add  x9, x9, x9
        add  x9, x9, x9
        add  x8, x10, x6
        lw   x1, 0(x8)
        add  x9, x9, x1
        addi x6, x6, 4
        addi x7, x7, -1
        bne  x7, x0, pack
        lui  x18, 0x8
        addi x18, x18, -256
        sw   x9, 0(x18)         # HEX = 013579CF
end:    jal  x0, end
