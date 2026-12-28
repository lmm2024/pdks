# Parameter routines extracted from open_pdks. See ORIGIN.md for license and revision.
namespace eval units {}
namespace eval sky130 {
    namespace path {::tcl::mathop ::tcl::mathfunc}

    set ruleset [dict create]

    # Process DRC rules

    dict set ruleset poly_surround    0.08      ;# Poly surrounds contact
    dict set ruleset diff_surround    0.06      ;# Diffusion surrounds contact
    dict set ruleset gate_to_diffcont 0.145     ;# Gate to diffusion contact center
    dict set ruleset gate_to_polycont 0.275     ;# Gate to poly contact center
    dict set ruleset gate_extension   0.13      ;# Poly extension beyond gate
    dict set ruleset diff_extension   0.29      ;# Diffusion extension beyond gate
    dict set ruleset contact_size     0.17      ;# Minimum contact size
    dict set ruleset via_size         0.17      ;# Minimum via size
    dict set ruleset metal_surround   0.08      ;# Local interconnect overlaps contact
    dict set ruleset sub_surround     0.18      ;# Sub/well surrounds diffusion
    dict set ruleset diff_spacing     0.28      ;# Diffusion spacing rule
    dict set ruleset poly_spacing     0.21      ;# Poly spacing rule
    dict set ruleset diff_poly_space  0.075     ;# Diffusion to poly spacing rule
    dict set ruleset diff_gate_space  0.20      ;# Diffusion to gate poly spacing rule
    dict set ruleset metal_spacing    0.23      ;# Local interconnect spacing rule
    dict set ruleset mmetal_spacing   0.14      ;# Metal spacing rule (above local interconnect)
    dict set ruleset res_to_cont      0.20      ;# resistor to contact center
    dict set ruleset res_diff_spacing 0.20      ;# resistor to guard ring
}

proc sky130::sky130_fd_pr__cap_mim_m3_1_defaults {} {
    return {w 2.00 l 2.00 val 8.0 carea 2.00 cperi 0.19 class capacitor \
        nx 1 ny 1 dummy 0 square 0 lmin 2.00 wmin 2.00 \
        lmax 30.0 wmax 30.0 dc 0 bconnect 1 tconnect 1 \
        ccov 100 stack 1 doports 1}
}

proc sky130::sky130_fd_pr__cap_mim_m3_2_defaults {} {
    return {w 2.00 l 2.00 val 8.0 carea 2.00 cperi 0.19 class capacitor \
        nx 1 ny 1 dummy 0 square 0 lmin 2.00 wmin 2.00 \
        lmax 30.0 wmax 30.0 dc 0 bconnect 1 tconnect 1 \
        ccov 100 doports 1}
}

proc sky130::cap_recalc {field parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }
    switch  $field {
    val { puts stdout "value changed" }
    w   { puts stdout "width changed" }
    l   { puts stdout "length changed" }
    }
    dict set parameters val $val
    dict set parameters w $w
    dict set parameters l $l
}

proc sky130::compute_ctot {parameters} {
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }
    set val [units::spice2float $val]
    set val [units::3digitpastdecimal $val]

    # Compute total capacitance (and convert fF to pF)
    catch {set units::ctot_val [expr (0.001 * $val * $nx * $ny)]}
}

proc sky130::cap_check {parameters} {
    # In case wmax and/or lmax are undefined
    set lmax 0
    set wmax 0
    set ccov 100

    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    # Normalize distance units to microns
    set l [units::spice2float $l]
    set l [units::3digitpastdecimal $l]
    set w [units::spice2float $w]
    set w [units::3digitpastdecimal $w]

    set val   [units::spice2float $val]
    set carea [units::spice2float $carea]
    set cperi [units::spice2float $cperi]
    set dc    [units::spice2float $dc]

    if {$square == 1} {
        # Calculate L and W from value
    set a $carea
    set b [expr $cperi * 4]
    set c [expr -4 * $dc - $val]
    set l [expr ((-$b + sqrt($b * $b - (4 * $a * $c))) / (2 * $a))]
    dict set parameters l [units::float2spice $l]
    set w $l
    dict set parameters w [units::float2spice $w]
    } elseif {$l == 0} {
        # Calculate L from W and value
    set l [expr (($val + 4 * $dc - 2 * $w * $cperi) / ($w * $carea + 2 * $cperi))]
    dict set parameters l [units::float2spice $l]
    } elseif {$w == 0} {
        # Calculate W from L and value
    set w [expr (($val + 4 * $dc - 2 * $l * $cperi) / ($l * $carea + 2 * $cperi))]
    dict set parameters w [units::float2spice $w]
    }
    if {$w < $wmin} {
    puts stderr "Capacitor width must be >= $wmin"
    dict set parameters w $wmin
    set w $wmin
    }
    if {$l < $lmin} {
    puts stderr "Capacitor length must be >= $lmin"
    dict set parameters l $lmin
    set l $lmin
    }
    if {($wmax > 0) && ($w > $wmax)} {
    puts stderr "Capacitor width must be <= $wmax"
    dict set parameters w $wmax
    set w $wmax
    }
    if {($lmax > 0) && ($l > $lmax)} {
    puts stderr "Capacitor length must be <= $lmax"
    dict set parameters l $lmax
    set l $lmax
    }
    if {[catch {expr abs($ccov)}]} {
    puts stderr "Capacitor contact coverage must be numeric!"
        dict set parameters ccov 100
    } elseif {[expr abs($ccov)] > 100} {
    puts stderr "Capaitor contact coverage can't be more than 100%"
        dict set parameters ccov 100
    }

    # Calculate value from L and W
    set cval [expr ($l * $w * $carea + 2 * ($l + $w) * $cperi - 4 * $dc)]
    dict set parameters val [units::float2spice $cval]
    sky130::compute_ctot $parameters

    return $parameters
}

proc sky130::sky130_fd_pr__cap_mim_m3_1_check {parameters} {
    return [sky130::cap_check $parameters]
}

proc sky130::sky130_fd_pr__cap_mim_m3_2_check {parameters} {
    return [sky130::cap_check $parameters]
}

proc sky130::diode_recalc {field parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }
    switch  $field {
    area { puts stdout "area changed" }
    peri { puts stdout "perimeter changed" }
    w   { puts stdout "width changed" }
    l   { puts stdout "length changed" }
    }
    dict set parameters area $area
    dict set parameters peri $peri
    dict set parameters w $w
    dict set parameters l $l
}

proc sky130::compute_aptot {parameters} {
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }
    set area [units::spice2float $area]
    set area [units::3digitpastdecimal $area]
    set peri [units::spice2float $peri]
    set peri [units::3digitpastdecimal $peri]

    # Compute total area
    catch {set units::atot_val [expr ($area * $nx * $ny)]}
    # Compute total perimeter
    catch {set units::ptot_val [expr ($peri * $nx * $ny)]}
}

