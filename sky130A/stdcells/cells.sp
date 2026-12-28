* Subcircuits derived from native CDL. Dimensions use micrometres with open_pdks scale=1u.
.subckt sky130_fd_sc_hd__inv_1 A VGND VNB VPB VPWR Y
X1 Y A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X2 Y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
.ends sky130_fd_sc_hd__inv_1
.subckt sky130_fd_sc_hd__inv_2 A VGND VNB VPB VPWR Y
X1 Y A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X2 Y A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X3 Y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X4 Y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
.ends sky130_fd_sc_hd__inv_2
.subckt sky130_fd_sc_hd__inv_4 A VGND VNB VPB VPWR Y
X1 Y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X2 Y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X3 Y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X4 Y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X5 Y A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X6 Y A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X7 Y A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X8 Y A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
.ends sky130_fd_sc_hd__inv_4
.subckt sky130_fd_sc_hd__buf_1 A VGND VNB VPB VPWR X
X1 Ab A VGND VNB sky130_fd_pr__nfet_01v8 w=0.52 l=0.15
X2 X Ab VGND VNB sky130_fd_pr__nfet_01v8 w=0.52 l=0.15
X3 Ab A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.79 l=0.15
X4 X Ab VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.79 l=0.15
.ends sky130_fd_sc_hd__buf_1
.subckt sky130_fd_sc_hd__buf_2 A VGND VNB VPB VPWR X
X1 Ab A VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X2 X Ab VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X3 X Ab VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X4 Ab A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.64 l=0.15
X5 X Ab VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X6 X Ab VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
.ends sky130_fd_sc_hd__buf_2
.subckt sky130_fd_sc_hd__nand2_1 A B VGND VNB VPB VPWR Y
X1 Y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X2 Y B VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X3 Y A sndA VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X4 sndA B VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
.ends sky130_fd_sc_hd__nand2_1
.subckt sky130_fd_sc_hd__nand3_1 A B C VGND VNB VPB VPWR Y
X1 Y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X2 Y B VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X3 Y C VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X4 Y A sndA VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X5 sndA B sndB VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X6 sndB C VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
.ends sky130_fd_sc_hd__nand3_1
.subckt sky130_fd_sc_hd__nor2_1 A B VGND VNB VPB VPWR Y
X1 VPWR A sndPA VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X2 sndPA B Y VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X3 Y A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X4 Y B VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
.ends sky130_fd_sc_hd__nor2_1
.subckt sky130_fd_sc_hd__nor3_1 A B C VGND VNB VPB VPWR Y
X1 VPWR A sndPA VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X2 sndPA B sndPB VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X3 sndPB C Y VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X4 Y A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X5 Y B VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X6 Y C VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
.ends sky130_fd_sc_hd__nor3_1
.subckt sky130_fd_sc_hd__and2_1 A B VGND VNB VPB VPWR X
X1 y A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X2 y B VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X3 X y VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X4 y A sndA VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X5 sndA B VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X6 X y VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
.ends sky130_fd_sc_hd__and2_1
.subckt sky130_fd_sc_hd__or2_1 A B VGND VNB VPB VPWR X
X1 VPWR A sndPA VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X2 sndPA B y VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X3 X y VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X4 y A VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X5 y B VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X6 X y VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
.ends sky130_fd_sc_hd__or2_1
.subckt sky130_fd_sc_hd__xor2_1 A B VGND VNB VPB VPWR X
X1 inor A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X2 inor B VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X3 VGND A sndNA VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X4 sndNA B X VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X5 X inor VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X6 VPWR A sndPA VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X7 sndPA B inor VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X8 pmid A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X9 pmid B VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X10 X inor pmid VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
.ends sky130_fd_sc_hd__xor2_1
.subckt sky130_fd_sc_hd__xnor2_1 A B VGND VNB VPB VPWR Y
X1 VGND A sndNA VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X2 sndNA B inand VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X3 nmid A VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X4 nmid B VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X5 Y inand nmid VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X6 inand A VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X7 inand B VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X8 VPWR A sndPA VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X9 sndPA B Y VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X10 Y inand VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
.ends sky130_fd_sc_hd__xnor2_1
.subckt sky130_fd_sc_hd__mux2_1 A0 A1 S VGND VNB VPB VPWR X
X1 xb A0 smdNA0 VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X2 smdNA0 Sb VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X3 xb A1 sndNA1 VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X4 sndNA1 S VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X5 Sb S VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X6 X xb VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X7 VPWR S sndPS VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X8 sndPS A0 xb VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X9 VPWR Sb sndPSb VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X10 sndPSb A1 xb VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X11 Sb S VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X12 X xb VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
.ends sky130_fd_sc_hd__mux2_1
.subckt sky130_fd_sc_hd__dfxtp_1 CLK D VGND VNB VPB VPWR Q
X1 M0 clkpos net79 VNB sky130_fd_pr__nfet_01v8 w=0.36 l=0.15
X2 net79 M1 VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X3 Q S1 VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X4 db clkneg M0 VNB sky130_fd_pr__nfet_01v8 w=0.36 l=0.15
X5 db D VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X6 S0 clkneg net59 VNB sky130_fd_pr__nfet_01v8 w=0.36 l=0.15
X7 net59 S1 VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X8 M1 clkpos S0 VNB sky130_fd_pr__nfet_01v8 w=0.36 l=0.15
X9 S1 S0 VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X10 clkneg CLK VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X11 clkpos clkneg VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X12 M1 M0 VGND VNB sky130_fd_pr__nfet_01v8 w=0.64 l=0.15
X13 M0 clkneg net107 VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X14 S1 S0 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X15 S0 clkpos net122 VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X16 M1 M0 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.75 l=0.15
X17 net122 S1 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X18 clkneg CLK VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.64 l=0.15
X19 net107 M1 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X20 Q S1 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X21 db clkpos M0 VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X22 db D VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X23 M1 clkneg S0 VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X24 clkpos clkneg VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.64 l=0.15
.ends sky130_fd_sc_hd__dfxtp_1
.subckt sky130_fd_sc_hd__dfrtp_1 CLK D RESET_B VGND VNB VPB VPWR Q
X1 clkpos clkneg VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X2 db clkneg M0 VNB sky130_fd_pr__nfet_01v8 w=0.36 l=0.15
X3 net82 s0 net108 VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X4 net108 RESET_B VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X5 net101 RESET_B VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X6 M0 clkpos net93 VNB sky130_fd_pr__nfet_01v8 w=0.36 l=0.15
X7 net93 M1 net101 VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X8 s0 clkneg net81 VNB sky130_fd_pr__nfet_01v8 w=0.36 l=0.15
X9 Q net82 VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X10 net81 net82 VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X11 clkneg CLK VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X12 M1 M0 VGND VNB sky130_fd_pr__nfet_01v8 w=0.64 l=0.15
X13 db D VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X14 M1 clkpos s0 VNB sky130_fd_pr__nfet_01v8 w=0.36 l=0.15
X15 clkpos clkneg VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.64 l=0.15
X16 db clkpos M0 VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X17 net165 net82 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X18 net82 RESET_B VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X19 s0 clkpos net165 VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X20 net82 s0 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X21 net144 M1 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X22 M0 clkneg net144 VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X23 net144 RESET_B VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X24 Q net82 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X25 clkneg CLK VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.64 l=0.15
X26 M1 M0 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.84 l=0.15
X27 db D VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X28 M1 clkneg s0 VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
.ends sky130_fd_sc_hd__dfrtp_1
.subckt sky130_fd_sc_hd__dlxtp_1 D GATE VGND VNB VPB VPWR Q
X1 clkpos clkneg VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.64 l=0.15
X2 M0 clkneg net51 VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X3 Q m1 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X4 clkneg GATE VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.64 l=0.15
X5 net51 db VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.64 l=0.15
X6 net47 m1 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X7 M0 clkpos net47 VPB sky130_fd_pr__pfet_01v8_hvt w=0.42 l=0.15
X8 m1 M0 VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=1 l=0.15
X9 db D VPWR VPB sky130_fd_pr__pfet_01v8_hvt w=0.64 l=0.15
X10 clkneg GATE VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X11 Q m1 VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X12 M0 clkneg net94 VNB sky130_fd_pr__nfet_01v8 w=0.36 l=0.15
X13 net94 m1 VGND VNB sky130_fd_pr__nfet_01v8 w=0.36 l=0.15
X14 m1 M0 VGND VNB sky130_fd_pr__nfet_01v8 w=0.65 l=0.15
X15 clkpos clkneg VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X16 db D VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
X17 M0 clkpos net74 VNB sky130_fd_pr__nfet_01v8 w=0.36 l=0.15
X18 net74 db VGND VNB sky130_fd_pr__nfet_01v8 w=0.42 l=0.15
.ends sky130_fd_sc_hd__dlxtp_1
.subckt sky130_fd_sc_hd__conb_1 VGND VNB VPB VPWR HI LO
rI12 VGND LO 1m
rI11 HI VPWR 1m
.ends sky130_fd_sc_hd__conb_1
.subckt sky130_fd_sc_hd__tapvpwrvgnd_1 VGND VPWR
.ends sky130_fd_sc_hd__tapvpwrvgnd_1
.subckt sky130_fd_sc_hd__fill_1 VGND VNB VPB VPWR
.ends sky130_fd_sc_hd__fill_1
.subckt INV_X1 A Y VDD VSS
Xu A VSS VSS VDD VDD Y sky130_fd_sc_hd__inv_1
.ends INV_X1
.subckt INV_X2 A Y VDD VSS
Xu A VSS VSS VDD VDD Y sky130_fd_sc_hd__inv_2
.ends INV_X2
.subckt INV_X4 A Y VDD VSS
Xu A VSS VSS VDD VDD Y sky130_fd_sc_hd__inv_4
.ends INV_X4
.subckt BUF_X1 A Y VDD VSS
Xu A VSS VSS VDD VDD Y sky130_fd_sc_hd__buf_1
.ends BUF_X1
.subckt BUF_X2 A Y VDD VSS
Xu A VSS VSS VDD VDD Y sky130_fd_sc_hd__buf_2
.ends BUF_X2
.subckt NAND2 A B Y VDD VSS
Xu A B VSS VSS VDD VDD Y sky130_fd_sc_hd__nand2_1
.ends NAND2
.subckt NAND3 A B C Y VDD VSS
Xu A B C VSS VSS VDD VDD Y sky130_fd_sc_hd__nand3_1
.ends NAND3
.subckt NOR2 A B Y VDD VSS
Xu A B VSS VSS VDD VDD Y sky130_fd_sc_hd__nor2_1
.ends NOR2
.subckt NOR3 A B C Y VDD VSS
Xu A B C VSS VSS VDD VDD Y sky130_fd_sc_hd__nor3_1
.ends NOR3
.subckt AND2 A B Y VDD VSS
Xu A B VSS VSS VDD VDD Y sky130_fd_sc_hd__and2_1
.ends AND2
.subckt OR2 A B Y VDD VSS
Xu A B VSS VSS VDD VDD Y sky130_fd_sc_hd__or2_1
.ends OR2
.subckt XOR2 A B Y VDD VSS
Xu A B VSS VSS VDD VDD Y sky130_fd_sc_hd__xor2_1
.ends XOR2
.subckt XNOR2 A B Y VDD VSS
Xu A B VSS VSS VDD VDD Y sky130_fd_sc_hd__xnor2_1
.ends XNOR2
.subckt MUX2 A B S Y VDD VSS
Xu A B S VSS VSS VDD VDD Y sky130_fd_sc_hd__mux2_1
.ends MUX2
.subckt DFF D CLK Q VDD VSS
Xu CLK D VSS VSS VDD VDD Q sky130_fd_sc_hd__dfxtp_1
.ends DFF
.subckt DFFR D CLK RESET_B Q VDD VSS
Xu CLK D RESET_B VSS VSS VDD VDD Q sky130_fd_sc_hd__dfrtp_1
.ends DFFR
.subckt DLATCH D GATE Q VDD VSS
Xu D GATE VSS VSS VDD VDD Q sky130_fd_sc_hd__dlxtp_1
.ends DLATCH
.subckt TIEHI Y VDD VSS
Xu VSS VSS VDD VDD Y UNUSED sky130_fd_sc_hd__conb_1
.ends TIEHI
.subckt TIELO Y VDD VSS
Xu VSS VSS VDD VDD UNUSED Y sky130_fd_sc_hd__conb_1
.ends TIELO
.subckt TAP VDD VSS
Xu VSS VDD sky130_fd_sc_hd__tapvpwrvgnd_1
.ends TAP
.subckt FILL VDD VSS
Xu VSS VSS VDD VDD sky130_fd_sc_hd__fill_1
.ends FILL
