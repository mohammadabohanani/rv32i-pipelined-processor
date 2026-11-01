module control_unit(
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic funct7,
    input  logic BrEq,
    input  logic BrLT,
    output logic load_unsigned,
    output logic [1:0] size,
    output logic PCsel,
    output logic RegWrite,
    output logic BrUn,
    output logic Asel,
    output logic Bsel,
    output logic Mem_write,
    output logic [1:0] ALU0,
    output logic [1:0] Wbsel
);

    always_comb begin
        // Default assignments to prevent latches
        PCsel         = 1'b0;
        RegWrite      = 1'b0;
        BrUn          = 1'b0;
        Asel          = 1'b0;
        Bsel          = 1'b0;
        Mem_write     = 1'b0;
        ALU0          = 2'b00;
        Wbsel         = 2'b00;
        size          = 2'b00;
        load_unsigned = 1'b0;

        unique case (opcode)
            
            // R-type instructions
            7'b0110011: begin
                RegWrite = 1'b1;
                Asel     = 1'b0;
                Bsel     = 1'b0;
                Wbsel    = 2'b01;
                ALU0     = 2'b10;
            end

            // I-type instructions 
            7'b0010011: begin
                RegWrite = 1'b1;
                Asel     = 1'b0;
                Bsel     = 1'b1;
                Wbsel    = 2'b01;
                ALU0     = 2'b11;
            end

            // Load instructions
            7'b0000011: begin
                RegWrite = 1'b1;
                Asel     = 1'b0;
                Bsel     = 1'b1;
                Wbsel    = 2'b00;
                ALU0     = 2'b00;

                case (funct3)
                    3'b000: begin size = 2'b00; load_unsigned = 1'b0; end // lb
                    3'b001: begin size = 2'b01; load_unsigned = 1'b0; end // lh
                    3'b010: begin size = 2'b10; load_unsigned = 1'b0; end // lw
                    3'b100: begin size = 2'b00; load_unsigned = 1'b1; end // lbu
                    3'b101: begin size = 2'b01; load_unsigned = 1'b1; end // lhu
                    default: ;
                endcase
            end

            // Store instructions
            7'b0100011: begin
                RegWrite  = 1'b0;
                Asel      = 1'b0;
                Bsel      = 1'b1;
                Mem_write = 1'b1;
                ALU0      = 2'b00;

                case (funct3)
                    3'b000: size = 2'b00; // sb
                    3'b001: size = 2'b01; // sh
                    3'b010: size = 2'b10; // sw
                    default: size = 2'b10;
                endcase
            end

            // Branch
            7'b1100011: begin 
                RegWrite  = 1'b0;
                Mem_write = 1'b0;
                Asel      = 1'b1;
                Bsel      = 1'b1;
                Wbsel     = 2'b00;
                
                if (funct3 == 3'b110 || funct3 == 3'b111) begin
                    BrUn = 1'b1;
                end else begin
                    BrUn = 1'b0;
                end

                case (funct3)
                    3'b000: if (BrEq)  PCsel = 1'b1; // beq
                    3'b001: if (!BrEq) PCsel = 1'b1; // bne
                    3'b100: if (BrLT)  PCsel = 1'b1; // blt
                    3'b101: if (!BrLT) PCsel = 1'b1; // bge
                    3'b110: if (BrLT)  PCsel = 1'b1; // bltu
                    3'b111: if (!BrLT) PCsel = 1'b1; // bgeu
                    default: ;
                endcase
            end

            // JAL
            7'b1101111: begin
                RegWrite = 1'b1;
                PCsel    = 1'b1;
                Asel     = 1'b1;
                Bsel     = 1'b1;
                Wbsel    = 2'b10;
                ALU0     = 2'b00;
            end

            // JALR
            7'b1100111: begin
                RegWrite = 1'b1;
                PCsel    = 1'b1;
                Asel     = 1'b0;
                Bsel     = 1'b1;
                Wbsel    = 2'b10;
                ALU0     = 2'b00;
            end

            default: ;
            
        endcase
    end

endmodule