proc sky130::diode_check {parameters} {

    set guard 0
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    # Normalize distance units to microns
    set l [units::spice2float $l]
    set l [units::3digitpastdecimal $l]
    set w [units::spice2float $w]
    set w [units::3digitpastdecimal $w]

    set area [units::spice2float $area]
    set area [units::3digitpastdecimal $area]
    set peri [units::spice2float $peri]
    set peri [units::3digitpastdecimal $peri]

    if {$l == 0} {
        # Calculate L from W and area
    set l [expr ($area / $w)]
    dict set parameters l [units::float2spice $l]
    } elseif {$w == 0} {
        # Calculate W from L and area
    set w [expr ($area / $l)]
    dict set parameters w [units::float2spice $w]
    }
    if {$w < $wmin} {
    puts stderr "Diode width must be >= $wmin"
    dict set parameters w $wmin
    }
    if {$l < $lmin} {
    puts stderr "Diode length must be >= $lmin"
    dict set parameters l $lmin
    }

    # Check via coverage for syntax
    if {$guard == 1} {
        if {[catch {expr abs($viagb)}]} {
        puts stderr "Guard ring bottom via coverage must be numeric!"
            dict set parameters viagb 0
        } elseif {[expr abs($viagb)] > 100} {
        puts stderr "Guard ring bottom via coverage can't be more than 100%"
            dict set parameters viagb 100
        }
        if {[catch {expr abs($viagt)}]} {
        puts stderr "Guard ring top via coverage must be numeric!"
            dict set parameters viagt 0
    } elseif {[expr abs($viagt)] > 100} {
        puts stderr "Guard ring top via coverage can't be more than 100%"
            dict set parameters viagt 100
    }
    if {[catch {expr abs($viagr)}]} {
        puts stderr "Guard ring right via coverage must be numeric!"
            dict set parameters viagr 0
    } elseif {[expr abs($viagr)] > 100} {
        puts stderr "Guard ring right via coverage can't be more than 100%"
            dict set parameters viagr 100
    }
        if {[catch {expr abs($viagl)}]} {
        puts stderr "Guard ring left via coverage must be numeric!"
            dict set parameters viagl 0
    } elseif {[expr abs($viagl)] > 100} {
       puts stderr "Guard ring left via coverage can't be more than 100%"
           dict set parameters viagl 100
    }
    }

    # Calculate area and perimeter from L and W
    set area [expr ($l * $w)]
    dict set parameters area [units::float2spice $area]
    set peri [expr (2 * ($l + $w))]
    dict set parameters peri [units::float2spice $peri]
    sky130::compute_aptot $parameters

    return $parameters
}

