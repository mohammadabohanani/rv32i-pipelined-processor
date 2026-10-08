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

        #0;

        rst = 1;

        #100;

        $finish;
    end

endmodule