module cnt_tb;
    logic clk;
    logic rst;
    logic [31 : 0] res;

    cnt dut(
        .clk(clk),
        .rst(rst),
        .count(res)
    );

    always #10 clk = ~ clk;

    initial begin
        $dumpfile("counter_tb.vcd");
        $dumpvars(0, cnt_tb);

        rst = 1;
        clk = 0;

        #5;

        rst = 0;

        #100;

        $finish;

    end


endmodule