module comparator(
    input logic [31 : 0] operandA,
    input logic [31 : 0] operandB,
    output logic equal,
    output logic less,
    output logic less_unsigned
);
     
    always_comb begin

        equal = 0;
        less = 0;
        less_unsigned = 0;

        if (operandA == operandB) begin
            equal = 1;
        end

        if (operandA < operandB) begin
            less_unsigned = 1;
        end

        if ($signed(operandA) < $signed(operandB)) begin
            less = 1;
        end
        
    end


endmodule