# Initialization
00000E33    # add x28, x0, x0      # x28 = 0 (Base address for DMEM)
00100E93    # addi x29, x0, 1      # x29 = 1 (Error flag value)
00200F13   # addi x30, x0, 2
03E02823   # sw x30, 48(x0)      end marker (word 12)

# Test 0: XOR
00F00093    # addi x1, x0, 15      # 01111 (15)
00900113    # addi x2, x0, 9       # 01001 (9)
0020C1B3    # xor x3, x1, x2       # 15 ^ 9 = 6
00600213    # addi x4, x0, 6
00418463    # beq x3, x4, pass_0   (+8)
01D02023    # sw x29, 0(x28)       # Fail: XOR logic incorrect
# pass_0:

# Test 1: OR
00A00093    # addi x1, x0, 10      # 01010 (10)
00500113    # addi x2, x0, 5       # 00101 (5)
0020E1B3    # or x3, x1, x2        # 10 | 5 = 15
00F00213    # addi x4, x0, 15
00418463    # beq x3, x4, pass_1   (+8)
01DE2223    # sw x29, 4(x28)       # Fail: OR logic incorrect
# pass_1:

# Test 2: AND
00E00093    # addi x1, x0, 14      # 01110 (14)
00700113    # addi x2, x0, 7       # 00111 (7)
0020F1B3    # and x3, x1, x2       # 14 & 7 = 6
00600213    # addi x4, x0, 6
00418463    # beq x3, x4, pass_2   (+8)
01DE2423    # sw x29, 8(x28)       # Fail: AND logic incorrect
# pass_2:

# Test 3: XORI (Negative Immediate sign-extension test)
00F00093    # addi x1, x0, 15      # 15
FFC0C193    # xori x3, x1, -4      # 15 ^ 0xFFFFFFFC = 0xFFFFFFF3 (-13)
FF300213    # addi x4, x0, -13
00418463    # beq x3, x4, pass_3   (+8)
01DE2623    # sw x29, 12(x28)      # Fail: XORI incorrect or sign-extend failed
# pass_3:

# Test 4: ORI
00800093    # addi x1, x0, 8
0070E193    # ori x3, x1, 7        # 8 | 7 = 15
00F00213    # addi x4, x0, 15
00418463    # beq x3, x4, pass_4   (+8)
01DE2823    # sw x29, 16(x28)      # Fail: ORI logic incorrect
# pass_4:

# Test 5: ANDI
01D00093    # addi x1, x0, 29      # 11101 (29)
00B0F193    # andi x3, x1, 11      # 29 & 11 (01011) = 9 (01001)
00900213    # addi x4, x0, 9
00418463    # beq x3, x4, pass_5   (+8)
01DE2A23    # sw x29, 20(x28)      # Fail: ANDI logic incorrect
# pass_5:

# Test 6: SLL (Shift Left Logical)
00300093    # addi x1, x0, 3       # 3
00200113    # addi x2, x0, 2       # Shift by 2
002091B3    # sll x3, x1, x2       # 3 << 2 = 12
00C00213    # addi x4, x0, 12
00418463    # beq x3, x4, pass_6   (+8)
01DE2C23    # sw x29, 24(x28)      # Fail: SLL incorrect
# pass_6:

# Test 7: SRL (Shift Right Logical - Unsigned Zero Fill)
FFF00093    # addi x1, x0, -1      # 0xFFFFFFFF (All 1s)
01F00113    # addi x2, x0, 31      # Shift right by 31
0020D1B3    # srl x3, x1, x2       # Should be 0x00000001 (Zeroes shifted in)
00100213    # addi x4, x0, 1
00418463    # beq x3, x4, pass_7   (+8)
01DE2E23    # sw x29, 28(x28)      # Fail: SRL did not shift in zeroes
# pass_7:

# Test 8: SRA (Shift Right Arithmetic - Signed Sign-bit Fill)
FF000093    # addi x1, x0, -16     # 0xFFFFFFF0 (-16)
00200113    # addi x2, x0, 2       # Shift right by 2
4020D1B3    # sra x3, x1, x2       # Should be 0xFFFFFFFC (-4)
FFC00213    # addi x4, x0, -4
00418463    # beq x3, x4, pass_8   (+8)
03D02023    # sw x29, 32(x28)      # Fail: SRA did not extend the sign bit
# pass_8:

# Test 9: SLLI (Shift Left Logical Immediate)
00500093    # addi x1, x0, 5
00309193    # slli x3, x1, 3       # 5 << 3 = 40
02800213    # addi x4, x0, 40
00418463    # beq x3, x4, pass_9   (+8)
03DE2223    # sw x29, 36(x28)      # Fail: SLLI incorrect
# pass_9:

# Test 10: SRLI (Shift Right Logical Immediate)
00F00093    # addi x1, x0, 15      # 1111 (15)
0020D193    # srli x3, x1, 2       # 15 >> 2 = 3
00300213    # addi x4, x0, 3
00418463    # beq x3, x4, pass_10  (+8)
03DE2423    # sw x29, 40(x28)      # Fail: SRLI incorrect
# pass_10:

# Test 11: SRAI (Shift Right Arithmetic Immediate)
FE000093    # addi x1, x0, -32     # -32
4030D193    # srai x3, x1, 3       # -32 >> 3 = -4
FFC00213    # addi x4, x0, -4
00418463    # beq x3, x4, pass_11  (+8)
03DE2623    # sw x29, 44(x28)      # Fail: SRAI incorrect
# pass_11:

# done:
00100F93    # addi x31, x0, 1      # Mark test sequence as complete

# halt:
00000063    # beq x0, x0, halt     # Trap the processor here