proc sky130::sky130_fd_pr__diode_pw2nd_05v5_defaults {} {
    return {w 0.45 l 0.45 area 0.2025 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 doverlap 0 \
    compatible {sky130_fd_pr__diode_pw2nd_05v5 sky130_fd_pr__diode_pw2nd_05v5_lvt \
    sky130_fd_pr__diode_pw2nd_05v5_nvt sky130_fd_pr__diode_pw2nd_11v0} \
    full_metal 1 vias 1 viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__diode_pw2nd_05v5_lvt_defaults {} {
    return {w 0.45 l 0.45 area 0.2025 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 doverlap 0 \
    compatible {sky130_fd_pr__diode_pw2nd_05v5 sky130_fd_pr__diode_pw2nd_05v5_lvt \
    sky130_fd_pr__diode_pw2nd_05v5_nvt sky130_fd_pr__diode_pw2nd_11v0} \
    full_metal 1 vias 1 viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__diode_pw2nd_05v5_nvt_defaults {} {
    return {w 0.45 l 0.45 area 0.2024 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 doverlap 0 \
    compatible {sky130_fd_pr__diode_pw2nd_05v5 sky130_fd_pr__diode_pw2nd_05v5_lvt \
    sky130_fd_pr__diode_pw2nd_05v5_nvt sky130_fd_pr__diode_pw2nd_11v0} \
    full_metal 1 vias 1 viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__diode_pw2nd_11v0_defaults {} {
    return {w 0.45 l 0.45 area 0.2024 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 doverlap 0 \
    compatible {sky130_fd_pr__diode_pw2nd_05v5 sky130_fd_pr__diode_pw2nd_05v5_lvt \
    sky130_fd_pr__diode_pw2nd_05v5_nvt sky130_fd_pr__diode_pw2nd_11v0} \
    full_metal 1 vias 1 viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__photodiode_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 xstep 8.0 ystep 8.0 class diode}
}

proc sky130::sky130_fd_pr__diode_pd2nw_05v5_defaults {} {
    return {w 0.45 l 0.45 area 0.2025 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 \
    glc 1 grc 1 gtc 1 gbc 1 doverlap 0 \
    compatible {sky130_fd_pr__diode_pd2nw_05v5 sky130_fd_pr__diode_pd2nw_05v5_lvt \
    sky130_fd_pr__diode_pd2nw_05v5_hvt sky130_fd_pr__diode_pd2nw_11v0} \
    full_metal 1 vias 1 viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__diode_pd2nw_05v5_lvt_defaults {} {
    return {w 0.45 l 0.45 area 0.2025 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 \
    glc 1 grc 1 gtc 1 gbc 1 doverlap 0 \
    compatible {sky130_fd_pr__diode_pd2nw_05v5 sky130_fd_pr__diode_pd2nw_05v5_lvt \
    sky130_fd_pr__diode_pd2nw_05v5_hvt sky130_fd_pr__diode_pd2nw_11v0} \
    full_metal 1 vias 1 viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__diode_pd2nw_05v5_hvt_defaults {} {
    return {w 0.45 l 0.45 area 0.2025 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 \
    glc 1 grc 1 gtc 1 gbc 1 doverlap 0 \
    compatible {sky130_fd_pr__diode_pd2nw_05v5 sky130_fd_pr__diode_pd2nw_05v5_lvt \
    sky130_fd_pr__diode_pd2nw_05v5_hvt sky130_fd_pr__diode_pd2nw_11v0} \
    full_metal 1 vias 1 viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__diode_pd2nw_11v0_defaults {} {
    return {w 0.45 l 0.45 area 0.2024 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 \
    glc 1 grc 1 gtc 1 gbc 1 doverlap 0 \
    compatible {sky130_fd_pr__diode_pd2nw_05v5 sky130_fd_pr__diode_pd2nw_05v5_lvt \
    sky130_fd_pr__diode_pd2nw_05v5_hvt sky130_fd_pr__diode_pd2nw_11v0} \
    full_metal 1 vias 1 viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__diode_pw2nd_05v5_check {parameters} {
    sky130::diode_check $parameters
}

proc sky130::sky130_fd_pr__diode_pw2nd_05v5_lvt_check {parameters} {
    sky130::diode_check $parameters
}

proc sky130::sky130_fd_pr__diode_pw2nd_05v5_nvt_check {parameters} {
    sky130::diode_check $parameters
}

proc sky130::sky130_fd_pr__diode_pw2nd_11v0_check {parameters} {
    sky130::diode_check $parameters
}

proc sky130::sky130_fd_pr__photodiode_check {parameters} {
    sky130::fixed_check $parameters
}

proc sky130::sky130_fd_pr__diode_pd2nw_05v5_check {parameters} {
    sky130::diode_check $parameters
}

proc sky130::sky130_fd_pr__diode_pd2nw_05v5_lvt_check {parameters} {
    sky130::diode_check $parameters
}

proc sky130::sky130_fd_pr__diode_pd2nw_05v5_hvt_check {parameters} {
    sky130::diode_check $parameters
}

proc sky130::sky130_fd_pr__diode_pd2nw_11v0_check {parameters} {
    sky130::diode_check $parameters
}

proc sky130::sky130_fd_pr__pfet_01v8_defaults {} {
    return {w 0.42 l 0.15 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.15 wmin 0.42 \
        class mosfet compatible {sky130_fd_pr__pfet_01v8 \
        sky130_fd_pr__pfet_01v8_lvt sky130_fd_pr__pfet_01v8_hvt \
        sky130_fd_pr__pfet_g5v0d10v5} full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_pr__pfet_01v8_lvt_defaults {} {
    return {w 0.42 l 0.35 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.35 wmin 0.42 \
        class mosfet compatible {sky130_fd_pr__pfet_01v8 \
        sky130_fd_pr__pfet_01v8_lvt sky130_fd_pr__pfet_01v8_hvt \
        sky130_fd_pr__pfet_g5v0d10v5} full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_pr__pfet_01v8_hvt_defaults {} {
    return {w 0.42 l 0.15 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.15 wmin 0.42 \
        class mosfet compatible {sky130_fd_pr__pfet_01v8 \
        sky130_fd_pr__pfet_01v8_lvt sky130_fd_pr__pfet_01v8_hvt \
        sky130_fd_pr__pfet_g5v0d10v5} full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_pr__pfet_g5v0d10v5_defaults {} {
    return {w 0.42 l 0.50 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.50 wmin 0.42 \
        class mosfet compatible {sky130_fd_pr__pfet_01v8 \
        sky130_fd_pr__pfet_01v8_lvt sky130_fd_pr__pfet_01v8_hvt \
        sky130_fd_pr__pfet_g5v0d10v5} full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_pr__pfet_g5v0d16v0_defaults {} {
    return {w 5.00 l 1.050 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 0 lmin 1.050 wmin 5.00 \
        class mosfet full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_pr__nfet_01v8_defaults {} {
    return {w 0.420 l 0.150 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.15 wmin 0.42 \
        class mosfet \
        compatible {sky130_fd_pr__nfet_01v8 sky130_fd_pr__nfet_01v8_lvt \
        sky130_fd_bs_flash__special_sonosfet_star \
        sky130_fd_pr__nfet_g5v0d10v5 sky130_fd_pr__nfet_05v0_nvt \
        sky130_fd_pr__nfet_03v3_nvt} full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_pr__nfet_01v8_lvt_defaults {} {
    return {w 0.420 l 0.150 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.15 wmin 0.42 \
        class mosfet \
        compatible {sky130_fd_pr__nfet_01v8 sky130_fd_pr__nfet_01v8_lvt \
        sky130_fd_bs_flash__special_sonosfet_star \
        sky130_fd_pr__nfet_g5v0d10v5 sky130_fd_pr__nfet_05v0_nvt \
        sky130_fd_pr__nfet_03v3_nvt} full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_bs_flash__special_sonosfet_star_defaults {} {
    return {w 0.420 l 0.150 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.15 wmin 0.42 \
        class mosfet \
        compatible {sky130_fd_pr__nfet_01v8 sky130_fd_pr__nfet_01v8_lvt \
        sky130_fd_bs_flash__special_sonosfet_star \
        sky130_fd_pr__nfet_g5v0d10v5 sky130_fd_pr__nfet_05v0_nvt \
        sky130_fd_pr__nfet_03v3_nvt} full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_pr__nfet_g5v0d10v5_defaults {} {
    return {w 0.42 l 0.50 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.50 wmin 0.42 \
        class mosfet \
        compatible {sky130_fd_pr__nfet_01v8 sky130_fd_pr__nfet_01v8_lvt \
        sky130_fd_bs_flash__special_sonosfet_star \
        sky130_fd_pr__nfet_g5v0d10v5 sky130_fd_pr__nfet_05v0_nvt \
        sky130_fd_pr__nfet_03v3_nvt} full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_pr__nfet_05v0_nvt_defaults {} {
    return {w 0.42 l 0.90 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.90 wmin 0.42 \
        class mosfet \
        compatible {sky130_fd_pr__nfet_01v8 sky130_fd_pr__nfet_01v8_lvt \
        sky130_fd_bs_flash__special_sonosfet_star \
        sky130_fd_pr__nfet_g5v0d10v5 sky130_fd_pr__nfet_05v0_nvt \
        sky130_fd_pr__nfet_03v3_nvt} full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_pr__nfet_03v3_nvt_defaults {} {
    return {w 0.42 l 0.50 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.50 wmin 0.42 \
        class mosfet \
        compatible {sky130_fd_pr__nfet_01v8 sky130_fd_pr__nfet_01v8_lvt \
        sky130_fd_bs_flash__special_sonosfet_star \
        sky130_fd_pr__nfet_g5v0d10v5 sky130_fd_pr__nfet_05v0_nvt \
        sky130_fd_pr__nfet_03v3_nvt} full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_pr__nfet_g5v0d16v0_defaults {} {
    return {w 5.00 l 1.055 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 0 lmin 1.050 wmin 5.00 \
        full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1}
}

proc sky130::sky130_fd_pr__cap_var_lvt_defaults {} {
    return {w 1.0 l 0.18 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.18 wmin 1.0 \
        class mosfet compatible {sky130_fd_pr__cap_var_lvt \
        sky130_fd_pr__cap_var_hvt sky130_fd_pr__cap_var} \
        full_metal 1 viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 gshield 1}
}

proc sky130::sky130_fd_pr__cap_var_hvt_defaults {} {
    return {w 1.0 l 0.18 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.18 wmin 1.0 \
        class mosfet compatible {sky130_fd_pr__cap_var_lvt \
        sky130_fd_pr__cap_var_hvt sky130_fd_pr__cap_var} \
        full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 gshield 1}
}

proc sky130::sky130_fd_pr__cap_var_defaults {} {
    return {w 1.0 l 0.50 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.50 wmin 1.0 \
        class mosfet compatible {sky130_fd_pr__cap_var_lvt \
        sky130_fd_pr__cap_var_hvt sky130_fd_pr__cap_var} \
        full_metal 1 conn_gates 0 \
        viasrc 100 viadrn 100 viagate 100 \
        viagb 0 viagr 0 viagl 0 viagt 0 gshield 1}
}

proc sky130::mos_check {device parameters} {

    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    # Normalize distance units to microns
    set l [units::spice2float $l]
    set l [units::3digitpastdecimal $l]
    set w [units::spice2float $w]
    set w [units::3digitpastdecimal $w]

    # nf, m must be integer
    if {![string is int $nf]} {
    puts stderr "NF must be an integer!"
        dict set parameters nf 1
    }
    if {![string is int $m]} {
    puts stderr "M must be an integer!"
        dict set parameters m 1
    }
    # diffcov, polycov must be numeric
    if {[catch {expr abs($diffcov)}]} {
    puts stderr "diffcov must be numeric!"
    set diffcov 100
    dict set parameters diffcov $diffcov
    }
    if {[catch {expr abs($polycov)}]} {
    puts stderr "polycov must be numeric!"
    set polycov 100
    dict set parameters polycov $polycov
    }

    if {$l < $lmin} {
    puts stderr "Mos length must be >= $lmin um"
        dict set parameters l $lmin
    }
    if {$w < $wmin} {
    puts stderr "Mos width must be >= $wmin um"
        dict set parameters w $wmin
    }
    if {$nf < 1} {
    puts stderr "NF must be >= 1"
        dict set parameters nf 1
    }
    if {$m < 1} {
    puts stderr "M must be >= 1"
        dict set parameters m 1
    }
    if {$diffcov < 20 } {
    puts stderr "Diffusion contact coverage must be at least 20%"
        dict set parameters diffcov 20
    } elseif {$diffcov > 100 } {
    puts stderr "Diffusion contact coverage can't be more than 100%"
        dict set parameters diffcov 100
    }
    if {$polycov < 20 } {
    puts stderr "Poly contact coverage must be at least 20%"
        dict set parameters polycov 20
    } elseif {$polycov > 100 } {
    puts stderr "Poly contact coverage can't be more than 100%"
        dict set parameters polycov 100
    }

    if {[catch {expr abs($viasrc)}]} {
    puts stderr "Source via coverage must be numeric!"
        dict set parameters viasrc 100
    } elseif {[expr abs($viasrc)] > 100} {
    puts stderr "Source via coverage can't be more than 100%"
        dict set parameters viasrc 100
    }
    if {[catch {expr abs($viadrn)}]} {
    puts stderr "Drain via coverage must be numeric!"
        dict set parameters viadrn 100
    } elseif {[expr abs($viadrn)] > 100} {
    puts stderr "Drain via coverage can't be more than 100%"
        dict set parameters viadrn 100
    }
    if {[catch {expr abs($viagate)}]} {
    puts stderr "Gate via coverage must be numeric!"
        dict set parameters viagate 100
    } elseif {[expr abs($viagate)] > 100} {
    puts stderr "Gate via coverage can't be more than 100%"
        dict set parameters viagate 100
    }
    if {[catch {expr abs($viagb)}]} {
    puts stderr "Guard ring bottom via coverage must be numeric!"
        dict set parameters viagb 0
    } elseif {[expr abs($viagb)] > 100} {
    puts stderr "Guard ring bottom via coverage can't be more than 100%"
        dict set parameters viagb 100
    }
    if {[catch {expr abs($viagt)}]} {
    puts stderr "Guard ring top via coverage must be numeric!"
        dict set parameters viagt 0
    } elseif {[expr abs($viagt)] > 100} {
    puts stderr "Guard ring top via coverage can't be more than 100%"
        dict set parameters viagt 100
    }
    if {[catch {expr abs($viagr)}]} {
    puts stderr "Guard ring right via coverage must be numeric!"
        dict set parameters viagr 0
    } elseif {[expr abs($viagr)] > 100} {
    puts stderr "Guard ring right via coverage can't be more than 100%"
        dict set parameters viagr 100
    }
    if {[catch {expr abs($viagl)}]} {
    puts stderr "Guard ring left via coverage must be numeric!"
        dict set parameters viagl 0
    } elseif {[expr abs($viagl)] > 100} {
    puts stderr "Guard ring left via coverage can't be more than 100%"
        dict set parameters viagl 100
    }

    # Values must satisfy diffusion-to-tap spacing of 15um.
    # Therefore the maximum of guard ring width or height cannot exceed 30um.
    # This requires detailed knowledge of the layout, so can only be estimated
    # here.  Since the estimate may be off, do not enforce the rule but just
    # generate a warning.

    # "clearance" is an estimation of the amount of space taken up by the
    # gate or source/drain contacts.
    set clearance 1.0

    set origm $m
    set orignf $nf
    while true {
       set yext [expr ($w + $clearance) * $m + $clearance]
       set xext [expr ($l + $clearance) * $nf + $clearance]
       if {[expr min($xext, $yext)] > 30.0} {
          if {$yext > 30.0 && $m > 1} {
         incr m -1
      } elseif {$xext > 30.0 && $nf > 1} {
         incr nf -1
      } elseif {$yext > 30.0} {
         set w 29
         puts -nonewline stderr "Transistor width must be < 29 um"
         puts stderr " to avoid tap spacing violation."
         dict set parameters w $w
      } elseif {$xext > 30.0} {
         set l 29
         puts -nonewline stderr "Transistor length must be < 29 um"
         puts stderr " to avoid tap spacing violation."
         dict set parameters l $l
      }
       } else {
      break
       }
    }
    if {$m != $origm} {
       puts stderr "Warning: M may need to be reduced to prevent tap distance violation"
       # dict set parameters m $m
    }
    if {$nf != $orignf} {
       puts stderr "Warning: Fingers may need to be reduced to prevent tap distance violation"
       # dict set parameters nf $nf
    }

    # Used by varactor only
    if {$device == "sky130_fd_pr__cap_var"} {
        catch {set units::minfo_val "Warning:  No model exists for this device!"}
    } else {
        catch {set units::minfo_val ""}
    }

    return $parameters
}

proc sky130::sky130_fd_pr__nfet_01v8_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__nfet_01v8 $parameters]
}

proc sky130::sky130_fd_pr__nfet_01v8_lvt_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__nfet_01v8_lvt $parameters]
}

proc sky130::sky130_fd_bs_flash__special_sonosfet_star_check {parameters} {
   return [sky130::mos_check sky130_fd_bs_flash__special_sonosfet_star $parameters]
}

proc sky130::sky130_fd_pr__nfet_g5v0d10v5_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__nfet_g5v0d10v5 $parameters]
}

proc sky130::sky130_fd_pr__nfet_g5v0d16v0_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__nfet_g5v0d16v0 $parameters]
}

proc sky130::sky130_fd_pr__nfet_05v0_nvt_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__nfet_05v0_nvt $parameters]
}

proc sky130::sky130_fd_pr__nfet_03v3_nvt_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__nfet_03v3_nvt $parameters]
}

proc sky130::sky130_fd_pr__pfet_01v8_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__pfet_01v8 $parameters]
}

proc sky130::sky130_fd_pr__pfet_01v8_lvt_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__pfet_01v8_lvt $parameters]
}

proc sky130::sky130_fd_pr__pfet_01v8_hvt_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__pfet_01v8_hvt $parameters]
}

proc sky130::sky130_fd_pr__pfet_g5v0d10v5_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__pfet_g5v0d10v5 $parameters]
}

proc sky130::sky130_fd_pr__pfet_g5v0d16v0_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__pfet_g5v0d16v0 $parameters]
}

proc sky130::sky130_fd_pr__cap_var_lvt_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__cap_var_lvt $parameters]
}

proc sky130::sky130_fd_pr__cap_var_hvt_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__cap_var_hvt $parameters]
}

proc sky130::sky130_fd_pr__cap_var_check {parameters} {
   return [sky130::mos_check sky130_fd_pr__cap_var $parameters]
}

proc sky130::sky130_fd_pr__npn_05v5_W1p00L1p00_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 7.03 ystep 7.03 class bjt}
}

proc sky130::sky130_fd_pr__npn_05v5_W1p00L2p00_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 7.03 ystep 8.03 class bjt}
}

proc sky130::sky130_fd_pr__pnp_05v5_W0p68L0p68_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 3.72 ystep 3.72 class bjt}
}

proc sky130::sky130_fd_pr__pnp_05v5_W3p40L3p40_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 6.44 ystep 6.44 class bjt}
}

proc sky130::sky130_fd_pr__npn_11v0_W1p00L1p00_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 7.03 ystep 7.03 class bjt}
}

