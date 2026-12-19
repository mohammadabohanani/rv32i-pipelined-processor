module gen(
    input logic [31 : 0] instruction,
    output logic [31 : 0] imm
);
    
always_comb begin
    imm = 0;
    case(instruction[6 : 0])
        7'b0010011: // I-type ALU

            imm = {{20{instruction[31]}}, instruction[31:20]};
        7'b0000011: // I-type

            imm = {{20{instruction[31]}}, instruction[31:20]};
        7'b1100111: // I-type JALR

            imm = {{20{instruction[31]}}, instruction[31:20]};
        7'b0100011: // S-type store
            imm = {{20{instruction[31]}},
                   instruction[31:25],
                   instruction[11:7]};

        7'b1100011: // B-type branch
            imm = {{19{instruction[31]}},
                   instruction[31],
                   instruction[7],
                   instruction[30:25],
                   instruction[11:8],
                   1'b0};

        7'b1101111: // J-type JAL
            imm = {{11{instruction[31]}},
                   instruction[31],
                   instruction[19:12],
                   instruction[20],
                   instruction[30:21],
                   1'b0};
            
    endcase

end

endmodule