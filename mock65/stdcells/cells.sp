* Synthetic CMOS. Dimensions are in micrometres with explicit suffixes.
.subckt INV_X1 A Y VDD VSS
M0 Y A VSS VSS nch w=0.36u l=0.06u
M1 Y A VDD VDD pch w=0.72u l=0.06u
.ends INV_X1

.subckt INV_X2 A Y VDD VSS
M0 Y A VSS VSS nch w=0.72u l=0.06u
M1 Y A VDD VDD pch w=1.44u l=0.06u
.ends INV_X2

.subckt INV_X4 A Y VDD VSS
M0 Y A VSS VSS nch w=1.44u l=0.06u
M1 Y A VDD VDD pch w=2.88u l=0.06u
.ends INV_X4

.subckt BUF_X1 A Y VDD VSS
M0 a_b A VSS VSS nch w=0.36u l=0.06u
M1 a_b A VDD VDD pch w=0.72u l=0.06u
M2 Y a_b VSS VSS nch w=0.36u l=0.06u
M3 Y a_b VDD VDD pch w=0.72u l=0.06u
.ends BUF_X1

.subckt BUF_X2 A Y VDD VSS
M0 a_b A VSS VSS nch w=0.36u l=0.06u
M1 a_b A VDD VDD pch w=0.72u l=0.06u
M2 Y a_b VSS VSS nch w=0.72u l=0.06u
M3 Y a_b VDD VDD pch w=1.44u l=0.06u
.ends BUF_X2

.subckt NAND2 A B Y VDD VSS
M0 Y A n1 VSS nch w=0.36u l=0.06u
M1 Y A VDD VDD pch w=0.72u l=0.06u
M2 n1 B VSS VSS nch w=0.36u l=0.06u
M3 Y B VDD VDD pch w=0.72u l=0.06u
.ends NAND2

.subckt NAND3 A B C Y VDD VSS
M0 Y A n1 VSS nch w=0.36u l=0.06u
M1 Y A VDD VDD pch w=0.72u l=0.06u
M2 n1 B n2 VSS nch w=0.36u l=0.06u
M3 Y B VDD VDD pch w=0.72u l=0.06u
M4 n2 C VSS VSS nch w=0.36u l=0.06u
M5 Y C VDD VDD pch w=0.72u l=0.06u
.ends NAND3

.subckt NOR2 A B Y VDD VSS
M0 Y A VSS VSS nch w=0.36u l=0.06u
M1 Y A n1 VDD pch w=0.72u l=0.06u
M2 Y B VSS VSS nch w=0.36u l=0.06u
M3 n1 B VDD VDD pch w=0.72u l=0.06u
.ends NOR2

.subckt NOR3 A B C Y VDD VSS
M0 Y A VSS VSS nch w=0.36u l=0.06u
M1 Y A n1 VDD pch w=0.72u l=0.06u
M2 Y B VSS VSS nch w=0.36u l=0.06u
M3 n1 B n2 VDD pch w=0.72u l=0.06u
M4 Y C VSS VSS nch w=0.36u l=0.06u
M5 n2 C VDD VDD pch w=0.72u l=0.06u
.ends NOR3

.subckt AND2 A B Y VDD VSS
M0 mid A n1 VSS nch w=0.36u l=0.06u
M1 mid A VDD VDD pch w=0.72u l=0.06u
M2 n1 B VSS VSS nch w=0.36u l=0.06u
M3 mid B VDD VDD pch w=0.72u l=0.06u
M4 Y mid VSS VSS nch w=0.36u l=0.06u
M5 Y mid VDD VDD pch w=0.72u l=0.06u
.ends AND2

.subckt OR2 A B Y VDD VSS
M0 mid A VSS VSS nch w=0.36u l=0.06u
M1 mid A n1 VDD pch w=0.72u l=0.06u
M2 mid B VSS VSS nch w=0.36u l=0.06u
M3 n1 B VDD VDD pch w=0.72u l=0.06u
M4 Y mid VSS VSS nch w=0.36u l=0.06u
M5 Y mid VDD VDD pch w=0.72u l=0.06u
.ends OR2