proc sky130::sky130_fd_pr__rf_test_coil1_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 258 ystep 258 class inductor}
}

proc sky130::sky130_fd_pr__rf_test_coil2_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 290 ystep 404 class inductor}
}

proc sky130::sky130_fd_pr__rf_test_coil3_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 290 ystep 404 class inductor}
}

proc sky130::sky130_fd_pr__cap_vpp_11p5x11p7_m1m2m3m4_shieldl1m5_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 11.08 ystep 11.36 class capacitor}
}

proc sky130::sky130_fd_pr__cap_vpp_11p5x11p7_m1m2_noshield_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 11.08 ystep 11.36 class capacitor}
}

proc sky130::sky130_fd_pr__cap_vpp_08p6x07p8_m1m2_shieldl1_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 11.08 ystep 11.36 class capacitor}
}

proc sky130::sky130_fd_pr__cap_vpp_04p4x04p6_m1m2_shieldl1_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 11.08 ystep 11.36 class capacitor}
}

proc sky130::fixed_check {parameters} {

    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    # Normalize distance units to microns
    set deltax [units::spice2float $deltax -1]
    set deltax [units::3digitpastdecimal $deltax]
    set deltay [units::spice2float $deltay -1]
    set deltay [units::3digitpastdecimal $deltay]

    # nx, ny must be integer
    if {![string is int $nx]} {
    puts stderr "NX must be an integer!"
        dict set parameters nx 1
    }
    if {![string is int $ny]} {
    puts stderr "NY must be an integer!"
        dict set parameters nx 1
    }

    # Number of devices in X and Y must be at least 1
    if {$nx < 1} {
    puts stderr "NX must be >= 1"
        dict set parameters nx 1
    }
    if {$ny < 1} {
    puts stderr "NY must be >= 1"
        dict set parameters nx 1
    }
    # Step less than zero violates DRC
    if {$deltax < 0} {
    puts stderr "X step must be >= 0"
        dict set parameters deltax 0
    }
    if {$deltay < 0} {
    puts stderr "Y step must be >= 0"
        dict set parameters deltay 0
    }
    return $parameters
}

