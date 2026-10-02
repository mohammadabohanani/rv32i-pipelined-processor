module comparator(
    input logic [31 : 0] operandA,
    input logic [31 : 0] operandB,
    input logic BrUn,
    output logic equal,
    output logic less
);
     
    always_comb begin

        equal = 0;
        less = 0;

        if (operandA == operandB) begin
            equal = 1;
        end

        if (operandA < operandB && BrUn == 1) begin
            less = 1;
        end

        if ($signed(operandA) < $signed(operandB) && BrUn == 0) begin
            less = 1;
        end
        
    end


endmodule