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

        a = 17;
        b = 13;
        op = 3;
        check_result(4);

        a = 5;
        b = 8;
        op = 6;
        check_result(0);

        $finish;
    end

endmodule