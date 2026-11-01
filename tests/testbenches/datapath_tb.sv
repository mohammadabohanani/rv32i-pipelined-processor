module datapath_tb();

    logic clk;
    logic rst;
    logic PCsel, RegWrite, BrUn, Asel, Bsel, Mem_write;
    logic [1:0] ALU0, Wbsel;
    logic [2:0] f3;
    logic f7;
    logic [31:0] inst;
    logic BrEq, BrLT;


    datapath dut (
        .clk(clk), .rst(rst),
        .PCsel(PCsel), .RegWrite(RegWrite), .BrUn(BrUn),
        .ALU0(ALU0), .f3(f3), .f7(f7),
        .Asel(Asel), .Bsel(Bsel), .Mem_write(Mem_write), .Wbsel(Wbsel),
        .inst(inst), .BrEq(BrEq), .BrLT(BrLT)
    );


    always #5 clk = ~clk;


    initial begin
        $dumpfile("datapath_tb.vcd");
        $dumpvars(0, datapath_tb);

        clk = 0;
        rst = 1;
        #5;
        #0;
        rst = 0;
        PCsel     = 0;
        RegWrite  = 1;
        BrUn      = 0;
        Asel      = 0;
        Bsel      = 1;
        Mem_write = 0;
        ALU0      = 2'b00;
        Wbsel     = 1;
        f3        = 3'b000;
        f7        = 7'b0000000;

        #10;

        PCsel     = 0;
        RegWrite  = 1;      // Enable writing to the Register File
        BrUn      = 0;
        Asel      = 0;      // Route rs1 (x7) into ALU input A
        Bsel      = 0;      // Route rs2 (x7) into ALU input B
        Mem_write = 0;
        ALU0      = 2'b00;  // Command the ALU to perform addition
        Wbsel     = 1;  // Route the ALU result to the Register File write data
        f3        = 3'b000;
        f7        = 7'b0000000;

        #20;
        
        $finish;
    end

endmodule