module alu(
    input logic [31 : 0] operand_a,
    input logic [31 : 0] operand_b,
    input logic [3 : 0] operation,
    output logic [31 : 0] alu_result,
    output logic is_zero
);

always_comb begin
    alu_result = 0;
    case(operation)
        0: alu_result = operand_a & operand_b;
        1: alu_result = operand_a | operand_b;
        2: alu_result = operand_a + operand_b;
        3: alu_result = operand_a - operand_b;
        4: alu_result = operand_a ^ operand_b;
        5: alu_result = operand_a << operand_b[4:0];
        6: alu_result = operand_a >> operand_b[4:0];
        7: alu_result = $signed(operand_a) >>> operand_b[4:0];
        8: begin
            if ($signed(operand_a) < $signed(operand_b)) begin
                alu_result = 1;
            end
            else begin
                alu_result = 0;
            end
        end
        9: begin
            if ((operand_a) < (operand_b)) begin
                alu_result = 1;
            end
            else begin
                alu_result = 0;
            end
        end
    endcase
end
endmodule