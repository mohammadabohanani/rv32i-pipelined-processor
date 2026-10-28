module forward(
    input  logic [4:0] Rs1,
    input  logic [4:0] Rs2,
    input  logic [4:0] Mem_reg,
    input  logic [4:0] wb_reg,
    input  logic WR1,
    input  logic WR2,
    output logic [1:0] forward_a,
    output logic [1:0] forward_b
);

always_comb begin
    forward_a = 0;
    forward_b = 0;

    if (WR1 && (Mem_reg != 0) && (Mem_reg == Rs1)) begin
        forward_a = 1;
    end

    else if (WR2 && (wb_reg != 0) && (wb_reg == Rs1)) begin
        forward_a = 2;
    end
    
    if (WR1 && (Mem_reg != 0) && (Mem_reg == Rs2)) begin
        forward_b = 1;
    end
    
    else if (WR2 && (wb_reg != 0) && (wb_reg == Rs2)) begin
        forward_b = 2;
    end
end

endmodule