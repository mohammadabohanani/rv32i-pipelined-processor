module data_memory_tb;
    logic clk;
    logic [31 : 0] write_data;
    logic write_enable;
    logic [31 : 0] address;
    logic [31 : 0] read_data;

    data_memory dut(
        .clk(clk),
        .write_data(write_data),
        .write_enable(write_enable),
        .address(address),
        .read_data(read_data)
    );

    always #10 clk = ~clk;


    initial begin
        clk = 0;
        write_data = 0;
        write_enable = 0;
        address = 0;

        #20;
        write_enable = 1;
        write_data = 13;
        address = 4;

        #20;

        write_enable = 0;
        address = 4;

        #20;

        $display("read: %d ", read_data);

    end


endmodule