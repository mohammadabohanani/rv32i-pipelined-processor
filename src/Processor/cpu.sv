module cpu(
    input logic clk,
    input logic rst
);


    logic [6:0] opcode;
    logic [2:0] func3;
    logic func7;
    logic br_eq;
    logic br_lt;
    logic PCsel;
    logic RegWrite;
    logic BrUn;
    logic Asel;
    logic Bsel;
    logic [1 : 0] size;
    logic load_unsigned;
    logic Mem_write;
    logic [1:0] ALU0;
    logic [1:0] Wbsel;
    logic [31 : 0] inst;

    assign func3 = inst[14 : 12];
    assign opcode = inst[6 : 0];
    assign func7 = inst[30];

    datapath dp(
        .f3(func3),
        .f7(func7),
        .BrEq(br_eq),
        .BrLT(br_lt),
        .PCsel(PCsel),
        .RegWrite(RegWrite),
        .BrUn(BrUn),
        .Asel(Asel),
        .Bsel(Bsel),
        .Mem_write(Mem_write),
        .Wbsel(Wbsel),
        .clk(clk),
        .rst(rst),
        .inst(inst),
        .ALU0(ALU0),
        .size(size),
        .load_unsigned(load_unsigned)
    );


    control_unit CU(
        .funct3(func3),
        .funct7(func7),
        .opcode(opcode),
        .PCsel(PCsel),
        .RegWrite(RegWrite),
        .BrUn(BrUn),
        .Asel(Asel),
        .Bsel(Bsel),
        .Mem_write(Mem_write),
        .Wbsel(Wbsel),
        .ALU0(ALU0),
        .BrEq(br_eq),
        .BrLT(br_lt),
        .size(size),
        .load_unsigned(load_unsigned)
    );





endmodule