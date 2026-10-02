module InstructionMemory_tb;
    logic [31 : 0] PC;
    logic [31 : 0] instruction;

    InstructionMemory dut (
        .PC(PC),
        .instruction(instruction)
    );

    task check (input logic [31 : 0] expected);
        #1;
        if (expected == instruction) begin
            $display("passed");
        end

        else begin
            $display("failed!");
        end


    endtask



initial begin

    dut.memory[0] = 32'h00A00093; // ADDI x1, x0, 10
    dut.memory[1] = 32'h01400113; // ADDI x2, x0, 20
    dut.memory[2] = 32'h002081B3; // ADD  x3, x1, x2
    dut.memory[3] = 32'h40110233; // SUB  x4, x2, x1
    dut.memory[4] = 32'h0020F2B3; // AND  x5, x1, x2
    dut.memory[5] = 32'h0020E333; // OR   x6, x1, x2
    dut.memory[6] = 32'h0000A383; // LW   x7, 0(x1)
    dut.memory[7] = 32'h0070A223; // SW   x7, 4(x1)
    dut.memory[8] = 32'h00208463; // BEQ  x1, x2, +8
    dut.memory[9] = 32'h00100413; // ADDI x8, x0, 1

    PC = 0;
    check(32'h00A00093);

    #10;

    PC = 24;
    check(32'h0000A383);

    #10;

    PC = 12;
    check(32'h40110233);

    #10;

end



endmodule