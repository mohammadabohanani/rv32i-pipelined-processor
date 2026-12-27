# Initialization
add x28, x0, x0      # x28 = 0 (Base address for DMEM)
addi x29, x0, 1      # x29 = 1 (Error flag value to write to DMEM)
addi x30, x0, 2
sw   x30, 64(x0)      # end marker

# Test 0: ADDI (Positive Immediate)
addi x1, x0, 15      
addi x2, x0, 15      
beq x1, x2, pass_0   
sw x29, 0(x28)       
pass_0:

# Test 1: ADDI (Negative Immediate)
addi x1, x0, -20     
addi x2, x0, -20     
beq x1, x2, pass_1
sw x29, 4(x28)       
pass_1:

# Test 2: ADDI (Zero Immediate)
addi x1, x0, 0       
beq x1, x0, pass_2
sw x29, 8(x28)       
pass_2:

# Test 3: ADD (Positive + Positive)
addi x1, x0, 25
addi x2, x0, 15
add x3, x1, x2       
addi x4, x0, 40      
beq x3, x4, pass_3
sw x29, 12(x28)      
pass_3:

# Test 4: ADD (Positive + Negative)
addi x1, x0, 30
addi x2, x0, -10
add x3, x1, x2       
addi x4, x0, 20      
beq x3, x4, pass_4
sw x29, 16(x28)      
pass_4:

# Test 5: ADD (Negative + Negative)
addi x1, x0, -15
addi x2, x0, -25
add x3, x1, x2       
addi x4, x0, -40     
beq x3, x4, pass_5
sw x29, 20(x28)      
pass_5:

# Test 6: SUB (Positive - Positive, Result Positive)
addi x1, x0, 50
addi x2, x0, 20
sub x3, x1, x2       
addi x4, x0, 30      
beq x3, x4, pass_6
sw x29, 24(x28)      
pass_6:

# Test 7: SUB (Positive - Positive, Result Negative)
addi x1, x0, 10
addi x2, x0, 30
sub x3, x1, x2       
addi x4, x0, -20     
beq x3, x4, pass_7
sw x29, 28(x28)      
pass_7:

# Test 8: SUB (Negative - Negative)
addi x1, x0, -10
addi x2, x0, -30
sub x3, x1, x2       # (-10) - (-30) = 20
addi x4, x0, 20      
beq x3, x4, pass_8
sw x29, 32(x28)      
pass_8:

# Test 9: SLT (Signed: Positive < Positive)
addi x1, x0, 15
addi x2, x0, 25
slt x3, x1, x2       # 15 < 25 -> 1
beq x3, x29, pass_9
sw x29, 36(x28)      
pass_9:

# Test 10: SLT (Signed: Negative < Positive)
addi x1, x0, -5
addi x2, x0, 5
slt x3, x1, x2       # -5 < 5 -> 1
beq x3, x29, pass_10
sw x29, 40(x28)      
pass_10:

# Test 11: SLT (Signed: Positive < Negative - Should be False)
addi x1, x0, 5
addi x2, x0, -5
slt x3, x1, x2       # 5 < -5 -> 0
beq x3, x0, pass_11
sw x29, 44(x28)      
pass_11:

# Test 12: SLTU (Unsigned: Small Positive < Large Positive)
addi x1, x0, 10
addi x2, x0, 20
sltu x3, x1, x2      # 10 < 20 -> 1
beq x3, x29, pass_12
sw x29, 48(x28)      
pass_12:

# Test 13: SLTU (Unsigned: Negative vs Positive - Should be False)
addi x1, x0, -1      # -1 is 0xFFFFFFFF (max unsigned)
addi x2, x0, 5       # 5 is 0x00000005
sltu x3, x1, x2      # 0xFFFFFFFF < 5 -> 0
beq x3, x0, pass_13
sw x29, 52(x28)      
pass_13:

# Test 14: SLTI (Signed Immediate)
addi x1, x0, -10
slti x2, x1, 0       # -10 < 0 -> 1
beq x2, x29, pass_14
sw x29, 56(x28)      
pass_14:

# Test 15: SLTIU (Unsigned Immediate)
addi x1, x0, -1      # 0xFFFFFFFF
sltiu x2, x1, 10     # 0xFFFFFFFF < 10 -> 0
beq x2, x0, pass_15
sw x29, 60(x28)      
pass_15:

done:
addi x31, x0, 1      # Mark test sequence as complete

halt:
beq x0, x0, halt     # Trap the processor here