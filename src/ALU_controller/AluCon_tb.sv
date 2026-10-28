module con_tb;

     logic [1 : 0] A;
     logic [2 : 0] f3;
     logic f7;
     logic [3 : 0] res;

     con dut(
        .ALUO(A),
        .func3(f3),
        .func7(f7),
        .res(res)
     );

    task check(
        input logic [3 : 0] expected
     );

     begin

        #0;
        if (res == expected) begin
            $display("pass!");
        end
        else begin
            $display("fail!, expected: %d, got: %d", expected, res);
        end

     end

    endtask


     initial begin
        $dumpfile("AluCon_tb");
        $dumpvars(0, con_tb);

        A = 0;
        
        #10;
        check(2);

        A = 1;
        check(3);

        #10;

        A = 2;
        f3 = 0;
        f7 = 0;
        check(2);

        #10;

        A = 2;
        f3 = 1;
        f7 = 0;
        check(5);

        #10;

        $finish;

     end


endmodule