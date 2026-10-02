module InstructionMemory(
    input  logic [31:0] PC,
    output logic [31:0] instruction
);

    logic [31:0] memory [0:1023];

    assign instruction = memory[PC[31:2]];

endmodule