.subckt XOR2 A B Y VDD VSS
M0 ab A n1 VSS nch w=0.36u l=0.06u
M1 ab A VDD VDD pch w=0.72u l=0.06u
M2 n1 B VSS VSS nch w=0.36u l=0.06u
M3 ab B VDD VDD pch w=0.72u l=0.06u
M4 left A n2 VSS nch w=0.36u l=0.06u
M5 left A VDD VDD pch w=0.72u l=0.06u
M6 n2 ab VSS VSS nch w=0.36u l=0.06u
M7 left ab VDD VDD pch w=0.72u l=0.06u
M8 right B n3 VSS nch w=0.36u l=0.06u
M9 right B VDD VDD pch w=0.72u l=0.06u
M10 n3 ab VSS VSS nch w=0.36u l=0.06u
M11 right ab VDD VDD pch w=0.72u l=0.06u
M12 Y left n4 VSS nch w=0.36u l=0.06u
M13 Y left VDD VDD pch w=0.72u l=0.06u
M14 n4 right VSS VSS nch w=0.36u l=0.06u
M15 Y right VDD VDD pch w=0.72u l=0.06u
.ends XOR2

.subckt XNOR2 A B Y VDD VSS
M0 ab A n1 VSS nch w=0.36u l=0.06u
M1 ab A VDD VDD pch w=0.72u l=0.06u
M2 n1 B VSS VSS nch w=0.36u l=0.06u
M3 ab B VDD VDD pch w=0.72u l=0.06u
M4 left A n2 VSS nch w=0.36u l=0.06u
M5 left A VDD VDD pch w=0.72u l=0.06u
M6 n2 ab VSS VSS nch w=0.36u l=0.06u
M7 left ab VDD VDD pch w=0.72u l=0.06u
M8 right B n3 VSS nch w=0.36u l=0.06u
M9 right B VDD VDD pch w=0.72u l=0.06u
M10 n3 ab VSS VSS nch w=0.36u l=0.06u
M11 right ab VDD VDD pch w=0.72u l=0.06u
M12 xor left n4 VSS nch w=0.36u l=0.06u
M13 xor left VDD VDD pch w=0.72u l=0.06u
M14 n4 right VSS VSS nch w=0.36u l=0.06u
M15 xor right VDD VDD pch w=0.72u l=0.06u
M16 Y xor VSS VSS nch w=0.36u l=0.06u
M17 Y xor VDD VDD pch w=0.72u l=0.06u
.ends XNOR2

.subckt MUX2 A B S Y VDD VSS
M0 sn S VSS VSS nch w=0.36u l=0.06u
M1 sn S VDD VDD pch w=0.72u l=0.06u
M2 left A n1 VSS nch w=0.36u l=0.06u
M3 left A VDD VDD pch w=0.72u l=0.06u
M4 n1 sn VSS VSS nch w=0.36u l=0.06u
M5 left sn VDD VDD pch w=0.72u l=0.06u
M6 right B n2 VSS nch w=0.36u l=0.06u
M7 right B VDD VDD pch w=0.72u l=0.06u
M8 n2 S VSS VSS nch w=0.36u l=0.06u
M9 right S VDD VDD pch w=0.72u l=0.06u
M10 Y left n3 VSS nch w=0.36u l=0.06u
M11 Y left VDD VDD pch w=0.72u l=0.06u
M12 n3 right VSS VSS nch w=0.36u l=0.06u
M13 Y right VDD VDD pch w=0.72u l=0.06u
.ends MUX2

