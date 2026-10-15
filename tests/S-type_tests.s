# Initialization
00000E33    # add x28, x0, x0      # x28 = 0 (Base address for errors)
00100E93    # addi x29, x0, 1      # x29 = 1 (Error flag)
06400D93    # addi x27, x0, 100    # x27 = 100 (Safe DMEM scratchpad)

# Test 0: SW / LW (Offset 0)
7FF00093    # addi x1, x0, 2047
001DA023    # sw x1, 0(x27)
000DA103    # lw x2, 0(x27)
00208463    # beq x1, x2, pass_0   (+8)
01DE0223    # sw x29, 0(x28)       # Fail 0
# pass_0:

# Test 1: Address Addition (Positive Offset)
05500093    # addi x1, x0, 85      # 0x55
001DA223    # sw x1, 4(x27)        # Store at Mem[104]
004DA103    # lw x2, 4(x27)        # Load from Mem[104]
00208463    # beq x1, x2, pass_1   (+8)
01DE2223    # sw x29, 4(x28)       # Fail 1: ALU offset addition failed
# pass_1:

# Test 2: Address Subtraction (Negative Offset)
0AA00093    # addi x1, x0, 170     # 0xAA
FE1DAE23    # sw x1, -4(x27)       # Store at Mem[96]
FFCDA103    # lw x2, -4(x27)       # Load from Mem[96]
00208463    # beq x1, x2, pass_2   (+8)
01DE2423    # sw x29, 8(x28)       # Fail 2: ALU offset subtraction failed
# pass_2:

# Test 3: SB / LB (Positive Byte)
07F00093    # addi x1, x0, 127
001D8023    # sb x1, 0(x27)
000D8103    # lb x2, 0(x27)
00208463    # beq x1, x2, pass_3   (+8)
01DE2623    # sw x29, 12(x28)      # Fail 3
# pass_3:

# Test 4: SB / LB (Negative Sign Ext)
F8000093    # addi x1, x0, -128
001D8023    # sb x1, 0(x27)
000D8103    # lb x2, 0(x27)
00208463    # beq x1, x2, pass_4   (+8)
01DE2823    # sw x29, 16(x28)      # Fail 4
# pass_4:

# Test 5: SB / LBU (Negative Zero Ext)
FFF00093    # addi x1, x0, -1
001D8023    # sb x1, 0(x27)
000DC103    # lbu x2, 0(x27)
0FF00093    # addi x1, x0, 255
00208463    # beq x1, x2, pass_5   (+8)
01DE2A23    # sw x29, 20(x28)      # Fail 5
# pass_5:

# Test 6: SH / LH (Positive)
7D000093    # addi x1, x0, 2000
001D9023    # sh x1, 0(x27)
000D9103    # lh x2, 0(x27)
00208463    # beq x1, x2, pass_6   (+8)
01DE2C23    # sw x29, 24(x28)      # Fail 6
# pass_6:

# Test 7: SH / LH (Negative Sign Ext)
FFE00093    # addi x1, x0, -2
001D9023    # sh x1, 0(x27)
000D9103    # lh x2, 0(x27)
00208463    # beq x1, x2, pass_7   (+8)
01DE2E23    # sw x29, 28(x28)      # Fail 7
# pass_7:

# Test 8: DMEM Byte Write-Mask Check!
FFF00093    # addi x1, x0, -1      # 0xFFFFFFFF
001DA423    # sw x1, 8(x27)        # Mem[108] = 0xFFFFFFFF
000D8423    # sb x0, 8(x27)        # Overwrite bottom byte with 0x00
008DA103    # lw x2, 8(x27)        # Load full word from Mem[108]
F0000093    # addi x1, x0, -256    # Expected: 0xFFFFFF00
00208463    # beq x1, x2, pass_8   (+8)
03D02023    # sw x29, 32(x28)      # Fail 8: SB corrupted adjacent bytes!
# pass_8:

# Test 9: DMEM Halfword Write-Mask Check!
FFF00093    # addi x1, x0, -1      # 0xFFFFFFFF
001DA623    # sw x1, 12(x27)       # Mem[112] = 0xFFFFFFFF
000D9623    # sh x0, 12(x27)       # Overwrite bottom half with 0x0000
00CDA103    # lw x2, 12(x27)       # Load full word from Mem[112]
FFF00093    # addi x1, x0, -1      # Manually build 0xFFFF0000 (No LUI)
01009093    # slli x1, x1, 16      # Expected: 0xFFFF0000
00208463    # beq x1, x2, pass_9   (+8)
03DE2223    # sw x29, 36(x28)      # Fail 9: SH corrupted adjacent bytes!
# pass_9:

# done:
00100F93    # addi x31, x0, 1      # Mark test complete

# halt:
00000063    # beq x0, x0, halt     # Trap processor