module control_unit(
    input  logic [6:0] opcode,
    input  logic [2:0] funct3,
    input  logic funct7,
    input logic BrEq,
    input logic BrLT,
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

        PCsel     = 0;
        RegWrite  = 0;
        BrUn      = 0;
        Asel      = 0;
        Bsel      = 0;
        Mem_write = 0;
        ALU0      = 0;
        Wbsel     = 0;


        unique case (opcode)
            
            // R-type instructions
            7'b0110011: begin

                RegWrite = 1;
                Asel     = 0;
                Bsel     = 0;
                Wbsel    = 1;
                ALU0     = 2;

            end

            // I-type instructions 
            7'b0010011: begin
                RegWrite = 1;
                Asel     = 0;
                Bsel     = 1;
                Wbsel    = 1;
                ALU0     = 3;
            end

            // Load instructions
            7'b0000011: begin
                RegWrite = 1;
                Asel     = 0;
                Bsel     = 1;
                Wbsel    = 0;
                ALU0     = 0;
            end

            // Store 
            7'b0100011: begin
                RegWrite = 0;
                Asel     = 0;
                Bsel     = 1;
                Mem_write = 1;
                ALU0      = 0;
            end

            // Branch


            7'b1100011: begin 
            RegWrite  = 0;
            Mem_write = 0;
            Asel      = 1;
            Bsel      = 1;
            Wbsel     = 0;
            

            if (funct3 == 6 || funct3 == 7) begin
                BrUn = 1;
            end

            else begin
                BrUn = 0;
            end


            
            PCsel = 0;
            
            case (funct3)
                3'b000: if (BrEq)  PCsel = 1; // beq: Branch if Equal
                3'b001: if (!BrEq) PCsel = 1; // bne: Branch if Not Equal
                3'b100: if (BrLT)  PCsel = 1; // blt: Branch if Less Than
                3'b101: if (!BrLT) PCsel = 1; // bge: Branch if Greater or Equal
                3'b110: if (BrLT)  PCsel = 1; // bltu: Branch if Less Than Unsigned
                3'b111: if (!BrLT) PCsel = 1; // bgeu: Branch if Greater/Eq Unsigned
            endcase
        end

            // Jump
            7'b1101111: begin
                RegWrite = 1;
                PCsel    = 1;
                Asel = 1;
                Bsel = 1;
                Wbsel    = 2;
                ALU0      = 0;
            end

            //jalr

            7'b1100111: begin;
            RegWrite = 1;
            PCsel    = 1;
            Asel     = 0;
            Bsel     = 1;
            Wbsel    = 2;
            ALU0     = 0;

            end


            
        endcase
    end

endmodule