.subckt DFF D CLK Q VDD VSS
M0 ckb CLK VSS VSS nch w=0.36u l=0.06u
M1 ckb CLK VDD VDD pch w=0.72u l=0.06u
M2 n1 D VSS VSS nch w=0.36u l=0.06u
M3 n1 D VDD VDD pch w=0.72u l=0.06u
M4 n2 D n5 VSS nch w=0.36u l=0.06u
M5 n2 D VDD VDD pch w=0.72u l=0.06u
M6 n5 ckb VSS VSS nch w=0.36u l=0.06u
M7 n2 ckb VDD VDD pch w=0.72u l=0.06u
M8 n3 n1 n6 VSS nch w=0.36u l=0.06u
M9 n3 n1 VDD VDD pch w=0.72u l=0.06u
M10 n6 ckb VSS VSS nch w=0.36u l=0.06u
M11 n3 ckb VDD VDD pch w=0.72u l=0.06u
M12 master n2 n7 VSS nch w=0.36u l=0.06u
M13 master n2 VDD VDD pch w=0.72u l=0.06u
M14 n7 n4 VSS VSS nch w=0.36u l=0.06u
M15 master n4 VDD VDD pch w=0.72u l=0.06u
M16 n4 n3 n8 VSS nch w=0.36u l=0.06u
M17 n4 n3 VDD VDD pch w=0.72u l=0.06u
M18 n8 master VSS VSS nch w=0.36u l=0.06u
M19 n4 master VDD VDD pch w=0.72u l=0.06u
M20 n9 master VSS VSS nch w=0.36u l=0.06u
M21 n9 master VDD VDD pch w=0.72u l=0.06u
M22 n10 master n13 VSS nch w=0.36u l=0.06u
M23 n10 master VDD VDD pch w=0.72u l=0.06u
M24 n13 CLK VSS VSS nch w=0.36u l=0.06u
M25 n10 CLK VDD VDD pch w=0.72u l=0.06u
M26 n11 n9 n14 VSS nch w=0.36u l=0.06u
M27 n11 n9 VDD VDD pch w=0.72u l=0.06u
M28 n14 CLK VSS VSS nch w=0.36u l=0.06u
M29 n11 CLK VDD VDD pch w=0.72u l=0.06u
M30 Q n10 n15 VSS nch w=0.36u l=0.06u
M31 Q n10 VDD VDD pch w=0.72u l=0.06u
M32 n15 n12 VSS VSS nch w=0.36u l=0.06u
M33 Q n12 VDD VDD pch w=0.72u l=0.06u
M34 n12 n11 n16 VSS nch w=0.36u l=0.06u
M35 n12 n11 VDD VDD pch w=0.72u l=0.06u
M36 n16 Q VSS VSS nch w=0.36u l=0.06u
M37 n12 Q VDD VDD pch w=0.72u l=0.06u
.ends DFF

