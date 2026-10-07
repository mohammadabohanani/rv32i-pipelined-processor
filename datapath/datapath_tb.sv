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
        $dumpfile("datapath_tb");
        $dumpvars(0, datapath_tb);

        clk = 0;
        rst = 1;
        

        PCsel = 0;
        RegWrite = 0; 
        BrUn = 0; 
        Asel = 0; 
        Bsel = 0; 
        Mem_write = 0; 
        ALU0 = 2'b00; 
        Wbsel = 2'b00; 
        f3 = 3'b000; 
        f7 = 0;
        
        #10; 
        rst = 0;

        #10;
        PCsel     = 0;
        Asel      = 1;
        Bsel      = 1;
        ALU0      = 2'b10;
        f3        = 3'b000;
        f7        = 0;
        Mem_write = 0;
        Wbsel     = 2'b01;
        RegWrite  = 1;
        
        #10;

        PCsel     = 0;
        RegWrite  = 1;
        BrUn      = 0;
        Asel      = 0;  // Selects rs1 (register x1)
        Bsel      = 0;  // Selects rs2 (register x2)
        Mem_write = 0;
        ALU0      = 2'b00; // Selects standard ALU addition operation
        Wbsel     = 2'b00; // Selects ALU output for register writeback
        f3        = 3'b000;
        f7        = 7'b0000000; // Standard add (not subtract)
        
        $finish;
    end

endmodule