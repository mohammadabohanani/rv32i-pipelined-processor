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
    logic [31 : 0] instruction_MEM;
    logic [31 : 0] instruction_WB;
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
    logic [31 : 0] Rs1_updated;
    logic [31 : 0] Rs2_updated;
    logic [1 : 0] forward_a;
    logic [1 : 0] forward_b;
    logic [31 : 0] fw_MEM;
    logic pc_write;
    logic stall;
    logic freeze_ID;
    logic [31:0] jump_target;


    //////////////////////////////////////////////////
    //pipelining

    always_ff @(posedge clk, posedge rst) begin

        if (rst) begin
            instruction_ID <= 0;
            instruction_EXE <= 0;
            instruction_MEM <= 0;
            instruction_WB <= 0;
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
            Rs2_MEM <= Rs2_updated;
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
            instruction_MEM <= instruction_EXE;
            instruction_WB <= instruction_MEM;

            if (freeze_ID) begin
                instruction_ID <= instruction_ID;
                pc_to_ALU_ID <= pc_to_ALU_ID;
                counter_to_WB_ID <= counter_to_WB_ID;
            end

            if (stall) begin
                instruction_EXE <= 0;
                imm_to_ALU_EXE <= 0;
                Rs1_EXE <= 0;
                Rs2_EXE <= 0;
                pc_to_ALU_EXE <= 0;
                counter_to_WB_EXE <= 0;
            end

            if (PCsel) begin
                instruction_EXE <= 0;
                instruction_ID <= 0;
                AddrD_EXE <= 0;
            end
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


        if (Wbsel_MEM == 2) begin
            fw_MEM = counter_to_WB_MEM;
        end
        else begin
            fw_MEM = ALU_to_DMEM_MEM;
        end
    end

    mux2_1 pc_mux (
        .res(mux_to_pc),
        .a(counter_to_mux),
        .b(jump_target),
        .select(PCsel)
    );

    always_comb begin
    if (instruction_EXE[6:0] == 7'b1100111)
        jump_target = ALU_to_DMEM & 32'hFFFFFFFE;
    else
        jump_target = ALU_to_DMEM;
    end

    PC program_counter (
        .next_address(mux_to_pc),
        .current_address(pc_to_counter),
        .clk(clk),
        .rst(rst),
        .pc_write(pc_write)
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

    hazard_detection hd(
        .opcode_ID(instruction_ID[6 : 0]),
        .opcode(instruction_EXE[6 : 0]),
        .Rs1(AddrA),
        .Rs2(AddrB),
        .Rd(instruction_EXE[11 : 7]),
        .pc_write(pc_write),
        .stall(stall),
        .freeze_ID(freeze_ID)
    );

    forward fw(
        .Rs1(instruction_EXE[19:15]),
        .Rs2(instruction_EXE[24:20]),
        .Mem_reg(instruction_MEM[11 : 7]),
        .wb_reg(instruction_WB[11 : 7]),
        .WR1(RegWrite_MEM),
        .WR2(RegWrite_WB),
        .forward_a(forward_a),
        .forward_b(forward_b)
    );

    mux3_1 exe_mux_A(
        .a(Rs1_EXE),
        .b(fw_MEM),
        .c(WriteBack),
        .sel(forward_a),
        .out(Rs1_updated)
    );

    mux3_1 exe_mux_B(
        .a(Rs2_EXE),
        .b(fw_MEM),
        .c(WriteBack),
        .sel(forward_b),
        .out(Rs2_updated)
    );

    comparator comparator(
        .operandA(Rs1_updated),
        .operandB(Rs2_updated),
        .BrUn(BrUn),
        .equal(BrEq),
        .less(BrLT)
    );

    mux2_1 ALU_mux_A (
        .b(pc_to_ALU_EXE),
        .a(Rs1_updated),
        .res(muxA_to_ALU),
        .select(Asel)
    );

    mux2_1 ALU_mux_B (
        .b(imm_to_ALU_EXE),
        .a(Rs2_updated),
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