`timescale 1ns / 1ps
//------------------------------------------------------------------------------
// Testbench for smart_irrigation
//
// Part 1: the same 10 ns stimulus sequence shown in the Vivado waveform
//         (images/vivado_waveform.png).
// Part 2: exhaustive self-check of all 32 input combinations against the
//         K-map minterm list  F = sum m(10,12,13,14,15,26,28,29,30,31).
//------------------------------------------------------------------------------
module tb_smart_irrigation;

    reg  P, C, A, B, M;
    wire F;

    smart_irrigation dut (.P(P), .C(C), .A(A), .B(B), .M(M), .F(F));

    integer i;
    integer errors;
    reg     expected;

    initial begin
        errors = 0;
        $display(" time | P C A B M | F");

        // ---- Part 1: waveform sequence (one step every 10 ns) ----
        {P, C, A, B, M} = 5'b00000; #10;   // no rain confirmed          -> F = 0
        {P, C, A, B, M} = 5'b00110; #10;   // C = 0                      -> F = 0
        {P, C, A, B, M} = 5'b01101; #10;   // medium need                -> F = 1
        {P, C, A, B, M} = 5'b01010; #10;   // low need, dry soil         -> F = 1
        {P, C, A, B, M} = 5'b01011; #10;   // low need, moist soil       -> F = 0
        {P, C, A, B, M} = 5'b11011; #10;   // P is a don't-care          -> F = 0
        {P, C, A, B, M} = 5'b11111; #10;   // high need                  -> F = 1

        // ---- Part 2: exhaustive check ----
        for (i = 0; i < 32; i = i + 1) begin
            {P, C, A, B, M} = i[4:0];
            #1;
            case (i)
                10, 12, 13, 14, 15, 26, 28, 29, 30, 31: expected = 1'b1;
                default:                                expected = 1'b0;
            endcase
            if (F !== expected) begin
                $display("MISMATCH m%0d: P=%b C=%b A=%b B=%b M=%b  F=%b expected=%b",
                         i, P, C, A, B, M, F, expected);
                errors = errors + 1;
            end
        end

        if (errors == 0) $display("PASS: all 32 input combinations match the K-map");
        else             $display("FAIL: %0d mismatches", errors);
        $finish;
    end

    initial $monitor("%5t | %b %b %b %b %b | %b", $time, P, C, A, B, M, F);

endmodule
