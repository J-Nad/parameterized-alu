`timescale 1ns/1ps

module alu_tb;

    localparam integer WIDTH = 4;
    integer errors;


    reg [WIDTH-1:0] a, b;
    reg [3:0] op;
    wire [WIDTH-1:0] result;
    wire zero, negative, carry, overflow;

    alu #(
        .WIDTH(WIDTH)
    )dut(
        .a(a),
        .b(b),
        .op(op),
        .result(result),
        .zero(zero),
        .negative(negative),
        .carry(carry),
        .overflow(overflow)
    );

    task check_case;
        input [WIDTH-1:0] test_a;
        input [WIDTH-1:0] test_b;
        input [3:0] test_op;
        input [WIDTH-1:0] test_result;
        input test_zero, test_negative, test_carry, test_overflow;

        begin
            a = test_a;
            b = test_b;
            op = test_op;

            #10;

            if (result !== test_result || zero !== test_zero || negative !== test_negative || carry !== test_carry || overflow !== test_overflow) begin
                errors = errors + 1;
                $display("FAIL: a=%b b=%b op=%b", a, b, op);

                $display("Actual: result=%b Z=%b N=%b C=%b V=%b",
                    result, zero, negative, carry, overflow);

                $display("Expected: result=%b Z=%b N=%b C=%b V=%b",
                    test_result, test_zero, test_negative,
                    test_carry, test_overflow);
            end
        end
    endtask

    initial begin
        $dumpfile("build/alu.vcd");
        $dumpvars(0, alu_tb);

        errors = 0;

        check_case(
            4'b0010, 4'b0011, 4'b0000,
            4'b0101, 1'b0, 1'b0, 1'b0, 1'b0
        );

        //------ADD
        check_case(
            4'b0111, 4'b0001, 4'b0000,
            4'b1000, 1'b0, 1'b1, 1'b0, 1'b1
        );

        //-----ADD
        check_case(
            4'b1111, 4'b0001, 4'b0000,
            4'b0000, 1'b1, 1'b0, 1'b1, 1'b0
        );

        //-----ADD
        check_case(
            4'b1000, 4'b1000, 4'b0000,
            4'b0000, 1'b1, 1'b0, 1'b1, 1'b1
        );

        //-----SUB
        check_case(
            4'b0101, 4'b0011, 4'b0001,
            4'b0010, 1'b0, 1'b0, 1'b1, 1'b0
        );

        //-----SUB
        check_case(
            4'b0011, 4'b0101, 4'b0001,
            4'b1110, 1'b0, 1'b1, 1'b0, 1'b0
        );

        //-----SUB
        check_case(
            4'b1000, 4'b0001, 4'b0001,
            4'b0111, 1'b0, 1'b0, 1'b1, 1'b1
        );

        //-----SUB
        check_case(
            4'b0101, 4'b0101, 4'b0001,
            4'b0000, 1'b1, 1'b0, 1'b1, 1'b0
        );

        //-----AND
        check_case(
            4'b1010, 4'b0101, 4'b0010,
            4'b0000, 1'b1, 1'b0, 1'b0, 1'b0
        );

        //-----OR
        check_case(
            4'b1010, 4'b0101, 4'b0011,
            4'b1111, 1'b0, 1'b1, 1'b0, 1'b0
        );

        //-----XOR
        check_case(
            4'b1100, 4'b1010, 4'b0100,
            4'b0110, 1'b0, 1'b0, 1'b0, 1'b0
        );

        //-----NOT
        check_case(
            4'b1100, 4'b0000, 4'b0101,
            4'b0011, 1'b0, 1'b0, 1'b0, 1'b0
        );

        //-----SLL
        check_case(
            4'b1001, 4'b0001, 4'b0110,
            4'b0010, 1'b0, 1'b0, 1'b0, 1'b0
        );

        //-----SRL
        check_case(
            4'b1001, 4'b0001, 4'b0111,
            4'b0100, 1'b0, 1'b0, 1'b0, 1'b0
        );

        //-----SRA
        check_case(
            4'b1001, 4'b0001, 4'b1000,
            4'b1100, 1'b0, 1'b1, 1'b0, 1'b0
        );

        //-----SLL
        check_case(
            4'b1001, 4'b0100, 4'b0110,
            4'b0000, 1'b1, 1'b0, 1'b0, 1'b0
        );

        //-----SRL
        check_case(
            4'b1001, 4'b0100, 4'b0111,
            4'b0000, 1'b1, 1'b0, 1'b0, 1'b0
        );

        //-----SRA
        check_case(
            4'b1001, 4'b0100, 4'b1000,
            4'b1111, 1'b0, 1'b1, 1'b0, 1'b0
        );

        //-----SLT
        check_case(
            4'b1111, 4'b0001, 4'b1001,
            4'b0001, 1'b0, 1'b0, 1'b0, 1'b0
        );

        //-----SLTU
        check_case(
            4'b1111, 4'b0001, 4'b1010,
            4'b0000, 1'b1, 1'b0, 1'b0, 1'b0
        );

        //-----RESERVED
        check_case(
            4'b1111, 4'b1111, 4'b1011,
            4'b0000, 1'b1, 1'b0, 1'b0, 1'b0
        );

        
        $display("%0d errors detected", errors);

        if (errors == 0) begin
            $finish_and_return(0);
        end
        else begin
            $finish_and_return(1);
        end
    end
endmodule