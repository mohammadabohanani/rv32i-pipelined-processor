module con(
    input logic [1 : 0] ALUO,
    input logic [2 : 0] func3,
    input logic func7,
    output logic [3 : 0] res
);

always_comb begin
    case (ALUO)

        2'b00: begin
            res = 2;
        end

        2'b01: begin
            // Forced SUB
            res = 4'd3;
        end

        2'b10: begin
            case (func3)

                3'b000: begin
                    if (func7)
                        res = 4'd3;   // SUB
                    else
                        res = 4'd2;   // ADD
                end

                3'b001:
                    res = 4'd5;       // SLL

                3'b010:
                    res = 4'd8;       // SLT

                3'b011:
                    res = 4'd9;       // SLTU

                3'b100:
                    res = 4'd4;       // XOR

                3'b101: begin
                    if (func7)
                        res = 4'd7;   // SRA
                    else
                        res = 4'd6;   // SRL
                end

                3'b110:
                    res = 4'd1;       // OR

                3'b111:
                    res = 4'd0;       // AND

            endcase
        end
            

            2'b11: begin
                case (func3)

        3'b000: res = 4'd2;  // ADDI

        3'b001: res = 4'd5;  // SLLI

        3'b010: res = 4'd8;  // SLTI

        3'b011: res = 4'd9;  // SLTIU

        3'b100: res = 4'd4;  // XORI

        3'b101: begin
            if (func7 == 1)
                res = 4'd7;  // SRAI
            else
                res = 4'd6;  // SRLI
        end

        3'b110: res = 4'd1;  // ORI

        3'b111: res = 4'd0;  // ANDI

    endcase
end

endcase

end


endmodule