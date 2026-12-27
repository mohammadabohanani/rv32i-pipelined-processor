module mux3_1(
    input logic [31 : 0] a,
    input logic [31 : 0] b,
    input logic [31 : 0] c,
    input logic [1 : 0] sel,
    output logic [31 : 0] out
);

always_comb begin
    out = 0;
    case (sel)

    0: out = a;

    1: out = b;

    2: out = c;

    endcase
end


endmodule