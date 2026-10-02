module data_memory (
    input logic clk,
    input logic write_enable,
    input logic [31 : 0] address,
    input logic [31 : 0] write_data,
    output logic [31 : 0] read_data
);
    logic [31 : 0] memory [1023 : 0];

    assign read_data = memory [address[31 : 2]];

    always_ff @(posedge clk) begin
        if (write_enable) begin
            memory[address[31 : 2]] <= write_data;
        end
    end

endmodule