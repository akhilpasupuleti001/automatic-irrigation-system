`timescale 1ns / 1ps
//------------------------------------------------------------------------------
// Automatic Irrigation System - Phase 1 (combinational control logic)
//
// Inputs
//   P : rain prediction        (0 = not predicted, 1 = predicted)   -> don't care
//   C : confirmed rain / enable (see truth table in README)
//   A : water requirement MSB  \  AB = 00 very low, 01 low,
//   B : water requirement LSB  /       10 medium,   11 high
//   M : soil moisture          (0 = dry, 1 = moist)
//
// Output
//   F : irrigation valve       (0 = OFF, 1 = ON)
//
// Truth table -> 5-variable K-map (P C A B M):
//   F = sum m(10, 12, 13, 14, 15, 26, 28, 29, 30, 31)
//   F = C . (A + B . M')
//
// P never changes F (all its minterms come in pairs), so it is a don't-care.
//------------------------------------------------------------------------------
module smart_irrigation (
    input  wire P,
    input  wire C,
    input  wire A,
    input  wire B,
    input  wire M,
    output wire F
);

    // Gate-level form of F = C(A + BM')
    wire m_n;       // M'
    wire b_dry;     // B . M'  -> low requirement and soil is dry
    wire need;      // A + B . M'

    not  g1 (m_n,   M);
    and  g2 (b_dry, B, m_n);
    or   g3 (need,  A, b_dry);
    and  g4 (F,     C, need);

endmodule
