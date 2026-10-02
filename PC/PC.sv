module PC (
    input logic clk,
    input logic rst,
    input logic [31 : 0] next_address,
    output logic [31 : 0] current_address
);
    always_ff @(posedge clk, posedge rst) begin
        if (rst) begin
            current_address <= 0; 
        end
        else begin
            current_address <= next_address;
        end
    end

endmodule