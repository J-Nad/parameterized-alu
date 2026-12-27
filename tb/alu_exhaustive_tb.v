`timescale 1ns/1ps

module alu_exhaustive_tb;


    localparam integer WIDTH = 4;
    integer errors = 0;

    reg [WIDTH-1:0] a, b;
    reg [3:0] op;
    wire [WIDTH-1:0] result;
    wire zero, negative, carry, overflow;

    alu #(
        .WIDTH(WIDTH)
    ) dut(
        .a(a),
        .b(b),
        .op(op),
        .result(result),
        .zero(zero),
        .negative(negative),
        .carry(carry),
        .overflow(overflow)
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


    integer i, j, k;
    integer tests;

    reg[WIDTH-1:0] expected_results;
    reg expected_zero;
    reg expected_negative;
    reg expected_carry;
    reg expected_overflow;

    integer unsigned_results;
    integer signed_results;

    task calculate_expected; 
        begin
            unsigned_results = 0;
            signed_results = 0;
            expected_carry = 0;
            expected_overflow = 0;
            case (op)
                ADD: begin
                    unsigned_results = a + b;
                    signed_results = $signed(a) + $signed(b);
                    expected_results = unsigned_results;
                    expected_carry = (unsigned_results > ((2**WIDTH)-1));
                    expected_overflow = (signed_results < -(2**WIDTH/2) || signed_results > (2**WIDTH/2) - 1);
                end
                SUB: begin
                    signed_results = $signed(a) - $signed(b);
                    expected_results = a - b;
                    expected_carry = (a >= b);
                    expected_overflow = (signed_results < -(2**WIDTH/2) || signed_results > (2**WIDTH/2) - 1);

                end
                AND: begin
                    expected_results = a & b;
                end
                OR: begin
                    expected_results = a | b;
                end
                XOR: begin
                    expected_results = a ^ b;
                end
                NOT: begin
                    expected_results = ~a;
                end
                SLL: begin
                    expected_results = (a << b);
                end
                SRL: begin
                    expected_results = (a >> b);
                end
                SRA: begin
                    expected_results = ($signed(a) >>> b);
                end
                SLT: begin
                    expected_results = ($signed(a) < $signed(b));
                end
                SLTU: begin
                    expected_results = a < b;
                end
                default: begin
                    expected_results = 0;
                    expected_carry = 0;
                    expected_overflow = 0;
                end
            endcase

            expected_zero = ~|expected_results;
            expected_negative = expected_results[WIDTH-1];
        end
    endtask

    initial begin
        $dumpfile("build/alu_exhaustive.vcd");
        $dumpvars(0, alu_exhaustive_tb);

        tests = 0;
        errors = 0;

        for (i = 0; i < (2**WIDTH); i = i + 1) begin
            for (j = 0; j < (2**WIDTH); j = j + 1) begin
                for (k = 0; k < 16; k = k + 1) begin

                    a = i;
                    b = j;
                    op = k;

                    calculate_expected;

                    #10;

                    tests = tests + 1;

                    if (result !== expected_results || zero !== expected_zero || negative !== expected_negative || carry !== expected_carry || overflow !== expected_overflow) begin
                        errors = errors + 1;
                        $display("FAIL: a=%b b=%b op=%b", a, b, op);

                        $display("Actual:   result=%b Z=%b N=%b C=%b V=%b",
                            result, zero, negative, carry, overflow);

                        $display("Expected: result=%b Z=%b N=%b C=%b V=%b",
                            expected_results, expected_zero, expected_negative,
                            expected_carry, expected_overflow);
                    end

                end
            end
        end

        $display("%0d tests completed, %0d errors detected", tests, errors);
        if (errors == 0) begin
            $finish_and_return(0);
        end
        else begin
            $finish_and_return(1);
        end
    end
endmodule
