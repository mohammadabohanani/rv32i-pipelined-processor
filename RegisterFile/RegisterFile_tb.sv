module registers_tb;
    logic [4 : 0] Ra;
    logic [4 : 0] Rb;
    logic [4 : 0] Rd;
    logic [31 : 0] data;
    logic RegWrite;
    logic clk;
    logic rst;
    logic [31 : 0] Rs1;
    logic [31 : 0] Rs2;

    registers dut(
        .Ra(Ra),
        .Rb(Rb),
        .Rd(Rd),
        .data(data),
        .RegWrite(RegWrite),
        .clk(clk),
        .rst(rst),
        .Rs1(Rs1),
        .Rs2(Rs2)
    );

    always #10 clk = ~clk;

    task check(
        logic [31 : 0] expected1,
        logic [31 : 0] expected2
    );

        begin
            #5;
            for (logic [5 : 0] i = 0; i < 10; i++) begin
                $display("-\n");
            end
            if (expected1 == Rs1 && expected2 == Rs2) begin
                $display("test passed");
            end
            else begin
                $display("test failed!");
            end

            for (logic [5 : 0] i = 0; i < 10; i++) begin
                $display("-\n");
            end
        end
    endtask

    initial begin

        $dumpfile("RegisterFile_tb.vcd");
        $dumpvars(0, registers_tb);

        Ra = 0;
Rb = 0;
Rd = 0;
data = 0;
RegWrite = 0;
rst = 1;
clk = 0;

        #5;

        rst = 0;
        RegWrite = 1;
        Rd = 16;
        data = 179;

        #20;
        Rd = 1;
        data = 13;

        #20;

        RegWrite = 0;
        Ra = 16;
        Rb = 1;
        check(179,23);

        #20;

        $finish;

    end

endmodule