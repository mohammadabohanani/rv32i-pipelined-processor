# RISC-V CPU Documentation

## 1. CPU Architecture

While the overall microarchitecture resembles a classic 5-stage pipelined RISC-V processor, there is an architectural twist regarding the placement of the Control Unit (CU), which is typically located in the ID stage.

Initially, placing the CU in ID caused it to depend on three inputs spanning two different stages (ID and EX—such as branch/zero comparison flags). To eliminate that cross-stage dependency, I moved the CU into the EX stage. However, relocating the CU introduced a new timing mismatch with the Immediate Generator (ImmGen): ImmGen operates in the ID stage so immediates are ready before EX, meaning any control signal routed back from the CU in EX would be one cycle out of sync—reflecting the older instruction in EX rather than the instruction currently being decoded in ID.

I resolved this by integrating a lightweight, independent opcode decoder directly inside ImmGen. Decoupling ImmGen from the CU allows it to select the proper immediate format locally in ID and removes the control wire between CU and ImmGen, as shown below:

![CPU Architecture](images/rv32i_architecture.svg)



## 2. Debugging and Verification

### Bug 1
## Bug 1 – Incorrect Branching in B-Type Instructions

### Test Description

One of the tests performed during the single-cycle CPU verification was to check whether B-type instructions were functioning correctly.

The test used the following instruction:

```asm
BEQ rs1, rs2, label
```

With the following values:
- `rs1 = 5`
- `rs2 = 5`
- `label = 0x00000010`
- Instruction address = `0x00000008`

Since both source registers contain the same value, the branch condition should be satisfied. Therefore, the PC should jump to `0x00000010` instead of proceeding to the next sequential instruction.

### Observed Behavior

However, the waveform showed that the PC continued incrementing sequentially instead of jumping to the branch target.

![waveform_image](images/Bug%201_1%20.png)

### Root Cause

The select signal controlling the PC multiplexer was stuck at `0`, preventing the branch target from being selected.

As visible in the last waveform signal, the PC multiplexer select line remained low even when the branch condition was satisfied.

### Solution and Verification

The connection between the PC multiplexer select line and the Control Unit was corrected.

After fixing the connection, the branch instruction successfully selected the branch target, and the PC jumped to the expected address, `0x00000010`.

![waveform image 2](images/Bug%201_2.png)







### Bug 2

While running the memory load/store test suite (S-type_tests.s), most of the tests failed as shown below:

![tests results](images/Bug2_1.png)

After analyzing the simulation waveform (cpu_tb.vcd), I traced the issue to the hazard_detection unit failing to stall on load-use hazards. Looking at which tests happened to pass revealed a clear pattern: every passing test (Test 5, Test 8, and Test 9) had at least one independent instruction (addi / slli) between the load (lw/lbu) and beq. That extra instruction acted as a natural buffer, giving the load time to reach MEM/WB so forwarding could resolve the dependency without a stall bubble. In all other tests, beq immediately followed the load, causing beq to evaluate stale data before the memory read completed:

![no stalls](images/bug2_2.png)

Inspecting hazard_detection.sv revealed the root cause: the module took only a single opcode input and used it to represent two different pipeline stages at once—treating it as the incoming consumer instruction in ID (to set Rs1_use and Rs2_use) and as the older producer instruction in EX (to check for a load opcode 7'b0000011):

![same opcode](images/Bug2_3.png)

I fixed the bug by splitting the single opcode port into two stage-specific inputs:

ID_opcode (from IF/ID): Determines whether the incoming instruction in Decode actually reads Rs1 or Rs2.

EX_opcode (from ID/EX): Checks whether the instruction currently in Execute is a load (7'b0000011) writing to a non-zero Rd.

![final tests results](images/Bug2_4.png)







### Bug 3

While running the branch and jump test suite (specifically Test #11 in the branch assembly file), JALR failed to jump and instead fell through sequentially to the next instruction (PC + 4). Unlike the previous datapath/hazard bug, the pipeline wiring itself was already intact—the root cause was in control_unit.sv. I had assumed JALR (7'b1100111) could share the same control case as JAL (7'b1101111), overlooking that JAL jumps to a PC-relative J-type offset (PC + imm) while JALR jumps to an I-type register-indirect target ((Rs1 + imm) & ~1), which requires distinct ALU source and PC-mux control signals:

![waveform](images/Bug3_1.png)

After adding a dedicated 7'b1100111 case for JALR in the control unit to assert the proper I-type immediate and target-selection signals, all tests in the suite passed:

![fixing the bug](/images/Bug3_2.png)
