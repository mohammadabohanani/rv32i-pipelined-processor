# Initialization
add x28, x0, x0      # x28 = 0 (Base address for errors)
addi x29, x0, 1      # x29 = 1 (Error flag)
addi x30, x0, 2
sw   x30, 40(x0)      # end marker
addi x27, x0, 100    # x27 = 100 (Safe DMEM scratchpad)

# Test 0: SW / LW (Offset 0)
addi x1, x0, 2047
sw x1, 0(x27)
lw x2, 0(x27)
beq x1, x2, pass_0   # (+8)
sw x29, 0(x28)       # Fail 0
pass_0:

# Test 1: Address Addition (Positive Offset)
addi x1, x0, 85      # 0x55
sw x1, 4(x27)        # Store at Mem[104]
lw x2, 4(x27)        # Load from Mem[104]
beq x1, x2, pass_1   # (+8)
sw x29, 4(x28)       # Fail 1: ALU offset addition failed
pass_1:

# Test 2: Address Subtraction (Negative Offset)
addi x1, x0, 170     # 0xAA
sw x1, -4(x27)       # Store at Mem[96]
lw x2, -4(x27)       # Load from Mem[96]
beq x1, x2, pass_2   # (+8)
sw x29, 8(x28)       # Fail 2: ALU offset subtraction failed
pass_2:

# Test 3: SB / LB (Positive Byte)
addi x1, x0, 127
sb x1, 0(x27)
lb x2, 0(x27)
beq x1, x2, pass_3   # (+8)
sw x29, 12(x28)      # Fail 3
pass_3:

# Test 4: SB / LB (Negative Sign Ext)
addi x1, x0, -128
sb x1, 0(x27)
lb x2, 0(x27)
beq x1, x2, pass_4   # (+8)
sw x29, 16(x28)      # Fail 4
pass_4:

# Test 5: SB / LBU (Negative Zero Ext)
addi x1, x0, -1
sb x1, 0(x27)
lbu x2, 0(x27)
addi x1, x0, 255
beq x1, x2, pass_5   # (+8)
sw x29, 20(x28)      # Fail 5
pass_5:

# Test 6: SH / LH (Positive)
addi x1, x0, 2000
sh x1, 0(x27)
lh x2, 0(x27)
beq x1, x2, pass_6   # (+8)
sw x29, 24(x28)      # Fail 6
pass_6:

# Test 7: SH / LH (Negative Sign Ext)
addi x1, x0, -2
sh x1, 0(x27)
lh x2, 0(x27)
beq x1, x2, pass_7   # (+8)
sw x29, 28(x28)      # Fail 7
pass_7:

# Test 8: DMEM Byte Write-Mask Check!
addi x1, x0, -1      # 0xFFFFFFFF
sw x1, 8(x27)        # Mem[108] = 0xFFFFFFFF
sb x0, 8(x27)        # Overwrite bottom byte with 0x00
lw x2, 8(x27)        # Load full word from Mem[108]
addi x1, x0, -256    # Expected: 0xFFFFFF00
beq x1, x2, pass_8   # (+8)
sw x29, 32(x28)      # Fail 8: SB corrupted adjacent bytes!
pass_8:

# Test 9: DMEM Halfword Write-Mask Check!
addi x1, x0, -1      # 0xFFFFFFFF
sw x1, 12(x27)       # Mem[112] = 0xFFFFFFFF
sh x0, 12(x27)       # Overwrite bottom half with 0x0000
lw x2, 12(x27)       # Load full word from Mem[112]
addi x1, x0, -1      # Manually build 0xFFFF0000 (No LUI)
slli x1, x1, 16      # Expected: 0xFFFF0000
beq x1, x2, pass_9   # (+8)
sw x29, 36(x28)      # Fail 9: SH corrupted adjacent bytes!
pass_9:

done:
addi x31, x0, 1      # Mark test complete

halt:
beq x0, x0, halt     # Trap processor