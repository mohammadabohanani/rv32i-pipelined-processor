module comparator_tb;
    logic [31 : 0] operandA;
    logic [31 : 0] operandB;
    logic BrUn;
    logic equal;
    logic less;


    comparator dut(
        .operandA(operandA),
        .operandB(operandB),
        .equal(equal),
        .less(less),
        .BrUn(BrUn)
    );


    task check (input logic expected1, expected2);

        #1;
        if (equal == expected1 && less == expected2) begin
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
        BrUn = 0;
        check(1,0);

        #10;

        operandA = 3;
        operandB = 8;
        BrUn = 1;
        check(0,1);

        #10;

        operandA = -5;
        operandB = 5;
        BrUn = 0;
        check(0, 1);
        #10;

        $finish;


    end

    

endmodule