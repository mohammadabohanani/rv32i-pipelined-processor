module cpu_tb;
    logic clk;
    logic rst;
    
    wire [31:0] x31;
    logic failed;
    int i; 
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
            wait (x31 == 1);

            i = 0;
while (i < 32 && dut.dp.dmem.memory[i] !== 2) begin
    if (dut.dp.dmem.memory[i] !== 0) begin
        $display("FAILED! Test %0d", i);
        failed = 1;
    end
    i++;
end
if (i == 32) begin
    $display("End marker not found");
    failed = 1;
end

            if (failed == 0) begin
                $display("==========================");
                $display("  ALL TESTS PASSED  ");
                $display("==========================");
            end
        end

begin
    #10000;
    $display("FAIL: timeout waiting for register x31");
    $display("%d ", x31);
end
    join_any
    
    disable fork;

    #200;
    if (failed || x31 !== 32'd1)
        $fatal(1, "cpu_tb: FAILED");
    $finish;
end

endmodule