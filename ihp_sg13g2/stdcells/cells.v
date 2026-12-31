// Technology-independent functional models for IHP SG13G2 core cells.
module INV_X1(input A, output Y, inout VDD, inout VSS);
  assign Y = ~A;
endmodule
module INV_X2(input A, output Y, inout VDD, inout VSS);
  assign Y = ~A;
endmodule
module INV_X4(input A, output Y, inout VDD, inout VSS);
  assign Y = ~A;
endmodule
module BUF_X1(input A, output X, inout VDD, inout VSS);
  assign X = A;
endmodule
module BUF_X2(input A, output X, inout VDD, inout VSS);
  assign X = A;
endmodule
module NAND2(input A, input B, output Y, inout VDD, inout VSS);
  assign Y = ~(A & B);
endmodule
module NAND3(input A, input B, input C, output Y, inout VDD, inout VSS);
  assign Y = ~(A & B & C);
endmodule
module NOR2(input A, input B, output Y, inout VDD, inout VSS);
  assign Y = ~(A | B);
endmodule
module NOR3(input A, input B, input C, output Y, inout VDD, inout VSS);
  assign Y = ~(A | B | C);
endmodule
module AND2(input A, input B, output X, inout VDD, inout VSS);
  assign X = A & B;
endmodule
module OR2(input A, input B, output X, inout VDD, inout VSS);
  assign X = A | B;
endmodule
module XOR2(input A, input B, output X, inout VDD, inout VSS);
  assign X = A ^ B;
endmodule
module XNOR2(input A, input B, output Y, inout VDD, inout VSS);
  assign Y = ~(A ^ B);
endmodule
module MUX2(input A0, input A1, input S, output X, inout VDD, inout VSS);
  assign X = S ? A1 : A0;
endmodule
module DFF(input D, input CLK, output Q, inout VDD, inout VSS);
  always @(posedge CLK) Q <= D;
endmodule
module DFFR(input D, input CLK, input RESET_B, output Q, inout VDD, inout VSS);
  always @(posedge CLK or negedge RESET_B) Q <= !RESET_B ? 1'b0 : D;
endmodule
module DLATCH(input D, input GATE, output Q, inout VDD, inout VSS);
  always @* if (GATE) Q <= D;
endmodule
module TIEHI(output L_HI, inout VDD, inout VSS);
  assign L_HI = 1'b1;
endmodule
module TIELO(output L_LO, inout VDD, inout VSS);
  assign L_LO = 1'b0;
endmodule
module TAP(inout VDD, inout VSS);
endmodule
module FILL(inout VDD, inout VSS);
endmodule