proc sky130::sky130_fd_pr__npn_05v5_W1p00L1p00_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::sky130_fd_pr__npn_05v5_W1p00L2p00_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::sky130_fd_pr__pnp_05v5_W0p68L0p68_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::sky130_fd_pr__pnp_05v5_W3p40L3p40_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::sky130_fd_pr__npn_11v0_W1p00L1p00_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::sky130_fd_pr__rf_test_coil1_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::sky130_fd_pr__rf_test_coil2_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::sky130_fd_pr__rf_test_coil3_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::sky130_fd_pr__cap_vpp_11p5x11p7_m1m2m3m4_shieldl1m5_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::sky130_fd_pr__cap_vpp_11p5x11p7_m1m2_noshield_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::sky130_fd_pr__cap_vpp_08p6x07p8_m1m2_shieldl1_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::sky130_fd_pr__cap_vpp_04p4x04p6_m1m2_shieldl1_check {parameters} {
    return [sky130::fixed_check $parameters]
}

proc sky130::res_recalc {field parameters} {
    set snake 0
    set sterm 0.0
    set caplen 0
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }
    set val [units::spice2float $val]
    set l [units::spice2float $l]
    set w [units::spice2float $w]

    if {$snake == 0} {
    # Straight resistor calculation
    switch  $field {
        val { set l [expr ($val * ($w - $dw) - (2 * $term)) / $rho]
          set w [expr ((2 * $term + $l * $rho) / $val) + $dw]
        }
        w   { set val [expr (2 * $term + $l * $rho) / ($w - $dw)]
          set l [expr ($val * ($w - $dw) - (2 * $term)) / $rho]
        }
        l   { set val [expr (2 * $term + $l * $rho) / ($w - $dw)]
          set w [expr ((2 * $term + $l * $rho) / $val) + $dw]
        }
    }
    } else {
        set term [expr $term + $sterm]
    # Snake resistor calculation
    switch  $field {
        val { set l [expr (($val - $rho * ($nx - 1)) * ($w - $dw) \
            - (2 * $term) - ($rho * $caplen * ($nx - 1))) \
            / ($rho * $nx)]

          set w [expr ((2 * $term + $l * $rho * $nx \
            + $caplen * $rho * ($nx - 1)) \
            / ($val - $rho * ($nx - 1))) + $dw]
        }
        w   { set val [expr $rho * ($nx - 1) + ((2 * $term) \
            + ($rho * $l * $nx) + ($rho * $caplen * ($nx - 1))) \
            / ($w - $dw)]

          set l [expr (($val - $rho * ($nx - 1)) * ($w - $dw) \
            - (2 * $term) - ($rho * $caplen * ($nx - 1))) \
            / ($rho * $nx)]
        }
        l   { set val [expr $rho * ($nx - 1) + ((2 * $term) \
            + ($rho * $l * $nx) + ($rho * $caplen * ($nx - 1))) \
            / ($w - $dw)]

          set w [expr ((2 * $term + $l * $rho * $nx \
            + $caplen * $rho * ($nx - 1)) \
            / ($val - $rho * ($nx - 1))) + $dw]
        }
    }
    }

    set val [units::3digitpastdecimal $val]
    set w [units::3digitpastdecimal $w]
    set l [units::3digitpastdecimal $l]

    dict set parameters val $val
    dict set parameters w $w
    dict set parameters l $l

    return $parameters
}

