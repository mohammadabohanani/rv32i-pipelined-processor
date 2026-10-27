module registers(
    input logic [4 : 0] Ra,
    input logic [4 : 0] Rb,
    input logic [4 : 0] Rd,
    input logic [31 : 0] data,
    input logic RegWrite,
    input logic clk,
    input logic rst,
    output logic [31 : 0] Rs1,
    output logic [31 : 0] Rs2
);

    logic [31 : 0] register [31 : 0];

    always_ff @(posedge clk, posedge rst) begin

        if (rst) begin
            for (logic [31 : 0] i = 0; i < 32; i++) begin
                register[i] <= 0;
            end
        end

        else begin
            if (RegWrite && Rd != 0) begin
                register[Rd] <= data;
            end
        end

    end


    always_comb begin

        if (RegWrite && (Rd != 5'b0) && (Rd == Ra)) begin
            Rs1 = data;
        end 
        
        else begin
            Rs1 = register[Ra];
        end

        if (RegWrite && (Rd != 5'b0) && (Rd == Rb)) begin
            Rs2 = data;
        end 
        
        else begin
            Rs2 = register[Rb];
        end
    end

endmodule