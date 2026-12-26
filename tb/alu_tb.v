`timescale 1ns/1ps

module alu_tb;

    localparam integer WIDTH = 4;
    integer errors;


    reg [WIDTH-1:0] a, b;
    reg [WIDTH-1:0] op;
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

    initial begin
        $dumpfile("build/alu.vcd");
        $dumpvars(0, alu_tb);

        errors = 0;


        //-----
        a = 4'b0010;
        b = 4'b0011;
        op = 4'b0000;

        #10;

        if (result !== 4'b0101 || zero !== 0 || negative !== 0 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----
        a = 4'b0111;
        b = 4'b0001;
        op = 4'b0000;
        #10;

        if (result !== 4'b1000 || zero !== 0 || negative !== 1 || carry !== 0 || overflow !== 1) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----3
        a = 4'b1111;
        b = 4'b0001;
        op = 4'b0000;
        #10;

        if (result !== 4'b0000 || zero !== 1 || negative !== 0 || carry !== 1 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----4
        a = 4'b1000;
        b = 4'b1000;
        op = 4'b0000;
        #10;

        if (result !== 4'b0000 || zero !== 1 || negative !== 0 || carry !== 1 || overflow !== 1) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SUB
        a = 4'b0101;
        b = 4'b0011;
        op = 4'b0001;
        #10;

        if (result !== 4'b0010 || zero !== 0 || negative !== 0 || carry !== 1 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SUB
        a = 4'b0011;
        b = 4'b0101;
        op = 4'b0001;
        #10;

        if (result !== 4'b1110 || zero !== 0 || negative !== 1 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SUB
        a = 4'b1000;
        b = 4'b0001;
        op = 4'b0001;
        #10;

        if (result !== 4'b0111 || zero !== 0 || negative !== 0 || carry !== 1 || overflow !== 1) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SUB
        a = 4'b0101;
        b = 4'b0101;
        op = 4'b0001;
        #10;

        if (result !== 4'b0000 || zero !== 1 || negative !== 0 || carry !== 1 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----AND
        a = 4'b1010;
        b = 4'b0101;
        op = 4'b0010;
        #10;

        if (result !== 4'b0000 || zero !== 1 || negative !== 0 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----OR
        a = 4'b1010;
        b = 4'b0101;
        op = 4'b0011;
        #10;

        if (result !== 4'b1111 || zero !== 0 || negative !== 1 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----XOR
        a = 4'b1100;
        b = 4'b1010;
        op = 4'b0100;
        #10;

        if (result !== 4'b0110 || zero !== 0 || negative !== 0 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----NOT
        a = 4'b1100;
        b = 4'b0000;
        op = 4'b0101;
        #10;

        if (result !== 4'b0011 || zero !== 0 || negative !== 0 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SLL
        a = 4'b1001;
        b = 4'b0001;
        op = 4'b0110;
        #10;

        if (result !== 4'b0010 || zero !== 0 || negative !== 0 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SRL
        a = 4'b1001;
        b = 4'b0001;
        op = 4'b0111;
        #10;

        if (result !== 4'b0100 || zero !== 0 || negative !== 0 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SRA
        a = 4'b1001;
        b = 4'b0001;
        op = 4'b1000;
        #10;

        if (result !== 4'b1100 || zero !== 0 || negative !== 1 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SLL
        a = 4'b1001;
        b = 4'b0100;
        op = 4'b0110;
        #10;

        if (result !== 4'b0000 || zero !== 1 || negative !== 0 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SRL
        a = 4'b1001;
        b = 4'b0100;
        op = 4'b0111;
        #10;

        if (result !== 4'b0000 || zero !== 1 || negative !== 0 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SRA
        a = 4'b1001;
        b = 4'b0100;
        op = 4'b1000;
        #10;

        if (result !== 4'b1111 || zero !== 0 || negative !== 1 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SLT
        a = 4'b1111;
        b = 4'b0001;
        op = 4'b1001;
        #10;

        if (result !== 4'b0001 || zero !== 0 || negative !== 0 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----SLTU
        a = 4'b1111;
        b = 4'b0001;
        op = 4'b1010;
        #10;

        if (result !== 4'b0000 || zero !== 1 || negative !== 0 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end

        //-----RESERVED
        a = 4'b1111;
        b = 4'b1111;
        op = 4'b1011;
        #10;

        if (result !== 4'b0000 || zero !== 1 || negative !== 0 || carry !== 0 || overflow !== 0) begin
            errors = errors + 1;
            $display("a = %b, b = %b, result = %b, zero = %b, negative = %b, carry = %b, overflow = %b", a, b, result, zero, negative, carry, overflow);
        end



        if (errors == 0) begin
            $display("No errors");
        end
        else begin
            $display("%d errors detected", errors);
        end

        $finish;
    end
endmodule