proc sky130::sky130_fd_pr__res_iso_pw_defaults {} {
    return {w 2.650 l 26.50 m 1 nx 1 wmin 2.650 lmin 26.50 class resistor \
        rho 3050 val 30502 dummy 0 dw 0.25 term 1.0 \
        guard 1 endcov 100 full_metal 1 vias 1 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_generic_po_defaults {} {
    return {w 0.330 l 1.650 m 1 nx 1 wmin 0.330 lmin 1.650 class resistor \
        rho 48.2 val 241 dummy 0 dw 0.0 term 0.0 \
        sterm 0.0 caplen 0.4 snake 0 guard 1 \
        glc 1 grc 1 gtc 1 gbc 1 roverlap 0 endcov 100 \
        full_metal 1 hv_guard 0 n_guard 0 vias 1 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_high_po_0p35_defaults {} {
    return {w 0.350 l 0.50 m 1 nx 1 wmin 0.350 lmin 0.50 class resistor \
        rho 319.8 val 456.857 dummy 0 dw 0.0 term 194.82 \
        sterm 0.0 caplen 0 guard 1 glc 1 grc 1 gtc 1 gbc 1 \
        compatible {sky130_fd_pr__res_high_po_0p35 \
        sky130_fd_pr__res_high_po_0p69 sky130_fd_pr__res_high_po_1p41 \
        sky130_fd_pr__res_high_po_2p85 sky130_fd_pr__res_high_po_5p73} \
        snake 0 full_metal 1 wmax 0.350 vias 1 n_guard 0 hv_guard 0 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_high_po_0p69_defaults {} {
    return {w 0.690 l 1.00 m 1 nx 1 wmin 0.690 lmin 0.50 class resistor \
        rho 319.8 val 463.480 dummy 0 dw 0.0 term 194.82 \
        sterm 0.0 caplen 0 guard 1 glc 1 grc 1 gtc 1 gbc 1 \
        compatible {sky130_fd_pr__res_high_po_0p35 \
        sky130_fd_pr__res_high_po_0p69 sky130_fd_pr__res_high_po_1p41 \
        sky130_fd_pr__res_high_po_2p85 sky130_fd_pr__res_high_po_5p73} \
        snake 0 full_metal 1 wmax 0.690 n_guard 0 hv_guard 0 vias 1 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_high_po_1p41_defaults {} {
    return {w 1.410 l 2.00 m 1 nx 1 wmin 1.410 lmin 0.50 class resistor \
        rho 319.8 val 453.620 dummy 0 dw 0.0 term 194.82 \
        sterm 0.0 caplen 0 guard 1 glc 1 grc 1 gtc 1 gbc 1 \
        compatible {sky130_fd_pr__res_high_po_0p35 \
        sky130_fd_pr__res_high_po_0p69 sky130_fd_pr__res_high_po_1p41 \
        sky130_fd_pr__res_high_po_2p85 sky130_fd_pr__res_high_po_5p73} \
        snake 0 full_metal 1 wmax 1.410 n_guard 0 hv_guard 0 vias 1 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_high_po_2p85_defaults {} {
    return {w 2.850 l 3.00 m 1 nx 1 wmin 2.850 lmin 0.50 class resistor \
        rho 319.8 val 336.630 dummy 0 dw 0.0 term 194.82 \
        sterm 0.0 caplen 0 guard 1 glc 1 grc 1 gtc 1 gbc 1 \
        compatible {sky130_fd_pr__res_high_po_0p35 \
        sky130_fd_pr__res_high_po_0p69 sky130_fd_pr__res_high_po_1p41 \
        sky130_fd_pr__res_high_po_2p85 sky130_fd_pr__res_high_po_5p73} \
        snake 0 full_metal 1 wmax 2.850 n_guard 0 hv_guard 0 vias 1 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_high_po_5p73_defaults {} {
    return {w 5.730 l 6.00 m 1 nx 1 wmin 5.730 lmin 0.50 class resistor \
        rho 319.8 val 334.870 dummy 0 dw 0.0 term 194.82 \
        sterm 0.0 caplen 0 guard 1 glc 1 grc 1 gtc 1 gbc 1 \
        compatible {sky130_fd_pr__res_high_po_0p35 \
        sky130_fd_pr__res_high_po_0p69 sky130_fd_pr__res_high_po_1p41 \
        sky130_fd_pr__res_high_po_2p85 sky130_fd_pr__res_high_po_5p73} \
        snake 0 full_metal 1 wmax 5.730 n_guard 0 hv_guard 0 vias 1 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_xhigh_po_0p35_defaults {} {
    return {w 0.350 l 0.50 m 1 nx 1 wmin 0.350 lmin 0.50 class resistor \
        rho 2000 val 2875.143 dummy 0 dw 0.0 term 188.2 \
        sterm 0.0 caplen 0 wmax 0.350 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 \
        compatible {sky130_fd_pr__res_xhigh_po_0p35 \
        sky130_fd_pr__res_xhigh_po_0p69 sky130_fd_pr__res_xhigh_po_1p41 \
        sky130_fd_pr__res_xhigh_po_2p85 sky130_fd_pr__res_xhigh_po_5p73} \
        snake 0 full_metal 1 n_guard 0 hv_guard 0 vias 1 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_xhigh_po_0p69_defaults {} {
    return {w 0.690 l 1.00 m 1 nx 1 wmin 0.690 lmin 0.50 class resistor \
        rho 2000 val 2898.600 dummy 0 dw 0.0 term 188.2 \
        sterm 0.0 caplen 0 wmax 0.690 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 \
        compatible {sky130_fd_pr__res_xhigh_po_0p35 \
        sky130_fd_pr__res_xhigh_po_0p69 sky130_fd_pr__res_xhigh_po_1p41 \
        sky130_fd_pr__res_xhigh_po_2p85 sky130_fd_pr__res_xhigh_po_5p73} \
        snake 0 full_metal 1 n_guard 0 hv_guard 0 vias 1 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_xhigh_po_1p41_defaults {} {
    return {w 1.410 l 2.00 m 1 nx 1 wmin 1.410 lmin 0.50 class resistor \
        rho 2000 val 2836.900 dummy 0 dw 0.0 term 188.2 \
        sterm 0.0 caplen 0 wmax 1.410 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 \
        compatible {sky130_fd_pr__res_xhigh_po_0p35 \
        sky130_fd_pr__res_xhigh_po_0p69 sky130_fd_pr__res_xhigh_po_1p41 \
        sky130_fd_pr__res_xhigh_po_2p85 sky130_fd_pr__res_xhigh_po_5p73} \
        snake 0 full_metal 1 n_guard 0 hv_guard 0 vias 1 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_xhigh_po_2p85_defaults {} {
    return {w 2.850 l 3.00 m 1 nx 1 wmin 2.850 lmin 0.50 class resistor \
        rho 2000 val 2105.300 dummy 0 dw 0.0 term 188.2 \
        sterm 0.0 caplen 0 wmax 2.850 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 \
        compatible {sky130_fd_pr__res_xhigh_po_0p35 \
        sky130_fd_pr__res_xhigh_po_0p69 sky130_fd_pr__res_xhigh_po_1p41 \
        sky130_fd_pr__res_xhigh_po_2p85 sky130_fd_pr__res_xhigh_po_5p73} \
        snake 0 full_metal 1 n_guard 0 hv_guard 0 vias 1 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_xhigh_po_5p73_defaults {} {
    return {w 5.730 l 6.00 m 1 nx 1 wmin 5.730 lmin 0.50 class resistor \
        rho 2000 val 2094.200 dummy 0 dw 0.0 term 188.2 \
        sterm 0.0 caplen 0 wmax 5.730 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 \
        compatible {sky130_fd_pr__res_xhigh_po_0p35 \
        sky130_fd_pr__res_xhigh_po_0p69 sky130_fd_pr__res_xhigh_po_1p41 \
        sky130_fd_pr__res_xhigh_po_2p85 sky130_fd_pr__res_xhigh_po_5p73} \
        snake 0 full_metal 1 n_guard 0 hv_guard 0 vias 1 \
        viagb 0 viagt 0 viagl 0 viagr 0 doports 1}
}

proc sky130::sky130_fd_pr__res_generic_nd_defaults {} {
    return {w 0.420 l 2.100 m 1 nx 1 wmin 0.42 lmin 2.10 class resistor \
        rho 120 val 600.0 dummy 0 dw 0.0085 term 0.0 \
        sterm 0.0 caplen 0.4 snake 0 guard 1 \
        glc 1 grc 1 gtc 1 gbc 1 roverlap 0 endcov 100 \
        full_metal 1 vias 1 doports 1 \
        viagb 0 viagt 0 viagl 0 viagr 0}
}

proc sky130::sky130_fd_pr__res_generic_nd__hv_defaults {} {
    return {w 0.420 l 2.100 m 1 nx 1 wmin 0.42 lmin 2.10 class resistor \
        rho 120 val 600.0 dummy 0 dw 0.0085 term 0.0 \
        sterm 0.0 caplen 0.4 snake 0 guard 1 \
        glc 1 grc 1 gtc 1 gbc 1 roverlap 0 endcov 100 \
        full_metal 1 vias 1 doports 1 \
        viagb 0 viagt 0 viagl 0 viagr 0}
}

proc sky130::sky130_fd_pr__res_generic_pd_defaults {} {
    return {w 0.420 l 2.100 m 1 nx 1 wmin 0.42 lmin 2.10 class resistor \
        rho 197 val 985.0 dummy 0 dw 0.002 term 0.0 \
        sterm 0.0 caplen 0.60 snake 0 guard 1 \
        glc 1 grc 1 gtc 1 gbc 1 roverlap 0 endcov 100 \
        full_metal 1 vias 1 doports 1 \
        viagb 0 viagt 0 viagl 0 viagr 0}
}

proc sky130::sky130_fd_pr__res_generic_pd__hv_defaults {} {
    return {w 0.420 l 2.100 m 1 nx 1 wmin 0.42 lmin 2.10 class resistor \
        rho 197 val 985.0 dummy 0 dw 0.002 term 0.0 \
        sterm 0.0 caplen 0.60 snake 0 guard 1 \
        glc 1 grc 1 gtc 1 gbc 1 roverlap 0 endcov 100 \
        full_metal 1 vias 1 doports 1 \
        viagb 0 viagt 0 viagl 0 viagr 0}
}

proc sky130::sky130_fd_pr__res_generic_l1_defaults {} {
    return {w 0.170 l 0.170 m 1 nx 1 wmin 0.17 lmin 0.17 class resistor \
        rho 12.8 val 12.8 dummy 0 dw 0.0 term 0.0 snake 0 \
        roverlap 0 doports 1}
}

proc sky130::sky130_fd_pr__res_generic_m1_defaults {} {
    return {w 0.140 l 0.140 m 1 nx 1 wmin 0.14 lmin 0.14 class resistor \
        rho 0.125 val 0.125 dummy 0 dw 0.0 term 0.0 \
        roverlap 0 doports 1}
}

proc sky130::sky130_fd_pr__res_generic_m2_defaults {} {
    return {w 0.140 l 0.140 m 1 nx 1 wmin 0.14 lmin 0.14 class resistor \
        rho 0.125 val 0.125 dummy 0 dw 0.0 term 0.0 \
        roverlap 0 doports 1}
}

proc sky130::sky130_fd_pr__res_generic_m3_defaults {} {
    return {w 0.300 l 0.300 m 1 nx 1 wmin 0.30 lmin 0.30 class resistor \
        rho 0.047 val 0.047 dummy 0 dw 0.0 term 0.0 \
        roverlap 0 doports 1}
}

proc sky130::sky130_fd_pr__res_generic_m4_defaults {} {
    return {w 0.300 l 0.300 m 1 nx 1 wmin 0.30 lmin 0.30 class resistor \
        rho 0.047 val 0.047 dummy 0 dw 0.0 term 0.0 \
        roverlap 0 doports 1}
}

proc sky130::sky130_fd_pr__res_generic_m5_defaults {} {
    return {w 1.600 l 1.600 m 1 nx 1 wmin 1.60 lmin 1.60 class resistor \
        rho 0.029 val 0.029 dummy 0 dw 0.0 term 0.0 \
        roverlap 0 doports 1}
}

proc sky130::compute_ltot {parameters} {
    # In case snake not defined
    set snake 0
    set caplen 0

    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set l [units::spice2float $l]
    set l [units::3digitpastdecimal $l]

    # Compute total length.  Use catch to prevent error in batch/scripted mode.
    if {$snake == 1} {
    catch {set units::ltot_val [expr ($caplen * ($nx - 1)) + ($l * $nx) + ($nx - 1)]}
    } else {
    catch {set units::ltot_val $l}
    }
}

proc sky130::res_check {device parameters} {

    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    set snake 0
    set guard 0
    set sterm 0.0
    set caplen 0
    set wmax 0

    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    # Normalize distance units to microns
    set w [units::spice2float $w]
    set w [units::3digitpastdecimal $w]
    set l [units::spice2float $l]
    set l [units::3digitpastdecimal $l]

    set val  [units::spice2float $val]
    set rho  [units::spice2float $rho]

    # nf, m must be integer
    if {![string is int $nx]} {
    puts stderr "X repeat must be an integer!"
        dict set parameters nx 1
    }
    if {![string is int $m]} {
    puts stderr "Y repeat must be an integer!"
        dict set parameters m 1
    }

    # Width always needs to be specified
    if {$w < $wmin} {
    puts stderr "Resistor width must be >= $wmin um"
    dict set parameters w $wmin
    }
    if {$wmax > 0 && $w > $wmax} {
    puts stderr "Resistor width must be <= $wmax um"
    dict set parameters w $wmax
    }

    # Val and W specified - no L
    if {$l == 0}  {
    set l [expr ($w - $dw) * $val / $rho]
        set l [units::3digitpastdecimal $l]
        set stringval [units::float2spice $val]
    dict set parameters l [units::float2spice [expr $l * 1e-6]]
    # L and W specified - ignore Val if specified
    } else {
    if {$snake == 0} {
        set val [expr (2 * $term + $l * $rho) / ($w - $dw)]
    } else {
        set val [expr $rho * ($nx - 1) + ((2 * ($term + $sterm)) \
            + ($rho * $l * $nx) + ($rho * $caplen * ($nx - 1))) \
            / ($w - $dw)]
    }
    set val [units::float2spice $val]
        dict set parameters val $val
    }
    if {$l < $lmin} {
    puts stderr "Resistor length must be >= $lmin um"
    dict set parameters l $lmin
    }
    if {$nx < 1} {
    puts stderr "X repeat must be >= 1"
    dict set parameters nx 1
    }
    if {$m < 1} {
    puts stderr "Y repeat must be >= 1"
    dict set parameters m 1
    }

    # Snake resistors cannot have width greater than length
    if {$snake == 1} {
    if {$w > $l} {
        puts stderr "Snake resistor width must be < length"
        dict set parameters w $l
    }
    }

    # Check via coverage for syntax
    if {$guard == 1} {
        if {[catch {expr abs($viagb)}]} {
        puts stderr "Guard ring bottom via coverage must be numeric!"
            dict set parameters viagb 0
        } elseif {[expr abs($viagb)] > 100} {
        puts stderr "Guard ring bottom via coverage can't be more than 100%"
            dict set parameters viagb 100
        }
        if {[catch {expr abs($viagt)}]} {
        puts stderr "Guard ring top via coverage must be numeric!"
            dict set parameters viagt 0
    } elseif {[expr abs($viagt)] > 100} {
        puts stderr "Guard ring top via coverage can't be more than 100%"
            dict set parameters viagt 100
    }
    if {[catch {expr abs($viagr)}]} {
        puts stderr "Guard ring right via coverage must be numeric!"
            dict set parameters viagr 0
    } elseif {[expr abs($viagr)] > 100} {
        puts stderr "Guard ring right via coverage can't be more than 100%"
            dict set parameters viagr 100
    }
        if {[catch {expr abs($viagl)}]} {
        puts stderr "Guard ring left via coverage must be numeric!"
            dict set parameters viagl 0
    } elseif {[expr abs($viagl)] > 100} {
       puts stderr "Guard ring left via coverage can't be more than 100%"
           dict set parameters viagl 100
    }
    }

    # Diffusion resistors must satisfy diffusion-to-tap spacing of 15um.
    # Therefore the maximum of guard ring width or height cannot exceed 30um.
    # If in violation, reduce counts first, as these are easiest to recover
    # by duplicating the device and overlapping the wells.
    if {$device == "rdn" || $device == "rdp"} {
       set origm $m
       set orignx $nx
       while true {
      set xext [expr ($w + 0.8) * $nx + 1.0]
      set yext [expr ($l + 1.7) * $m + 1.7]
          if {[expr min($xext, $yext)] > 40.0} {
              if {$yext > 40.0 && $m > 1} {
         incr m -1
          } elseif {$xext > 30.0 && $nx > 1} {
         incr nx -1
          } elseif {$yext > 30.0} {
         set l 29
         puts -nonewline stderr "Diffusion resistor length must be < 29 um"
         puts stderr " to avoid tap spacing violation."
         dict set parameters l $l
          } elseif {$xext > 30.0} {
         set w 29
         puts -nonewline stderr "Diffusion resistor width must be < 29 um"
         puts stderr " to avoid tap spacing violation."
         dict set parameters w $w
          }
          } else {
          break
      }
       }
       if {$m != $origm} {
      puts stderr "Warning:  Fingers may need to be reduced to prevent tap distance violation"
      # dict set parameters m $m
       }
       if {$nx != $orignx} {
      puts stderr "Warning:  M may need to be reduced to prevent tap distance violation"
      # dict set parameters nx $nx
       }
    }
    sky130::compute_ltot $parameters
    return $parameters
}

proc sky130::sky130_fd_pr__res_iso_pw_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_iso_pw $parameters]
}

proc sky130::sky130_fd_pr__res_generic_po_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_generic_po $parameters]
}

proc sky130::sky130_fd_pr__res_high_po_0p35_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_high_po_0p35 $parameters]
}

proc sky130::sky130_fd_pr__res_high_po_0p69_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_high_po_0p69 $parameters]
}

proc sky130::sky130_fd_pr__res_high_po_1p41_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_high_po_1p41 $parameters]
}

proc sky130::sky130_fd_pr__res_high_po_2p85_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_high_po_2p85 $parameters]
}

proc sky130::sky130_fd_pr__res_high_po_5p73_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_high_po_5p73 $parameters]
}

proc sky130::sky130_fd_pr__res_xhigh_po_0p35_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_xhigh_po_0p35 $parameters]
}

proc sky130::sky130_fd_pr__res_xhigh_po_0p69_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_xhigh_po_0p69 $parameters]
}

proc sky130::sky130_fd_pr__res_xhigh_po_1p41_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_xhigh_po_1p41 $parameters]
}

proc sky130::sky130_fd_pr__res_xhigh_po_2p85_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_xhigh_po_2p85 $parameters]
}

