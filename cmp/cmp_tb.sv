module comparator_tb;
    logic [31 : 0] operandA;
    logic [31 : 0] operandB;
    logic equal;
    logic less;
    logic less_unsigned;


    comparator dut(
        .operandA(operandA),
        .operandB(operandB),
        .equal(equal),
        .less(less),
        .less_unsigned(less_unsigned)
    );


    task check (input logic expected1, expected2, expected3);

        #1;
        if (equal == expected1 && less == expected2 && less_unsigned == expected3) begin
            $display("passed!");
        end
        else begin
            $display("failed!");
        end
        
    endtask

    initial begin

        $dumpfile("cmp_tb.vcd");
        $dumpvars(0, comparator_tb);

        operandA = 5;
        operandB = 5;
        check(1,0,0);

        #10;

        operandA = 3;
        operandB = 8;
        check(0,1,1);

        #10;

        operandA = -5;
        operandB = 5;
        check(0, 1, 0);
        #10;

        $finish;


    end

    

endmodule