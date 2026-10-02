module datapath (
    input logic PCsel,
    input logic RegWrite,
    input logic BrUn,
    input logic [1 : 0] ALU0,
    input logic Asel,
    input logic Bsel,
    input logic write_enable,
    input logic [1 : 0] Wbsel,
    output logic [31 : 0]instruction,
    output logic BrEq,
    output logic BrLT    
);

    // PC
    PC_counter pc(...);

    // Instruction memory
    IMEM imem(...);

    // Decode/control
    ControlUnit control(...);

    // Register file
    RegisterFile regs(...);

    // Immediate generator
    ImGen imm_gen(...);

    // ALU control
    ALU_controller alu_ctrl(...);

    // ALU
    ALU alu(...);

    // Data memory
    DMEM dmem(...);

    // Branch comparator
    cmp comparator(...);

    // MUXes
    MUX2TO1 ...;

endmodule