proc sky130::sky130_fd_pr__res_xhigh_po_5p73_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_xhigh_po_5p73 $parameters]
}

proc sky130::sky130_fd_pr__res_generic_nd_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_generic_nd $parameters]
}

proc sky130::sky130_fd_pr__res_generic_pd_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_generic_pd $parameters]
}

proc sky130::sky130_fd_pr__res_generic_nd__hv_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_generic_nd__hv $parameters]
}

proc sky130::sky130_fd_pr__res_generic_pd__hv_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_generic_pd__hv $parameters]
}

proc sky130::sky130_fd_pr__res_generic_l1_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_generic_l1 $parameters]
}

proc sky130::sky130_fd_pr__res_generic_m1_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_generic_m1 $parameters]
}

proc sky130::sky130_fd_pr__res_generic_m2_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_generic_m2 $parameters]
}

proc sky130::sky130_fd_pr__res_generic_m3_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_generic_m3 $parameters]
}

proc sky130::sky130_fd_pr__res_generic_m4_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_generic_m4 $parameters]
}

proc sky130::sky130_fd_pr__res_generic_m5_check {parameters} {
    return [sky130::res_check sky130_fd_pr__res_generic_m5 $parameters]
}

proc units::float2spice {value} {
    if {$value >= 1.0e+6} {
    set exponent 1e+6
    set unit "meg"
    } elseif {$value >= 1.0e+3} {
    set exponent 1e+3
    set unit "k"
    } elseif { $value >= 1} {
    set exponent 1
    set unit ""
    } elseif {$value >= 1.0e-3} {
    set exponent 1e-3
    set unit "m"
    } elseif {$value >= 1.0e-6} {
    set exponent 1e-6
    set unit "u"
    } elseif {$value >= 1.0e-9} {
    set exponent 1e-9
    set unit "n"
    } elseif {$value >= 1.0e-12} {
    set exponent 1e-12
    set unit "p"
    } elseif {$value >= 1.0e-15} {
    set exponent 1e-15
    set unit "f"
    } else {
    set exponent 1e-18
    set unit "a"
    }
    set val [expr $value / $exponent]
    set val [expr int($val * 1000) / 1000.0]
    if {$val == 0} {set unit ""}
    return $val$unit
}

proc units::spice2float {value {faultval 0.0}} {
    # Remove trailing units, at least for some common combinations
    set value [string tolower $value]
    set value [string map {um u nm n uF n nF n pF p aF a} $value]
    set value [string map {meg "* 1.0e6" k "* 1.0e3" m "* 1.0e-3" u "* 1.0e-6" \
         n "* 1.0e-9" p "* 1.0e-12" f "* 1.0e-15" a "* 1.0e-18"} $value]
    if {[catch {set rval [expr $value]}]} {
    puts stderr "Value is not numeric!"
    set rval $faultval
    }
    return $rval
}

proc units::3digitpastdecimal {value} {
    set new [expr int([expr $value * 1000 + 0.5 ]) / 1000.0]
    return $new
}
