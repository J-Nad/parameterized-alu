`timescale 1ns/1ps

module alu_random_tb #(
    parameter integer WIDTH = 32
);

    localparam[63:0] UNSIGNED_MAX = (64'd1 << WIDTH) - 1;
    localparam signed [63:0] SIGNED_MIN = -(64'sd1 << (WIDTH-1));
    localparam signed [63:0] SIGNED_MAX = (64'sd1 << (WIDTH-1)) - 1;
    localparam integer INITIAL_SEED = 10;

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


    reg[WIDTH-1:0] expected_results;
    reg expected_zero;
    reg expected_negative;
    reg expected_carry;
    reg expected_overflow;

    reg [63:0] unsigned_results;
    reg signed [63:0] signed_results;

    integer k, errors, tests, seed;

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
                    expected_carry = (unsigned_results > UNSIGNED_MAX);
                    expected_overflow = (signed_results < SIGNED_MIN || signed_results > SIGNED_MAX);
                end
                SUB: begin
                    signed_results = $signed(a) - $signed(b);
                    expected_results = a - b;
                    expected_carry = (a >= b);
                    expected_overflow = (signed_results < SIGNED_MIN || signed_results > SIGNED_MAX);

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



    task check_current_case;
        input is_random;
        begin
            calculate_expected;
 
            #10;

            tests = tests + 1;

            if (result !== expected_results || zero !== expected_zero || negative !== expected_negative || carry !== expected_carry || overflow !== expected_overflow) begin
                errors = errors + 1;
                if (is_random) begin
                    $display("RANDOM TEST #%0d FAIL [SEED = %0d]: a=%b b=%b op=%b", tests, INITIAL_SEED, a, b, op);

                    $display("Actual: result=%b Z=%b N=%b C=%b V=%b",
                        result, zero, negative, carry, overflow);

                    $display("Expected: result=%b Z=%b N=%b C=%b V=%b",
                        expected_results, expected_zero, expected_negative,
                        expected_carry, expected_overflow);
                end
                else begin
                    $display("BOUNDARY TEST #%0d FAIL: a=%b b=%b op=%b", tests, a, b, op);

                    $display("Actual: result=%b Z=%b N=%b C=%b V=%b",
                        result, zero, negative, carry, overflow);

                    $display("Expected: result=%b Z=%b N=%b C=%b V=%b",
                        expected_results, expected_zero, expected_negative,
                        expected_carry, expected_overflow);
                end
            end
        end
    endtask 

    task check_shift_boundaries;
        input [WIDTH-1:0] test_a;
        input [3:0] test_op;

        begin
            a = test_a;
            op = test_op;

            b = 0;
            check_current_case(1'b0);

            b = 1;
            check_current_case(1'b0);

            b = WIDTH-1;
            check_current_case(1'b0);

            b = WIDTH;
            check_current_case(1'b0);

            b = WIDTH+1;
            check_current_case(1'b0);

            b = UNSIGNED_MAX;
            check_current_case(1'b0);
        end
    endtask

    initial begin

        seed = INITIAL_SEED;
        errors = 0;
        tests = 0;

        $display("WIDTH: %0d\nSeed: %0d\n", WIDTH, seed);

        for (k = 0; k < 16; k = k + 1) begin
            op = k;

            repeat (1000) begin

                a = $random(seed);

                if (op == SLL || op == SRL || op == SRA) begin
                    b = $unsigned($random(seed)) % (WIDTH + 2);
                end
                else begin
                    b = $random(seed);
                end

                check_current_case(1'b1);

            end
        end


        //arthimetic boundary cases
        a = UNSIGNED_MAX;
        b = 1'b1;
        op = ADD;

        check_current_case(1'b0);

        a = SIGNED_MAX;
        b = 1'b1;
        op = ADD;

        check_current_case(1'b0);

        a = SIGNED_MIN;
        b = SIGNED_MIN;
        op = ADD;

        check_current_case(1'b0);

        a = 1'b0;
        b = 1'b0;
        op = ADD;

        check_current_case(1'b0);

        a = 1'b0;
        b = 1'b1;
        op = SUB;

        check_current_case(1'b0);

        a = SIGNED_MIN;
        b = 1'b1;
        op = SUB;

        check_current_case(1'b0);

        a = SIGNED_MAX;
        b = UNSIGNED_MAX;
        op = SUB;

        check_current_case(1'b0);

        a = UNSIGNED_MAX;
        b = UNSIGNED_MAX;
        op = SUB;

        check_current_case(1'b0);

        //shift boundary cases
        check_shift_boundaries(SIGNED_MAX, SLL);
        check_shift_boundaries(SIGNED_MIN, SLL);

        check_shift_boundaries(SIGNED_MAX, SRL);
        check_shift_boundaries(SIGNED_MIN, SRL);

        check_shift_boundaries(SIGNED_MAX, SRA);
        check_shift_boundaries(SIGNED_MIN, SRA);

        $display("Tests completed: %0d\nErrors detected: %0d\n", tests, errors);
        if (errors == 0) begin
            $finish_and_return(0);
        end
        else begin
            $finish_and_return(1);
        end

    end
endmodule