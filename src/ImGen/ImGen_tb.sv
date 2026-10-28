module gen_tb;
    logic [31 : 0] instruction;
    logic [31 : 0] imm;

    gen dut(
        .instruction(instruction),
        .imm(imm)
    );

    task check(
        input logic [31 : 0] expected
    );
        begin
            #5;
            if (imm == expected) begin
                $display("passed");
            end
            else begin
                $display("failed!, expected: %d got: %d", expected, imm);
            end

        end

    endtask


    initial begin
        $dumpfile("ImGen_tb.vcd");
        $dumpvars(0, gen_tb);
        

        // Test 1
        instruction = 32'h00A30293; // addi x5,x6,10
        check(10);
        #10;

        // Test 2
        instruction = 32'hFF630293; // addi x5,x6,-10
        check(-10);
        #10;


        $finish;
    end

endmodule