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
    input logic load_unsigned,
    input logic [1 : 0] size,
    output logic [31 : 0]inst,
    output logic BrEq,
    output logic BrLT
);
    
    logic [31 : 0] mux_to_pc;
    logic [31 : 0] pc_to_counter;
    logic [31 : 0] counter_to_mux;
    logic [31 : 0] counter_to_WB;
    logic [31 : 0] counter_to_WB_ID;
    logic [31 : 0] counter_to_WB_EXE;
    logic [31 : 0] counter_to_WB_MEM;
    logic [31 : 0] counter_to_WB_WB;
    logic [31 : 0] pc_to_imem;
    logic [31 : 0] instruction;
    logic [31 : 0] instruction_ID;
    logic [31 : 0] instruction_EXE;
    logic [4 : 0] AddrD_EXE;
    logic [4 : 0] AddrD_MEM;
    logic [4 : 0] AddrD_WB;
    logic [4 : 0] AddrA;
    logic [4 : 0] AddrB;
    logic [31 : 0] RegisterFileA_to_cmp;
    logic [31 : 0] RegisterFileB_to_cmp;
    logic [31 : 0] pc_to_ALU;
    logic [31 : 0] pc_to_ALU_ID;
    logic [31 : 0] pc_to_ALU_EXE;
    logic [31 : 0] imm_to_ALU;
    logic [31 : 0] imm_to_ALU_EXE;
    logic [31 : 0] muxA_to_ALU;
    logic [31 : 0] muxB_to_ALU;
    logic [31 : 0] ALU_to_DMEM;
    logic [31 : 0] ALU_to_DMEM_MEM;
    logic [31 : 0] ALU_to_WB;
    logic [31 : 0] ALU_to_WB_MEM;
    logic [31 : 0] ALU_to_WB_WB;
    logic [31 : 0] DMEM_output;
    logic [31 : 0] DMEM_output_WB;
    logic [31 : 0] WriteBack;
    logic [3 : 0] alucon_to_alu;
    logic [31 : 0] Rs1_EXE;
    logic [31 : 0] Rs2_EXE;
    logic [31 : 0] Rs2_MEM;
    logic Mem_write_MEM;
    logic [1 : 0] Wbsel_MEM;
    logic [1 : 0] Wbsel_WB;
    logic [1 : 0] size_MEM;
    logic load_unsigned_MEM;
    logic RegWrite_MEM;
    logic RegWrite_WB;


    //////////////////////////////////////////////////
    //pipelining

    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            instruction_ID <= 0;
            instruction_EXE <= 0;
            counter_to_WB_ID <= 0;
            counter_to_WB_EXE <= 0;
            counter_to_WB_MEM <= 0;
            counter_to_WB_WB <= 0;
            pc_to_ALU_ID <= 0;
            pc_to_ALU_EXE <= 0;
            ALU_to_DMEM_MEM <= 0;
            ALU_to_WB_MEM <= 0;
            ALU_to_WB_WB <= 0;
            imm_to_ALU_EXE <= 0;
            Rs1_EXE <= 0;
            Rs2_EXE <= 0;
            Rs2_MEM <= 0;
            DMEM_output_WB <= 0;
            AddrD_EXE <= 0;
            AddrD_MEM <= 0;
            AddrD_WB <= 0;
            Mem_write_MEM <= 0;
            Wbsel_MEM <= 0;
            Wbsel_WB <= 0;
            load_unsigned_MEM <= 0;
            size_MEM <= 0;
            RegWrite_MEM <= 0;
            RegWrite_WB <= 0;
        end
        else begin
            instruction_ID <= instruction;
            instruction_EXE <= instruction_ID;
            counter_to_WB_ID <= counter_to_WB;
            counter_to_WB_EXE <= counter_to_WB_ID;
            counter_to_WB_MEM <= counter_to_WB_EXE;
            counter_to_WB_WB <= counter_to_WB_MEM;
            pc_to_ALU_ID <= pc_to_ALU;
            pc_to_ALU_EXE <= pc_to_ALU_ID;
            ALU_to_DMEM_MEM <= ALU_to_DMEM;
            ALU_to_WB_MEM <= ALU_to_DMEM;
            ALU_to_WB_WB <= ALU_to_WB_MEM;
            Rs1_EXE <= RegisterFileA_to_cmp;
            Rs2_EXE <= RegisterFileB_to_cmp;
            Rs2_MEM <= Rs2_EXE;
            imm_to_ALU_EXE <= imm_to_ALU;
            DMEM_output_WB <= DMEM_output;
            AddrD_EXE <= instruction_ID [11 : 7];
            AddrD_MEM <= AddrD_EXE;
            AddrD_WB <= AddrD_MEM;
            Mem_write_MEM <= Mem_write;
            Wbsel_MEM <= Wbsel;
            Wbsel_WB <= Wbsel_MEM;
            load_unsigned_MEM <= load_unsigned;
            size_MEM <= size;
            RegWrite_MEM <= RegWrite;
            RegWrite_WB <= RegWrite_MEM;
        end
    end


    //////////////////////////////////////////////////
    //fetch

    always_comb begin
        AddrA = instruction_ID [19 : 15];
        AddrB = instruction_ID [24 : 20];
        pc_to_imem = pc_to_counter;
        inst = instruction_EXE;
        pc_to_ALU = pc_to_counter;
        counter_to_WB = counter_to_mux;
        ALU_to_WB = ALU_to_DMEM;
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
        .Rd(AddrD_WB),
        .Ra(AddrA),
        .Rb(AddrB),
        .Rs1(RegisterFileA_to_cmp),
        .Rs2(RegisterFileB_to_cmp),
        .data(WriteBack),
        .clk(clk),
        .RegWrite(RegWrite_WB),
        .rst(rst)
    );


    gen imm_gen(
        .instruction(instruction_ID),
        .imm(imm_to_ALU)
    );

    ////////////////////////////////////////////////////////////
    //excute

    comparator comparator(
        .operandA(Rs1_EXE),
        .operandB(Rs2_EXE),
        .BrUn(BrUn),
        .equal(BrEq),
        .less(BrLT)
    );

    mux2_1 ALU_mux_A (
        .b(pc_to_ALU_EXE),
        .a(Rs1_EXE),
        .res(muxA_to_ALU),
        .select(Asel)
    );

    mux2_1 ALU_mux_B (
        .b(imm_to_ALU_EXE),
        .a(Rs2_EXE),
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
        .address(ALU_to_DMEM_MEM),
        .write_data(Rs2_MEM),
        .read_data(DMEM_output),
        .clk(clk),
        .write_enable(Mem_write_MEM),
        .size(size_MEM),
        .load_unsigned(load_unsigned_MEM)
    );





    //////////////////////////////////////////////
    //write back

    always_comb begin
        WriteBack = 0;
        case (Wbsel_WB)

        0: begin
            WriteBack = DMEM_output_WB;
        end

        1: begin
            WriteBack = ALU_to_WB_WB;
        end

        2: begin
            WriteBack = counter_to_WB_WB;
        end

        endcase

    end

endmodule