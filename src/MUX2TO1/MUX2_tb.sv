module mux_tb;

    logic [31 : 0] a;
    logic [31 : 0] b;
    logic select;
    logic [31 : 0] out;

    mux2_1 dut(
        .a(a),
        .b(b),
        .select(select),
        .res(out)
    );

    task check;
        input [31 : 0]expected;

        begin
            #5;

            if (expected == out) begin
                $display("test passed");
            end
            else begin
                $display("failed!, expected: %d, got: %d", expected, out);
            end

        end

    endtask

    initial begin
        $dumpfile("MUX2_tb.vcd");
        $dumpvars(0, mux_tb);

        a = 3;
        b = 7;
        select = 1;
        check(7);

        #10;

        a = 10;
        b = 0;
        select = 0;
        check(10);

        #10;

        $finish;

    end

endmodule    