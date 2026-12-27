`timescale 1ns/1ps

module alu #(
    parameter integer WIDTH = 32
)(
    input wire [WIDTH-1:0] a, b,
    input wire [3:0] op,
    output reg [WIDTH-1:0] result,
    output wire zero, negative,
    output reg carry, overflow
);

    localparam [3:0] ADD = 4'b0, //addition
                     SUB = 4'b0001, //subtraction
                     AND = 4'b0010, //bitwise AND
                     OR = 4'b0011, //bitwise OR
                     XOR = 4'b0100, //bitwise XOR
                     NOT = 4'b0101, //bitwise NOT on signal A
                     SLL = 4'b0110, //logical left shift, b times
                     SRL = 4'b0111, //logical right shift, b times
                     SRA = 4'b1000, //arthimetic right shift, b times
                     SLT = 4'b1001, //signed less than 
                     SLTU = 4'b1010; // unsigned less than

    assign zero = ~|result;
    assign negative = result[WIDTH - 1];

    wire [WIDTH-1:0] which_b;
    wire carry_in;

    assign carry_in = (op == SUB);
    assign which_b = carry_in ? ~b : b;

    always @(*) begin

        carry = 0;
        overflow = 0;
    
        case (op)
            ADD, SUB: begin
                {carry, result} = {1'b0,a} + {1'b0, which_b} + carry_in;
                if (op == SUB) begin
                    if (a[WIDTH-1] != b[WIDTH-1] && result[WIDTH-1] != a[WIDTH-1] ) begin
                        overflow = 1;
                    end
                end
                else begin
                    if (a[WIDTH-1] == b[WIDTH-1] && result[WIDTH-1] != a[WIDTH-1] ) begin
                        overflow = 1;
                    end
                end
            end
            AND: begin
                result = a & b;
            end
            OR: begin
                result = a | b;
            end
            XOR: begin
                result = a ^ b;
            end
            NOT: begin
                result = ~a;
            end
            SLL: begin
                result = (a << b);
            end
            SRL: begin
                result = (a >> b);
            end
            SRA: begin
                result = ($signed(a) >>> b);
            end
            SLT: begin
                result = ($signed(a) < $signed(b));
            end
            SLTU: begin
                result = a < b;
            end
            default: begin
                result = 0;
                carry = 0;
                overflow = 0;
            end
        endcase
    end
endmodule

                     