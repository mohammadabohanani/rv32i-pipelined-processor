module cnt(
    input logic clk,
    input logic rst,
    output logic [31 : 0] count
);


    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin 
            count <= 0;
        end
        else begin
            count <= count + 4;
        end
    end

endmodule