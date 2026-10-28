module ALU_tb;

    
    logic [31:0] a;
    logic [31:0] b;
    logic [3:0]  op;
    logic [31:0] res;
    logic        zero;

    
    alu dut (
        .operand_a(a),
        .operand_b(b),
        .operation(op),
        .alu_result(res),
        .is_zero(zero)
    );

    
    task check_result;
        input [31:0] expected;

        begin
            #1;

            if (res !== expected)
                $display("FAIL: expected %d, got %d", expected, res);
            else
                $display("PASS: result = %d", res);
        end
    endtask

    
    initial begin
        $dumpfile("ALU_tb.vcd");
        $dumpvars(0, ALU_tb);

        a = -32;
        b = 1027;
        op = 7;
        check_result(-4);

        $finish;
    end

endmodule