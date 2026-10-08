module cpu_tb;
    logic clk;
    logic rst;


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

        repeat(2) @(posedge clk);
        
        @(negedge clk);
        rst = 0;
        
        #200;

        $finish;
    end

endmodule