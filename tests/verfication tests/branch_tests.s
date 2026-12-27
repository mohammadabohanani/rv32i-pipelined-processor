# Initialization
add x28, x0, x0      # x28 = 0 (Base address for DMEM)
addi x29, x0, 1      # x29 = 1 (Error flag value)
addi x30, x0, 2
sw   x30, 48(x0)      # end marker

# Test 0: BEQ (Taken)
addi x1, x0, 5
addi x2, x0, 5
beq x1, x2, pass_0
sw x29, 0(x28)       # Fail: Did not branch when equal
pass_0:

# Test 1: BEQ (Not Taken)
addi x1, x0, 5
addi x2, x0, 6
beq x1, x2, fail_1
beq x0, x0, pass_1   # Success: Unconditional jump over the failure log
fail_1: 
sw x29, 4(x28)       # Fail: Branched when not equal
pass_1:

# Test 2: BNE (Taken)
addi x1, x0, 5
addi x2, x0, 6
bne x1, x2, pass_2
sw x29, 8(x28)       # Fail: Did not branch when not equal
pass_2:

# Test 3: BNE (Not Taken)
addi x1, x0, 5
bne x1, x1, fail_3
beq x0, x0, pass_3
fail_3: 
sw x29, 12(x28)      # Fail: Branched when equal
pass_3:

# Test 4: BLT (Taken - Signed)
addi x1, x0, -5
addi x2, x0, 5
blt x1, x2, pass_4
sw x29, 16(x28)      # Fail: Did not branch on Less Than
pass_4:

# Test 5: BLT (Not Taken - Signed)
addi x1, x0, 5
addi x2, x0, -5
blt x1, x2, fail_5
beq x0, x0, pass_5
fail_5: 
sw x29, 20(x28)      # Fail: Branched on Greater Than
pass_5:

# Test 6: BGE (Taken - Greater Than)
addi x1, x0, 5
addi x2, x0, -5
bge x1, x2, pass_6
sw x29, 24(x28)      # Fail: Did not branch on Greater Than
pass_6:

# Test 7: BGE (Taken - Equal)
addi x1, x0, 5
bge x1, x1, pass_7
sw x29, 28(x28)      # Fail: Did not branch on Equal
pass_7:

# Test 8: BLTU (Taken - Unsigned)
addi x1, x0, 5
addi x2, x0, -1      # -1 is 0xFFFFFFFF (Max Unsigned)
bltu x1, x2, pass_8
sw x29, 32(x28)      # Fail: Unsigned logic treated -1 as a negative number
pass_8:

# Test 9: BGEU (Taken - Unsigned)
addi x1, x0, -1      # 0xFFFFFFFF
addi x2, x0, 5
bgeu x1, x2, pass_9
sw x29, 36(x28)      # Fail: Unsigned logic treated -1 as a negative number
pass_9:

# Test 10: JAL (Forward Jump)
jal x0, pass_10
sw x29, 40(x28)      # Fail: JAL did not jump over this instruction
pass_10:

# Test 11: JAL Link Saving and JALR
jal x1, target_jal   # JAL saves PC+4 (address of the SW below) into x1
sw x29, 44(x28)      # Fail A: JAL didn't jump over this

target_jal:
# x1 now holds the address of the SW instruction above.
# We want to use JALR to jump 16 bytes ahead to pass_11.
addi x1, x1, 16      
jalr x0, x1, 0       
sw x29, 44(x28)      # Fail B: JALR calculated the wrong address or didn't jump
pass_11:

done:
addi x31, x0, 1      # Mark test sequence as complete

halt:
beq x0, x0, halt     # Trap the processor here