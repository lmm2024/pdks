* PlainAnalog pa-verify pex (2.5D, mode=rc) extracted from io_suite
.subckt io_suite_pex VSS n_pex_1 n_pex_2 n_pex_3 n_pex_4 n_pex_5
R_pex_n_pex_1 n_pex_1 n_pex_1__pex_int 8.528
R_pex_n_pex_2 n_pex_2 n_pex_2__pex_int 8.528
R_pex_n_pex_3 n_pex_3 n_pex_3__pex_int 22.135
R_pex_n_pex_4 n_pex_4 n_pex_4__pex_int 22.135
R_pex_n_pex_5 n_pex_5 n_pex_5__pex_int 20.206
C_pex_gnd_n_pex_1_a n_pex_1 VSS 1.50728f
C_pex_gnd_n_pex_1_b n_pex_1__pex_int VSS 1.50728f
C_pex_gnd_n_pex_2_a n_pex_2 VSS 1.50728f
C_pex_gnd_n_pex_2_b n_pex_2__pex_int VSS 1.50728f
C_pex_gnd_n_pex_3_a n_pex_3 VSS 0.0205305f
C_pex_gnd_n_pex_3_b n_pex_3__pex_int VSS 0.0205305f
C_pex_gnd_n_pex_4_a n_pex_4 VSS 0.0205305f
C_pex_gnd_n_pex_4_b n_pex_4__pex_int VSS 0.0205305f
C_pex_gnd_n_pex_5_a n_pex_5 VSS 0.0575908f
C_pex_gnd_n_pex_5_b n_pex_5__pex_int VSS 0.0575908f
C_pex_lat_n_pex_1_n_pex_2 n_pex_1 n_pex_2 0.013272f
C_pex_lat_n_pex_1_n_pex_3 n_pex_1 n_pex_3 0.000836471f
C_pex_lat_n_pex_1_n_pex_4 n_pex_1 n_pex_4 0.000836471f
C_pex_lat_n_pex_2_n_pex_4 n_pex_2 n_pex_4 0.000445187f
C_pex_lat_n_pex_3_n_pex_4 n_pex_3 n_pex_4 0.000461189f
.ends io_suite_pex