.subckt DFFR D CLK RESET_B Q VDD VSS
M0 ckb CLK VSS VSS nch w=0.36u l=0.06u
M1 ckb CLK VDD VDD pch w=0.72u l=0.06u
M2 n1 D VSS VSS nch w=0.36u l=0.06u
M3 n1 D VDD VDD pch w=0.72u l=0.06u
M4 n2 D n5 VSS nch w=0.36u l=0.06u
M5 n2 D VDD VDD pch w=0.72u l=0.06u
M6 n5 ckb n6 VSS nch w=0.36u l=0.06u
M7 n2 ckb VDD VDD pch w=0.72u l=0.06u
M8 n6 RESET_B VSS VSS nch w=0.36u l=0.06u
M9 n2 RESET_B VDD VDD pch w=0.72u l=0.06u
M10 n3 n1 n7 VSS nch w=0.36u l=0.06u
M11 n3 n1 VDD VDD pch w=0.72u l=0.06u
M12 n7 ckb VSS VSS nch w=0.36u l=0.06u
M13 n3 ckb VDD VDD pch w=0.72u l=0.06u
M14 master n2 n8 VSS nch w=0.36u l=0.06u
M15 master n2 VDD VDD pch w=0.72u l=0.06u
M16 n8 n4 VSS VSS nch w=0.36u l=0.06u
M17 master n4 VDD VDD pch w=0.72u l=0.06u
M18 n4 n3 n9 VSS nch w=0.36u l=0.06u
M19 n4 n3 VDD VDD pch w=0.72u l=0.06u
M20 n9 master n10 VSS nch w=0.36u l=0.06u
M21 n4 master VDD VDD pch w=0.72u l=0.06u
M22 n10 RESET_B VSS VSS nch w=0.36u l=0.06u
M23 n4 RESET_B VDD VDD pch w=0.72u l=0.06u
M24 n11 master VSS VSS nch w=0.36u l=0.06u
M25 n11 master VDD VDD pch w=0.72u l=0.06u
M26 n12 master n15 VSS nch w=0.36u l=0.06u
M27 n12 master VDD VDD pch w=0.72u l=0.06u
M28 n15 CLK n16 VSS nch w=0.36u l=0.06u
M29 n12 CLK VDD VDD pch w=0.72u l=0.06u
M30 n16 RESET_B VSS VSS nch w=0.36u l=0.06u
M31 n12 RESET_B VDD VDD pch w=0.72u l=0.06u
M32 n13 n11 n17 VSS nch w=0.36u l=0.06u
M33 n13 n11 VDD VDD pch w=0.72u l=0.06u
M34 n17 CLK VSS VSS nch w=0.36u l=0.06u
M35 n13 CLK VDD VDD pch w=0.72u l=0.06u
M36 Q n12 n18 VSS nch w=0.36u l=0.06u
M37 Q n12 VDD VDD pch w=0.72u l=0.06u
M38 n18 n14 VSS VSS nch w=0.36u l=0.06u
M39 Q n14 VDD VDD pch w=0.72u l=0.06u
M40 n14 n13 n19 VSS nch w=0.36u l=0.06u
M41 n14 n13 VDD VDD pch w=0.72u l=0.06u
M42 n19 Q n20 VSS nch w=0.36u l=0.06u
M43 n14 Q VDD VDD pch w=0.72u l=0.06u
M44 n20 RESET_B VSS VSS nch w=0.36u l=0.06u
M45 n14 RESET_B VDD VDD pch w=0.72u l=0.06u
.ends DFFR

.subckt DLATCH D GATE Q VDD VSS
M0 n1 D VSS VSS nch w=0.36u l=0.06u
M1 n1 D VDD VDD pch w=0.72u l=0.06u
M2 n2 D n5 VSS nch w=0.36u l=0.06u
M3 n2 D VDD VDD pch w=0.72u l=0.06u
M4 n5 GATE VSS VSS nch w=0.36u l=0.06u
M5 n2 GATE VDD VDD pch w=0.72u l=0.06u
M6 n3 n1 n6 VSS nch w=0.36u l=0.06u
M7 n3 n1 VDD VDD pch w=0.72u l=0.06u
M8 n6 GATE VSS VSS nch w=0.36u l=0.06u
M9 n3 GATE VDD VDD pch w=0.72u l=0.06u
M10 Q n2 n7 VSS nch w=0.36u l=0.06u
M11 Q n2 VDD VDD pch w=0.72u l=0.06u
M12 n7 n4 VSS VSS nch w=0.36u l=0.06u
M13 Q n4 VDD VDD pch w=0.72u l=0.06u
M14 n4 n3 n8 VSS nch w=0.36u l=0.06u
M15 n4 n3 VDD VDD pch w=0.72u l=0.06u
M16 n8 Q VSS VSS nch w=0.36u l=0.06u
M17 n4 Q VDD VDD pch w=0.72u l=0.06u
.ends DLATCH

.subckt TIEHI Y VDD VSS
M0 Y VSS VSS VSS nch w=0.36u l=0.06u
M1 Y VSS VDD VDD pch w=0.72u l=0.06u
.ends TIEHI

.subckt TIELO Y VDD VSS
M0 Y VDD VSS VSS nch w=0.36u l=0.06u
M1 Y VDD VDD VDD pch w=0.72u l=0.06u
.ends TIELO

.subckt TAP VDD VSS
.ends TAP

.subckt FILL VDD VSS
.ends FILL
