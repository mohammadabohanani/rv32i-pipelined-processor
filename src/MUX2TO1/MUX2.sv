module mux2_1 (
    input logic select,
    input logic [31 : 0] a,
    input logic [31 : 0] b,
    output logic [31 : 0] res
);

    always_comb begin
        if (select == 1) begin
            res = b;
        end
        else begin
            res = a;
        end
    end

endmodule