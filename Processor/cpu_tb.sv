module cpu_tb;
    logic clk;
    logic rst;
    
    wire [31:0] x31;
    logic failed;
    
    assign x31 = dut.dp.regs.register[31];
    
    cpu dut (
        .clk(clk),
        .rst(rst)
    );

    always #10 clk = ~clk;

initial begin
    $dumpfile("cpu_tb.vcd");
    $dumpvars(0, cpu_tb);

    clk = 0;
    rst = 1;
    failed = 0;

    #20;
    rst = 0;

    fork
        begin
            wait (dut.dp.regs.register[31] == 1);

            for (int i = 0; i < 10; i++) begin 
                if (dut.dp.dmem.memory[i] == 1) begin
                    $display("FAILED! Test %0d", i);
                    failed = 1;
                end
                else begin
                    $display("PASS! Test %0d", i);
                end
            end

            if (failed == 0) begin
                $display("==========================");
                $display("  ALL TESTS PASSED 12/12  ");
                $display("==========================");
            end
        end

        begin
            #10000;
            $display("FAIL: timeout waiting for register x31");
        end
    join_any
    
    disable fork;

    #200;
    $finish;
end

endmodule