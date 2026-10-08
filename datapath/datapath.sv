module datapath (
    input logic PCsel,
    input logic RegWrite,
    input logic BrUn,
    input logic [1 : 0] ALU0,
    input logic [2 : 0] f3,
    input logic f7,
    input logic Asel,
    input logic Bsel,
    input logic Mem_write,
    input logic [1 : 0] Wbsel,
    input logic clk,
    input logic rst,
    output logic [31 : 0]inst,
    output logic BrEq,
    output logic BrLT
);
    
    logic [31 : 0] mux_to_pc;
    logic [31 : 0] pc_to_counter;
    logic [31 : 0] counter_to_mux;
    logic [31 : 0] pc_to_imem;
    logic [31 : 0] instruction;
    logic [4 : 0] AddrD;
    logic [4 : 0] AddrA;
    logic [4 : 0] AddrB;
    logic [31 : 0] RegisterFileA_to_cmp;
    logic [31 : 0] RegisterFileB_to_cmp;
    logic [31 : 0] pc_to_ALU;
    logic [31 : 0] imm_to_ALU;
    logic [31 : 0] muxA_to_ALU;
    logic [31 : 0] muxB_to_ALU;
    logic [31 : 0] ALU_to_DMEM;
    logic [31 : 0] DMEM_output;
    logic [31 : 0] WriteBack;
    logic [3 : 0] alucon_to_alu;
    logic [6 : 0] opcode;
    logic [2 : 0] func3;
    logic func7;
    logic BrEq;
    logic BrLT;

    logic PCsel;
    logic RegWrite;
    logic BrUn;
    logic Asel;
    logic Bsel;
    logic Mem_write;
    logic [1:0] ALU0;
    logic [1:0] Wbsel;


    //////////////////////////////////////////////////
    //fetch

    always_comb begin
        AddrD = instruction [11 : 7];
        AddrA = instruction [19 : 15];
        AddrB = instruction [24 : 20];
        pc_to_imem = pc_to_counter;
        inst = instruction;
        pc_to_ALU = pc_to_counter;
        opcode = inst [6 : 0];
        func3 = inst [14 : 12];
        func7 = inst[30];
    end

    mux2_1 pc_mux (
        .res(mux_to_pc),
        .a(counter_to_mux),
        .b(ALU_to_DMEM),
        .select(PCsel)
    );

    PC program_counter (
        .next_address(mux_to_pc),
        .current_address(pc_to_counter),
        .clk(clk),
        .rst(rst)
    );

    
    cnt increase (
        .a(pc_to_counter),
        .b(counter_to_mux)
    );


    InstructionMemory imem(
        .PC(pc_to_imem),
        .instruction(instruction)
    );



    //////////////////////////////////////////////////////////
    //decode

    // Register file
    registers regs(
        .Rd(AddrD),
        .Ra(AddrA),
        .Rb(AddrB),
        .Rs1(RegisterFileA_to_cmp),
        .Rs2(RegisterFileB_to_cmp),
        .data(WriteBack),
        .clk(clk),
        .RegWrite(RegWrite),
        .rst(rst)
    );


    gen imm_gen(
        .instruction(instruction),
        .imm(imm_to_ALU)
    );

    ////////////////////////////////////////////////////////////
    //excute

    comparator comparator(
        .operandA(RegisterFileA_to_cmp),
        .operandB(RegisterFileB_to_cmp),
        .BrUn(BrUn),
        .equal(BrEq),
        .less(BrLT)
    );

    mux2_1 ALU_mux_A (
        .b(pc_to_ALU),
        .a(RegisterFileA_to_cmp),
        .res(muxA_to_ALU),
        .select(Asel)
    );

    mux2_1 ALU_mux_B (
        .b(imm_to_ALU),
        .a(RegisterFileB_to_cmp),
        .res(muxB_to_ALU),
        .select(Bsel)
    );

    con alu_ctrl(
        .res(alucon_to_alu),
        .ALUO(ALU0),
        .func3(f3),
        .func7(f7)
    );

    alu alu(
        .operand_a(muxA_to_ALU),
        .operand_b(muxB_to_ALU),
        .alu_result(ALU_to_DMEM),
        .operation(alucon_to_alu)
    );

    ////////////////////////////////////////////
    //memory access

    data_memory dmem(
        .address(ALU_to_DMEM),
        .write_data(RegisterFileB_to_cmp),
        .read_data(DMEM_output),
        .clk(clk),
        .write_enable(Mem_write)
    );



    /////////////////////////////////////////////////////////////
    // controller



    control_unit CU(
        .opcode(opcode),
        .funct3(func3),
        .funct7(func7),
        .ALU0(ALU0),
        .Asel(Asel),
        .Bsel(Bsel),
        .BrEq(BrEq),
        .BrLT(BrLT),
        .PCsel(PCsel),
        .RegWrite(RegWrite),
        .BrUn(BrUn),
        .Mem_write(Mem_write),
        .Wbsel(Wbsel)

    )


    //////////////////////////////////////////////
    //write back

    always_comb begin
        WriteBack = 0;
        case (Wbsel)

        0: begin
            WriteBack = DMEM_output;
        end

        1: begin
            WriteBack = ALU_to_DMEM;
        end

        2: begin
            WriteBack = counter_to_mux;
        end

        endcase

    end

endmodule