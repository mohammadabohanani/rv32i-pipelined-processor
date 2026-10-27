module hazard_detection (

    input logic [6 : 0] opcode,
    input logic [6 : 0] opcode_ID,
    input logic [4 : 0] Rd,
    input logic [4 : 0] Rs1,
    input logic [4 : 0] Rs2,
    output logic pc_write,
    output logic freeze_ID,
    output logic stall

);

logic Rs1_use;
logic Rs2_use;

always_comb begin
    pc_write = 1;
    freeze_ID = 0;
    stall = 0;
    Rs1_use = 0;
    Rs2_use = 0;

    if (opcode_ID == 7'b0110011 || opcode_ID == 7'b0100011 || opcode_ID == 7'b1100011) begin
        Rs1_use = 1;
        Rs2_use = 1;
    end

    else if (opcode_ID == 7'b0010011 || opcode_ID == 7'b0000011 || opcode_ID == 7'b1100111) begin
        Rs1_use = 1;
        Rs2_use = 0;
    end


    if ((opcode == 7'b0000011) && (Rd != 0)) begin
        if (Rs1_use) begin
            if (Rd == Rs1) begin
                pc_write = 0;
                freeze_ID = 1;
                stall = 1;
            end
        end

        if (Rs2_use) begin
            if (Rd == Rs2) begin
                pc_write = 0;
                freeze_ID = 1;
                stall = 1;
            end
        end
    end
end

endmodule