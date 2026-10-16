module data_memory (
    input logic clk,
    input logic write_enable,
    input logic [1:0] size,
    input logic load_unsigned,
    input logic [31:0] address,
    input logic [31:0] write_data,
    output logic [31:0] read_data
);

    logic [31:0] memory [0:1023];
    logic [31:0] selected_word;
    logic [7:0] selected_byte;
    logic [15:0] selected_half;

    initial begin
        for (int i = 0; i < 1024; i++)
            memory[i] = 0;
    end

    always_comb begin
        selected_word = memory[address[11:2]];

        case (address[1:0])
            0: selected_byte = selected_word[7:0];
            1: selected_byte = selected_word[15:8];
            2: selected_byte = selected_word[23:16];
            3: selected_byte = selected_word[31:24];
        endcase

        if (address[1] == 0)
            selected_half = selected_word[15:0];
        else
            selected_half = selected_word[31:16];

        case (size)
            0: begin
                if (load_unsigned)
                    read_data = {24'b0, selected_byte};
                else
                    read_data = {{24{selected_byte[7]}}, selected_byte};
            end

            1: begin
                if (load_unsigned)
                    read_data = {16'b0, selected_half};
                else
                    read_data = {{16{selected_half[15]}}, selected_half};
            end

            2: read_data = selected_word;

            default: read_data = 0;
        endcase
    end

    always_ff @(posedge clk) begin
        if (write_enable) begin
            case (size)
                2'b00: begin
                    case (address[1:0])
                        2'b00: memory[address[11:2]][7:0]   <= write_data[7:0];
                        2'b01: memory[address[11:2]][15:8]  <= write_data[7:0];
                        2'b10: memory[address[11:2]][23:16] <= write_data[7:0];
                        2'b11: memory[address[11:2]][31:24] <= write_data[7:0];
                    endcase
                end

                2'b01: begin
                    if (address[1] == 1'b0)
                        memory[address[11:2]][15:0]  <= write_data[15:0];
                    else
                        memory[address[11:2]][31:16] <= write_data[15:0];
                end

                2'b10: memory[address[11:2]] <= write_data;

                default: ;
            endcase
        end
    end

endmodule