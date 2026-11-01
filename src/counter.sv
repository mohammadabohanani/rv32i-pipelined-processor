module cnt (
    
    input logic [31 : 0] a,
    output logic [31 : 0] b 
);

    always_comb begin
        b = a + 4;
    end

endmodule