* Subcircuits derived from native CDL. Dimensions use explicit um suffix.
.subckt gf180mcu_fd_sc_mcu7t5v0__inv_1 I ZN VDD VNW VPW VSS
X1 ZN I VSS VPW nfet_05v0 w=0.82u l=0.6u
X2 ZN I VDD VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__inv_1
.subckt gf180mcu_fd_sc_mcu7t5v0__inv_2 I ZN VDD VNW VPW VSS
X1 ZN I VSS VPW nfet_05v0 w=0.82u l=0.6u
X2 VSS I ZN VPW nfet_05v0 w=0.82u l=0.6u
X3 ZN I VDD VNW pfet_05v0 w=1.22u l=0.5u
X4 VDD I ZN VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__inv_2
.subckt gf180mcu_fd_sc_mcu7t5v0__inv_4 I ZN VDD VNW VPW VSS
X1 ZN I VSS VPW nfet_05v0 w=0.82u l=0.6u
X2 VSS I ZN VPW nfet_05v0 w=0.82u l=0.6u
X3 ZN I VSS VPW nfet_05v0 w=0.82u l=0.6u
X4 VSS I ZN VPW nfet_05v0 w=0.82u l=0.6u
X5 ZN I VDD VNW pfet_05v0 w=1.22u l=0.5u
X6 VDD I ZN VNW pfet_05v0 w=1.22u l=0.5u
X7 ZN I VDD VNW pfet_05v0 w=1.22u l=0.5u
X8 VDD I ZN VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__inv_4
.subckt gf180mcu_fd_sc_mcu7t5v0__buf_1 I Z VDD VNW VPW VSS
X1 VSS I Z_neg VPW nfet_05v0 w=0.36u l=0.6u
X2 Z Z_neg VSS VPW nfet_05v0 w=0.82u l=0.6u
X3 VDD I Z_neg VNW pfet_05v0 w=0.565u l=0.5u
X4 Z Z_neg VDD VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__buf_1
.subckt gf180mcu_fd_sc_mcu7t5v0__buf_2 I Z VDD VNW VPW VSS
X1 VSS I Z_neg VPW nfet_05v0 w=0.82u l=0.6u
X2 Z Z_neg VSS VPW nfet_05v0 w=0.82u l=0.6u
X3 VSS Z_neg Z VPW nfet_05v0 w=0.82u l=0.6u
X4 VDD I Z_neg VNW pfet_05v0 w=1.22u l=0.5u
X5 Z Z_neg VDD VNW pfet_05v0 w=1.22u l=0.5u
X6 VDD Z_neg Z VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__buf_2
.subckt gf180mcu_fd_sc_mcu7t5v0__nand2_1 A1 A2 ZN VDD VNW VPW VSS
X1 net_0 A2 VSS VPW nfet_05v0 w=0.82u l=0.6u
X2 ZN A1 net_0 VPW nfet_05v0 w=0.82u l=0.6u
X3 ZN A2 VDD VNW pfet_05v0 w=1.13u l=0.5u
X4 VDD A1 ZN VNW pfet_05v0 w=1.13u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__nand2_1
.subckt gf180mcu_fd_sc_mcu7t5v0__nand3_1 A1 A2 A3 ZN VDD VNW VPW VSS
X1 net_1 A3 VSS VPW nfet_05v0 w=0.82u l=0.6u
X2 net_0 A2 net_1 VPW nfet_05v0 w=0.82u l=0.6u
X3 ZN A1 net_0 VPW nfet_05v0 w=0.82u l=0.6u
X4 ZN A3 VDD VNW pfet_05v0 w=0.985u l=0.5u
X5 VDD A2 ZN VNW pfet_05v0 w=0.985u l=0.5u
X6 ZN A1 VDD VNW pfet_05v0 w=0.985u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__nand3_1
.subckt gf180mcu_fd_sc_mcu7t5v0__nor2_1 A1 A2 ZN VDD VNW VPW VSS
X1 ZN A2 VSS VPW nfet_05v0 w=0.565u l=0.6u
X2 VSS A1 ZN VPW nfet_05v0 w=0.565u l=0.6u
X3 net_0 A2 VDD VNW pfet_05v0 w=1.22u l=0.5u
X4 ZN A1 net_0 VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__nor2_1
.subckt gf180mcu_fd_sc_mcu7t5v0__nor3_1 A1 A2 A3 ZN VDD VNW VPW VSS
X1 ZN A3 VSS VPW nfet_05v0 w=0.465u l=0.6u
X2 VSS A2 ZN VPW nfet_05v0 w=0.465u l=0.6u
X3 ZN A1 VSS VPW nfet_05v0 w=0.465u l=0.6u
X4 net_1 A3 VDD VNW pfet_05v0 w=1.22u l=0.5u
X5 net_0 A2 net_1 VNW pfet_05v0 w=1.22u l=0.5u
X6 ZN A1 net_0 VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__nor3_1
.subckt gf180mcu_fd_sc_mcu7t5v0__and2_1 A1 A2 Z VDD VNW VPW VSS
X1 net_0 A1 Z_neg VPW nfet_05v0 w=0.365u l=0.6u
X2 VSS A2 net_0 VPW nfet_05v0 w=0.365u l=0.6u
X3 Z Z_neg VSS VPW nfet_05v0 w=0.815u l=0.6u
X4 Z_neg A1 VDD VNW pfet_05v0 w=0.6u l=0.5u
X5 VDD A2 Z_neg VNW pfet_05v0 w=0.6u l=0.5u
X6 Z Z_neg VDD VNW pfet_05v0 w=1.215u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__and2_1
.subckt gf180mcu_fd_sc_mcu7t5v0__or2_1 A1 A2 Z VDD VNW VPW VSS
X1 Z_neg A1 VSS VPW nfet_05v0 w=0.36u l=0.6u
X2 VSS A2 Z_neg VPW nfet_05v0 w=0.36u l=0.6u
X3 Z Z_neg VSS VPW nfet_05v0 w=0.82u l=0.6u
X4 net_0 A1 Z_neg VNW pfet_05v0 w=0.565u l=0.5u
X5 VDD A2 net_0 VNW pfet_05v0 w=0.565u l=0.5u
X6 Z Z_neg VDD VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__or2_1
.subckt gf180mcu_fd_sc_mcu7t5v0__xor2_1 A1 A2 Z VDD VNW VPW VSS
X1 I A2 VSS VPW nfet_05v0 w=0.36u l=0.6u
X2 VSS A1 I VPW nfet_05v0 w=0.36u l=0.6u
X3 Z I VSS VPW nfet_05v0 w=0.82u l=0.6u
X4 net_0 A1 Z VPW nfet_05v0 w=0.82u l=0.6u
X5 VSS A2 net_0 VPW nfet_05v0 w=0.82u l=0.6u
X6 net_2 A2 I VNW pfet_05v0 w=0.56u l=0.5u
X7 VDD A1 net_2 VNW pfet_05v0 w=0.56u l=0.5u
X8 net_1 I VDD VNW pfet_05v0 w=1.22u l=0.5u
X9 Z A1 net_1 VNW pfet_05v0 w=1.22u l=0.5u
X10 net_1 A2 Z VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__xor2_1
.subckt gf180mcu_fd_sc_mcu7t5v0__xnor2_1 A1 A2 ZN VDD VNW VPW VSS
X1 net_2 A2 I VPW nfet_05v0 w=0.36u l=0.6u
X2 VSS A1 net_2 VPW nfet_05v0 w=0.36u l=0.6u
X3 net_0 I VSS VPW nfet_05v0 w=0.82u l=0.6u
X4 ZN A1 net_0 VPW nfet_05v0 w=0.82u l=0.6u
X5 net_0 A2 ZN VPW nfet_05v0 w=0.82u l=0.6u
X6 I A2 VDD VNW pfet_05v0 w=0.56u l=0.5u
X7 VDD A1 I VNW pfet_05v0 w=0.56u l=0.5u
X8 ZN I VDD VNW pfet_05v0 w=1.095u l=0.5u
X9 net_1 A1 ZN VNW pfet_05v0 w=1.095u l=0.5u
X10 VDD A2 net_1 VNW pfet_05v0 w=1.095u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__xnor2_1
.subckt gf180mcu_fd_sc_mcu7t5v0__mux2_1 I0 I1 S Z VDD VNW VPW VSS
X1 VSS int04 Z VPW nfet_05v0 w=0.82u l=0.6u
X2 net_1 I1 VSS VPW nfet_05v0 w=0.36u l=0.6u
X3 int04 S net_1 VPW nfet_05v0 w=0.36u l=0.6u
X4 net_3 sel1_n int04 VPW nfet_05v0 w=0.36u l=0.6u
X5 VSS I0 net_3 VPW nfet_05v0 w=0.36u l=0.6u
X6 sel1_n S VSS VPW nfet_05v0 w=0.36u l=0.6u
X7 VDD int04 Z VNW pfet_05v0 w=1.22u l=0.5u
X8 net_0 I1 VDD VNW pfet_05v0 w=0.615u l=0.5u
X9 int04 sel1_n net_0 VNW pfet_05v0 w=0.615u l=0.5u
X10 net_2 S int04 VNW pfet_05v0 w=0.615u l=0.5u
X11 VDD I0 net_2 VNW pfet_05v0 w=0.615u l=0.5u
X12 sel1_n S VDD VNW pfet_05v0 w=0.615u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__mux2_1
.subckt gf180mcu_fd_sc_mcu7t5v0__dffq_1 D CLK Q VDD VNW VPW VSS
X1 VSS CLK ncki VPW nfet_05v0 w=0.405u l=0.6u
X2 cki ncki VSS VPW nfet_05v0 w=0.405u l=0.6u
X3 net5 ncki VSS VPW nfet_05v0 w=0.36u l=0.6u
X4 net4 D net5 VPW nfet_05v0 w=0.36u l=0.6u
X5 net6 cki net4 VPW nfet_05v0 w=0.36u l=0.6u
X6 VSS net0 net6 VPW nfet_05v0 w=0.36u l=0.6u
X7 net0 net4 VSS VPW nfet_05v0 w=0.36u l=0.6u
X8 net2 cki net0 VPW nfet_05v0 w=0.36u l=0.6u
X9 net1 ncki net2 VPW nfet_05v0 w=0.36u l=0.6u
X10 VSS net3 net1 VPW nfet_05v0 w=0.36u l=0.6u
X11 net3 net2 VSS VPW nfet_05v0 w=0.4u l=0.6u
X12 Q net3 VSS VPW nfet_05v0 w=0.82u l=0.6u
X13 VDD CLK ncki VNW pfet_05v0 w=0.865u l=0.5u
X14 cki ncki VDD VNW pfet_05v0 w=0.865u l=0.5u
X15 net7 cki VDD VNW pfet_05v0 w=0.36u l=0.5u
X16 net4 D net7 VNW pfet_05v0 w=0.36u l=0.5u
X17 net8 ncki net4 VNW pfet_05v0 w=0.36u l=0.5u
X18 VDD net0 net8 VNW pfet_05v0 w=0.36u l=0.5u
X19 net0 net4 VDD VNW pfet_05v0 w=0.36u l=0.5u
X20 net2 ncki net0 VNW pfet_05v0 w=0.36u l=0.5u
X21 net1x cki net2 VNW pfet_05v0 w=0.36u l=0.5u
X22 VDD net3 net1x VNW pfet_05v0 w=0.36u l=0.5u
X23 net3 net2 VDD VNW pfet_05v0 w=0.8u l=0.5u
X24 Q net3 VDD VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__dffq_1
.subckt gf180mcu_fd_sc_mcu7t5v0__dffrnq_1 D RN CLK Q VDD VNW VPW VSS
X1 ncki CLK VSS VPW nfet_05v0 w=0.405u l=0.6u
X2 cki ncki VSS VPW nfet_05v0 w=0.405u l=0.6u
X3 net10 D VSS VPW nfet_05v0 w=0.36u l=0.6u
X4 net10 ncki net1 VPW nfet_05v0 w=0.36u l=0.6u
X5 net1 cki net15 VPW nfet_05v0 w=0.36u l=0.6u
X6 net12 net2 net15 VPW nfet_05v0 w=0.36u l=0.6u
X7 VSS RN net12 VPW nfet_05v0 w=0.36u l=0.6u
X8 VSS net1 net2 VPW nfet_05v0 w=0.36u l=0.6u
X9 net8 cki net2 VPW nfet_05v0 w=0.36u l=0.6u
X10 net11 ncki net8 VPW nfet_05v0 w=0.36u l=0.6u
X11 net11 net4 VSS VPW nfet_05v0 w=0.36u l=0.6u
X12 net0 RN VSS VPW nfet_05v0 w=0.36u l=0.6u
X13 net4 net8 net0 VPW nfet_05v0 w=0.4u l=0.6u
X14 Q net4 VSS VPW nfet_05v0 w=0.815u l=0.6u
X15 ncki CLK VDD VNW pfet_05v0 w=0.865u l=0.5u
X16 cki ncki VDD VNW pfet_05v0 w=0.865u l=0.5u
X17 VDD D net10 VNW pfet_05v0 w=0.78u l=0.5u
X18 net1 cki net10 VNW pfet_05v0 w=0.78u l=0.5u
X19 net9 ncki net1 VNW pfet_05v0 w=0.78u l=0.5u
X20 VDD net2 net9 VNW pfet_05v0 w=0.78u l=0.5u
X21 net9 RN VDD VNW pfet_05v0 w=0.78u l=0.5u
X22 VDD net1 net2 VNW pfet_05v0 w=0.505u l=0.5u
X23 net2 ncki net8 VNW pfet_05v0 w=0.505u l=0.5u
X24 net8 cki net11 VNW pfet_05v0 w=0.505u l=0.5u
X25 net11 net4 VDD VNW pfet_05v0 w=0.505u l=0.5u
X26 net4 RN VDD VNW pfet_05v0 w=1u l=0.5u
X27 VDD net8 net4 VNW pfet_05v0 w=1u l=0.5u
X28 Q net4 VDD VNW pfet_05v0 w=1.215u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__dffrnq_1
.subckt gf180mcu_fd_sc_mcu7t5v0__latq_1 D E Q VDD VNW VPW VSS
X1 VSS E net4 VPW nfet_05v0 w=0.46u l=0.6u
X2 net7 net4 VSS VPW nfet_05v0 w=0.39u l=0.6u
X3 VSS D net3 VPW nfet_05v0 w=0.395u l=0.6u
X4 net5 net7 net3 VPW nfet_05v0 w=0.395u l=0.6u
X5 net2 net4 net5 VPW nfet_05v0 w=0.395u l=0.6u
X6 net2 net6 VSS VPW nfet_05v0 w=0.465u l=0.6u
X7 net6 net5 VSS VPW nfet_05v0 w=0.465u l=0.6u
X8 Q net5 VSS VPW nfet_05v0 w=0.82u l=0.6u
X9 VDD E net4 VNW pfet_05v0 w=0.92u l=0.5u
X10 net7 net4 VDD VNW pfet_05v0 w=0.625u l=0.5u
X11 VDD D net1 VNW pfet_05v0 w=0.63u l=0.5u
X12 net1 net4 net5 VNW pfet_05v0 w=0.63u l=0.5u
X13 net5 net7 net0 VNW pfet_05v0 w=0.63u l=0.5u
X14 net0 net6 VDD VNW pfet_05v0 w=0.925u l=0.5u
X15 net6 net5 VDD VNW pfet_05v0 w=0.925u l=0.5u
X16 Q net5 VDD VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__latq_1
.subckt gf180mcu_fd_sc_mcu7t5v0__tieh Z VDD VNW VPW VSS
X1 VSS A A VPW nfet_05v0 w=0.82u l=0.6u
X2 VDD A Z VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__tieh
.subckt gf180mcu_fd_sc_mcu7t5v0__tiel ZN VDD VNW VPW VSS
X1 VSS A ZN VPW nfet_05v0 w=0.82u l=0.6u
X2 VDD A A VNW pfet_05v0 w=1.22u l=0.5u
.ends gf180mcu_fd_sc_mcu7t5v0__tiel
.subckt gf180mcu_fd_sc_mcu7t5v0__filltie VDD VSS
.ends gf180mcu_fd_sc_mcu7t5v0__filltie
.subckt gf180mcu_fd_sc_mcu7t5v0__fill_1 VDD VNW VPW VSS
.ends gf180mcu_fd_sc_mcu7t5v0__fill_1
.subckt INV_X1 A Y VDD VSS
Xu A Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__inv_1
.ends INV_X1
.subckt INV_X2 A Y VDD VSS
Xu A Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__inv_2
.ends INV_X2
.subckt INV_X4 A Y VDD VSS
Xu A Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__inv_4
.ends INV_X4
.subckt BUF_X1 A Y VDD VSS
Xu A Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__buf_1
.ends BUF_X1
.subckt BUF_X2 A Y VDD VSS
Xu A Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__buf_2
.ends BUF_X2
.subckt NAND2 A B Y VDD VSS
Xu A B Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__nand2_1
.ends NAND2
.subckt NAND3 A B C Y VDD VSS
Xu A B C Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__nand3_1
.ends NAND3
.subckt NOR2 A B Y VDD VSS
Xu A B Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__nor2_1
.ends NOR2
.subckt NOR3 A B C Y VDD VSS
Xu A B C Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__nor3_1
.ends NOR3
.subckt AND2 A B Y VDD VSS
Xu A B Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__and2_1
.ends AND2
.subckt OR2 A B Y VDD VSS
Xu A B Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__or2_1
.ends OR2
.subckt XOR2 A B Y VDD VSS
Xu A B Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__xor2_1
.ends XOR2
.subckt XNOR2 A B Y VDD VSS
Xu A B Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__xnor2_1
.ends XNOR2
.subckt MUX2 A B S Y VDD VSS
Xu A B S Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__mux2_1
.ends MUX2
.subckt DFF D CLK Q VDD VSS
Xu D CLK Q VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__dffq_1
.ends DFF
.subckt DFFR D CLK RESET_B Q VDD VSS
Xu D RESET_B CLK Q VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__dffrnq_1
.ends DFFR
.subckt DLATCH D GATE Q VDD VSS
Xu D GATE Q VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__latq_1
.ends DLATCH
.subckt TIEHI Y VDD VSS
Xu Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__tieh
.ends TIEHI
.subckt TIELO Y VDD VSS
Xu Y VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__tiel
.ends TIELO
.subckt TAP VDD VSS
Xu VDD VSS gf180mcu_fd_sc_mcu7t5v0__filltie
.ends TAP
.subckt FILL VDD VSS
Xu VDD VDD VSS VSS gf180mcu_fd_sc_mcu7t5v0__fill_1
.ends FILL
