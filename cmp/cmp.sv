module comparator(
    input logic [31 : 0] operandA,
    input logic [31 : 0] operandB,
    input logic BrUn,
    output logic equal,
    output logic less
);


    always_comb begin

        //less = 0;

        equal = (operandA == operandB);


        if (BrUn == 1) begin
            less = ($unsigned(operandA) < $unsigned(operandB));
        end

        else begin
            less = ($signed(operandA) < $signed(operandB));
        end
        
    end

    


endmodule