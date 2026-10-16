module tb;
    logic clk = 0;
    logic we, load_unsigned;
    logic [1:0] size;
    logic [31:0] address, write_data, read_data;

    data_memory dut (
    .clk(clk),
    .write_enable(we),          // use your tb signal names here
    .size(size),
    .load_unsigned(load_unsigned),
    .address(address),
    .write_data(write_data),
    .read_data(read_data)
);
    always #5 clk = ~clk;

    initial begin
        we = 1; size = 2; load_unsigned = 0;
        address = 32'h64; write_data = 32'hDEADBEEF;
        @(posedge clk); #1;
        we = 0;
        $display("read_data = %h (expect deadbeef)", read_data);
        $finish;
    end
endmodule