# Parameter routines extracted from open_pdks. See ORIGIN.md for license and revision.
namespace eval units {}
namespace eval gf180mcu {
    namespace path {::tcl::mathop ::tcl::mathfunc}

    set ruleset [dict create]

    # Process DRC rules

    dict set ruleset poly_surround    0.065     ;# Poly surrounds contact
    dict set ruleset diff_surround    0.065     ;# Diffusion surrounds contact
    dict set ruleset gate_to_diffcont 0.26      ;# Gate to diffusion contact center
    dict set ruleset gate_to_polycont 0.28      ;# Gate to poly contact center
    dict set ruleset gate_extension   0.22      ;# Poly extension beyond gate
    dict set ruleset diff_extension   0.23      ;# Diffusion extension beyond gate
    dict set ruleset contact_size     0.23      ;# Minimum contact size
    dict set ruleset via_size         0.26      ;# Minimum via size
    dict set ruleset metal_surround   0.055     ;# Metal1 overlaps contact
    dict set ruleset sub_surround     0.12      ;# Sub/well surrounds diffusion
    dict set ruleset diff_spacing     0.33      ;# Diffusion spacing rule
    dict set ruleset poly_spacing     0.24      ;# Poly spacing rule
    dict set ruleset diffres_spacing  0.40      ;# Diffusion resistor spacing rule
    dict set ruleset polyres_spacing  0.40      ;# Poly resistor spacing rule
    dict set ruleset diff_poly_space  0.10      ;# Diffusion to poly spacing rule
    dict set ruleset diff_gate_space  0.11      ;# Diffusion to gate poly spacing rule
    dict set ruleset metal_spacing    0.23      ;# Metal1 spacing rule
    dict set ruleset metal_area       0.1444    ;# Metal1 minimum area rule
    dict set ruleset mmetal_spacing   0.38      ;# Metal spacing rule (above metal1)
    dict set ruleset sblk_to_cont     0.33      ;# resistor to contact center
    dict set ruleset sblk_diff_space  0.44      ;# resistor to guard ring
    dict set ruleset sblk_diff_space  0.60      ;# resistor to guard ring
}

proc gf180mcu::npn_05p00x05p00_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 15.29 ystep 22.92 class bjt}
}

proc gf180mcu::npn_00p54x02p00_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 13.55 ystep 14.95 class bjt}
}

proc gf180mcu::npn_10p00x10p00_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 23.04 ystep 23.04 class bjt}
}

proc gf180mcu::npn_00p54x10p00_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 16.94 ystep 16.94 class bjt}
}

proc gf180mcu::eFuse_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 16.94 ystep 16.94}
}

proc gf180mcu::npn_00p54x04p00_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 13.92 ystep 16.96 class bjt}
}

proc gf180mcu::npn_00p54x08p00_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 12.36 ystep 21.22 class bjt}
}

proc gf180mcu::pnp_05p00x05p00_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 8.25 ystep 8.25 class bjt}
}

proc gf180mcu::pnp_05p00x00p42_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 3.69 ystep 8.25 class bjt}
}

proc gf180mcu::pnp_10p00x10p00_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 13.25 ystep 13.25 class bjt}
}

proc gf180mcu::pnp_10p00x00p42_defaults {} {
    return {nx 1 ny 1 deltax 0 deltay 0 nocell 1 xstep 3.75 ystep 13.25 class bjt}
}

proc gf180mcu::fixed_check {parameters} {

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

proc gf180mcu::npn_05p00x05p00_check {parameters} {
    return [gf180mcu::fixed_check $parameters]
}

proc gf180mcu::npn_00p54x02p00_check {parameters} {
    return [gf180mcu::fixed_check $parameters]
}

proc gf180mcu::npn_10p00x10p00_check {parameters} {
    return [gf180mcu::fixed_check $parameters]
}

proc gf180mcu::npn_00p54x04p00_check {parameters} {
    return [gf180mcu::fixed_check $parameters]
}

proc gf180mcu::npn_00p54x10p00_check {parameters} {
    return [gf180mcu::fixed_check $parameters]
}

proc gf180mcu::eFuse_check {parameters} {
    return [gf180mcu::fixed_check $parameters]
}

proc gf180mcu::npn_00p54x08p00_check {parameters} {
    return [gf180mcu::fixed_check $parameters]
}

proc gf180mcu::pnp_05p00x05p00_check {parameters} {
    return [gf180mcu::fixed_check $parameters]
}

proc gf180mcu::pnp_05p00x00p42_check {parameters} {
    return [gf180mcu::fixed_check $parameters]
}

proc gf180mcu::pnp_10p00x10p00_check {parameters} {
    return [gf180mcu::fixed_check $parameters]
}

proc gf180mcu::pnp_10p00x00p42_check {parameters} {
    return [gf180mcu::fixed_check $parameters]
}

proc gf180mcu::cap_mim_2p0fF_defaults {} {
    return {w 5.00 l 5.00 val 54.516 carea 1.99 cperi 0.2383 \
        class capacitor \
        nx 1 ny 1 dummy 0 square 0 lmin 5.00 wmin 5.00 \
        lmax 100.0 wmax 100.0 dc 0 bconnect 1 tconnect 1}
}

proc gf180mcu::cap_recalc {field parameters} {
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

proc gf180mcu::compute_ctot {parameters} {
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }
    set val [units::spice2float $val]
    set val [units::3digitpastdecimal $val]

    # Compute total capacitance (and convert fF to pF)
    catch {set units::ctot_val [expr (0.001 * $val * $nx * $ny)]}
}

proc gf180mcu::cap_check {parameters} {
    # In case wmax and/or lmax are undefined
    set lmax 0
    set wmax 0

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
    # Calculate value from L and W
    set cval [expr ($l * $w * $carea + 2 * ($l + $w) * $cperi - 4 * $dc)]
    dict set parameters val [units::float2spice $cval]
    gf180mcu::compute_ctot $parameters

    return $parameters
}

proc gf180mcu::cap_mim_2p0fF_check {parameters} {
    return [gf180mcu::cap_check $parameters]
}

proc gf180mcu::diode_recalc {field parameters} {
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

proc gf180mcu::compute_aptot {parameters} {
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

proc gf180mcu::diode_check {parameters} {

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
    # Calculate area and perimeter from L and W
    set area [expr ($l * $w)]
    dict set parameters area [units::float2spice $area]
    set peri [expr (2 * ($l + $w))]
    dict set parameters peri [units::float2spice $peri]
    gf180mcu::compute_aptot $parameters

    return $parameters
}

proc gf180mcu::diode_nd2ps_03v3_defaults {} {
    return {w 0.45 l 0.45 area 0.2025 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 doverlap 0 full_metal 1 \
    compatible {diode_nd2ps_03v3 diode_nd2ps_06v0}}
}

proc gf180mcu::diode_pd2nw_03v3_defaults {} {
    return {w 0.45 l 0.45 area 0.2025 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 \
    glc 1 grc 1 gtc 0 gbc 0 doverlap 0 full_metal 1 \
    compatible {diode_pd2nw_03v3 diode_pd2nw_06v0}}
}

proc gf180mcu::diode_nd2ps_06v0_defaults {} {
    return {w 0.45 l 0.45 area 0.2025 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 doverlap 0 \
    full_metal 1 \
    compatible {diode_nd2ps_03v3 diode_nd2ps_06v0}}
}

proc gf180mcu::diode_pd2nw_06v0_defaults {} {
    return {w 0.45 l 0.45 area 0.2025 peri 1.8 \
    nx 1 ny 1 dummy 0 lmin 0.45 wmin 0.45 class diode \
    elc 1 erc 1 etc 1 ebc 1 \
    glc 1 grc 1 gtc 0 gbc 0 doverlap 0 \
    full_metal 1 \
    compatible {diode_pd2nw_03v3 diode_pd2nw_06v0}}
}

proc gf180mcu::diode_nd2ps_03v3_check {parameters} {
    gf180mcu::diode_check $parameters
}

proc gf180mcu::diode_pd2nw_03v3_check {parameters} {
    gf180mcu::diode_check $parameters
}

proc gf180mcu::diode_nd2ps_06v0_check {parameters} {
    gf180mcu::diode_check $parameters
}

proc gf180mcu::diode_pd2nw_06v0_check {parameters} {
    gf180mcu::diode_check $parameters
}

proc gf180mcu::pfet_03v3_defaults {} {
    return {w 0.220 l 0.280 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.22 \
        class mosfet full_metal 1 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        compatible {pfet_03v3 pfet_05v0 pfet_06v0}}
}

proc gf180mcu::pfet_05v0_defaults {} {
    return {w 0.3 l 0.5 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.5 wmin 0.3 \
        class mosfet full_metal 1 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        compatible {pfet_03v3 pfet_05v0 pfet_06v0}}
}

proc gf180mcu::pfet_06v0_defaults {} {
    return {w 0.3 l 0.55 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.55 wmin 0.3 \
        class mosfet full_metal 1 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        compatible {pfet_03v3 pfet_05v0 pfet_06v0}}
}

proc gf180mcu::pfet_03v3_dss_defaults {} {
    return {w 0.220 l 0.280 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.22 \
        class mosfet full_metal 1 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        compatible {pfet_03v3_dss pfet_05v0 pfet_06v0_dss}}
}

proc gf180mcu::pfet_06v0_dss_defaults {} {
    return {w 0.3 l 0.5 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.5 wmin 0.3 \
        class mosfet full_metal 1 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        compatible {pfet_03v3_dss pfet_06v0_dss}}
}

proc gf180mcu::nfet_03v3_defaults {} {
    return {w 0.220 l 0.280 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.22 \
        class mosfet full_metal 1 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        compatible {nfet_03v3 nfet_05v0 nfet_06v0 nfet_06v0_nvt}}
}

proc gf180mcu::nfet_05v0_defaults {} {
    return {w 0.3 l 0.6 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.6 wmin 0.3 \
        class mosfet full_metal 1 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        compatible {nfet_03v3 nfet_05v0 nfet_06v0 nfet_06v0_nvt}}
}

proc gf180mcu::nfet_06v0_defaults {} {
    return {w 0.3 l 0.7 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.7 wmin 0.3 \
        class mosfet full_metal 1 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        compatible {nfet_03v3 nfet_05v0 nfet_06v0 nfet_06v0_nvt}}
}

proc gf180mcu::nfet_06v0_nvt_defaults {} {
    return {w 0.8 l 1.8 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 1.8 wmin 0.8 \
        class mosfet full_metal 1 \
        compatible {nfet_03v3 nfet_05v0 nfet_06v0 nfet_06v0_nvt}}
}

proc gf180mcu::nfet_10v0_asym_defaults {} {
    return {w 4.0 l 0.6 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.6 wmin 4.0 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        full_metal 1 }
}

proc gf180mcu::pfet_10v0_asym_defaults {} {
    return {w 4.0 l 0.6 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.6 wmin 4.0 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        class mosfet full_metal 1 }
}

proc gf180mcu::nfet_03v3_dss_defaults {} {
    return {w 0.220 l 0.280 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.22 \
        class mosfet full_metal 1 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        compatible {nfet_03v3_dss nfet_06v0_dss}}
}

proc gf180mcu::nfet_06v0_dss_defaults {} {
    return {w 0.3 l 0.6 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.6 wmin 0.3 \
        class mosfet full_metal 1 \
        viasrc 0 viadrn 0 viagate 0 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        compatible {nfet_03v3_dss nfet_06v0_dss}}
}

proc gf180mcu::nmoscap_3p3_defaults {} {
    return {w 1.0 l 1.0 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.22 \
        viasrc 0 viadrn 0 viagate 0 strap 1 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        class mosfet full_metal 1 compatible {nmoscap_3p3 nmoscap_6p0}}
}

proc gf180mcu::nmoscap_6p0_defaults {} {
    return {w 1.0 l 1.0 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.3 \
        viasrc 0 viadrn 0 viagate 0 strap 1 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        class mosfet full_metal 1 compatible {nmoscap_3p3 nmoscap_6p0}}
}

proc gf180mcu::pmoscap_3p3_defaults {} {
    return {w 1.0 l 1.0 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.22 \
        viasrc 0 viadrn 0 viagate 0 strap 1 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        class mosfet full_metal 1 compatible {pmoscap_3p3 pmoscap_6p0}}
}

proc gf180mcu::pmoscap_6p0_defaults {} {
    return {w 1.0 l 1.0 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.3 \
        viasrc 0 viadrn 0 viagate 0 strap 1 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        class mosfet full_metal 1 compatible {pmoscap_3p3 pmoscap_6p0}}
}

proc gf180mcu::nvaractor_3p3_defaults {} {
    return {w 1.0 l 1.0 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.22 \
        viasrc 0 viadrn 0 viagate 0 strap 1 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        class mosfet full_metal 1 compatible {nvaractor_3p3 nvaractor_6p0}}
}

proc gf180mcu::nvaractor_6p0_defaults {} {
    return {w 1.0 l 1.0 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.3 \
        viasrc 0 viadrn 0 viagate 0 strap 1 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        class mosfet full_metal 1 compatible {nvaractor_3p3 nvaractor_6p0}}
}

proc gf180mcu::pvaractor_3p3_defaults {} {
    return {w 1.0 l 1.0 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.22 \
        viasrc 0 viadrn 0 viagate 0 strap 1 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        class mosfet full_metal 1 compatible {pvaractor_3p3 pvaractor_6p0}}
}

proc gf180mcu::pvaractor_6p0_defaults {} {
    return {w 1.0 l 1.0 m 1 nf 1 diffcov 100 polycov 100 \
        guard 1 glc 1 grc 1 gtc 1 gbc 1 tbcov 100 rlcov 100 \
        topc 1 botc 1 poverlap 0 doverlap 1 lmin 0.28 wmin 0.3 \
        viasrc 0 viadrn 0 viagate 0 strap 1 \
        viagb 0 viagr 0 viagl 0 viagt 0 doports 1 \
        class mosfet full_metal 1 compatible {pvaractor_3p3 pvaractor_6p0}}
}

proc gf180mcu::mos_check {parameters} {
    set lmax 0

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
    }
    if {[catch {expr abs($polycov)}]} {
    puts stderr "polycov must be numeric!"
    set polycov 100
    }

    if {$l < $lmin} {
    puts stderr "Mos length must be >= $lmin um"
        dict set parameters l $lmin
    }
    if {($lmax > 0) && ($l > $lmax)} {
    puts stderr "MOS length must be <= $lmax"
    dict set parameters l $lmax
    set l $lmax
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

    # Values must satisfy diffusion-to-tap spacing of 20um.
    # Therefore the maximum of guard ring width or height cannot exceed 40um.
    # If in violation, reduce counts first, as these are easiest to recover
    # by duplicating the device and overlapping the wells.
    set origm $m
    set orignf $nf
    while true {
       set yext [expr ($w + 3.0) * $m]
       set xext [expr ($l + 1.0) * $nf + 1.1]
       if {[expr min($xext, $yext)] > 40.0} {
          if {$yext > 40.0 && $m > 1} {
         incr m -1
      } elseif {$xext > 40.0 && $nf > 1} {
         incr nf -1
      } elseif {$yext > 40.0} {
         set w 37
         puts -nonewline stderr "Transistor width must be < 37 um"
         puts stderr " to avoid tap spacing violation."
         dict set parameters w $w
      } elseif {$xext > 40.0} {
         set l 37.9
         puts -nonewline stderr "Transistor length must be < 37.9 um"
         puts stderr " to avoid tap spacing violation."
         dict set parameters l $l
      }
       } else {
      break
       }
    }
    if {$m != $origm} {
       puts stderr "Y repeat reduced to prevent tap distance violation"
       dict set parameters m $m
    }
    if {$nf != $orignf} {
       puts stderr "X repeat reduced to prevent tap distance violation"
       dict set parameters nf $nf
    }

    return $parameters
}

proc gf180mcu::nfet_03v3_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::nfet_05v0_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::nfet_06v0_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::nfet_06v0_nvt_check {parameters} {
    return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::pfet_03v3_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::pfet_05v0_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::pfet_06v0_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::nmoscap_3p3_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::nmoscap_6p0_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::pmoscap_3p3_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::pmoscap_6p0_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::nvaractor_3p3_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::nvaractor_6p0_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::pvaractor_3p3_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::pvaractor_6p0_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::nfet_10v0_asym_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::pfet_10v0_asym_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::nfet_03v3_dss_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::nfet_06v0_dss_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::pfet_03v3_dss_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::pfet_06v0_dss_check {parameters} {
   return [gf180mcu::mos_check $parameters]
}

proc gf180mcu::res_recalc {field parameters} {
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

proc gf180mcu::nwell_defaults {} {
    return {w 2.000 l 10.00 m 1 nx 1 wmin 2.000 lmin 2.00 class resistor \
        rho 1680 val 8400 dummy 0 dw 0.25 term 1.0 snake 0 \
        glc 1 grc 1 gtc 0 gbc 0 roverlap 0 endcov 100 \
        full_metal 1}
}

proc gf180mcu::ppolyf_u_defaults {} {
    return {w 0.80 l 1.00 m 1 nx 1 wmin 0.80 lmin 1.00 class resistor \
        rho 315 val 394 dummy 0 dw 0.057 term 0.0 \
        sterm 0.0 caplen 0.4 snake 0 guard 1 guard_type pwell \
        glc 1 grc 1 gtc 0 gbc 0 roverlap 0 endcov 100 \
        full_metal 1}
}

proc gf180mcu::npolyf_u_defaults {} {
    return {w 0.80 l 1.00 m 1 nx 1 wmin 0.80 lmin 1.00 class resistor \
        rho 300 val 375 dummy 0 dw 0.053 term 0.0 \
        sterm 0.0 caplen 0.4 snake 0 guard 1 guard_type pwell \
        glc 1 grc 1 gtc 0 gbc 0 roverlap 0 endcov 100 \
        full_metal 1}
}

proc gf180mcu::ppolyf_s_defaults {} {
    return {w 0.80 l 1.00 m 1 nx 1 wmin 0.80 lmin 1.00 class resistor \
        rho 7 val 8.75 dummy 0 dw 0.0 term 0.0 \
        sterm 0.0 caplen 0.4 snake 0 guard 1 guard_type pwell \
        glc 1 grc 1 gtc 0 gbc 0 roverlap 0 endcov 100 \
        full_metal 1}
}

proc gf180mcu::npolyf_s_defaults {} {
    return {w 0.80 l 1.00 m 1 nx 1 wmin 0.80 lmin 1.00 class resistor \
        rho 7 val 8.75 dummy 0 dw 0.0 term 0.0 \
        sterm 0.0 caplen 0.4 snake 0 guard 1 guard_type pwell \
        glc 1 grc 1 gtc 0 gbc 0 roverlap 0 endcov 100 \
        full_metal 1}
}

proc gf180mcu::nplus_u_defaults {} {
    return {w 1.000 l 1.000 m 1 nx 1 wmin 1.00 lmin 1.00 class resistor \
        rho 85 val 85.0 dummy 0 dw 0.01 term 0.0 \
        sterm 0.0 caplen 0.4 snake 0 guard 1 \
        glc 1 grc 1 gtc 0 gbc 0 roverlap 0 endcov 100 \
        full_metal 1}
}

proc gf180mcu::nplus_u_6p0_defaults {} {
    return {w 1.000 l 1.000 m 1 nx 1 wmin 1.00 lmin 1.00 class resistor \
        rho 85 val 85.0 dummy 0 dw 0.01 term 0.0 \
        sterm 0.0 caplen 0.4 snake 0 guard 1 \
        glc 1 grc 1 gtc 0 gbc 0 roverlap 0 endcov 100 \
        full_metal 1}
}

proc gf180mcu::pplus_u_defaults {} {
    return {w 1.000 l 1.000 m 1 nx 1 wmin 1.00 lmin 1.00 class resistor \
        rho 128 val 128.0 dummy 0 dw 0.0055 term 0.0 \
        sterm 0.0 caplen 0.60 snake 0 guard 1 \
        glc 1 grc 1 gtc 0 gbc 0 roverlap 0 endcov 100 \
        full_metal 1}
}

proc gf180mcu::pplus_u_6p0_defaults {} {
    return {w 1.000 l 1.000 m 1 nx 1 wmin 1.00 lmin 1.00 class resistor \
        rho 128 val 128.0 dummy 0 dw 0.0055 term 0.0 \
        sterm 0.0 caplen 0.60 snake 0 guard 1 \
        glc 1 grc 1 gtc 0 gbc 0 roverlap 0 endcov 100 \
        full_metal 1}
}

proc gf180mcu::rm1_defaults {} {
    return {w 0.230 l 0.10 m 1 nx 1 wmin 0.23 lmin 0.1 class resistor \
        rho 0.090 val 0.039 dummy 0 dw 0.0 term 0.0 \
        roverlap 0}
}

proc gf180mcu::rm2_defaults {} {
    return {w 0.280 l 0.10 m 1 nx 1 wmin 0.28 lmin 0.10 class resistor \
        rho 0.090 val 0.032 dummy 0 dw 0.0 term 0.0 \
        roverlap 0}
}

proc gf180mcu::rm3_defaults {} {
    return {w 0.280 l 0.100 m 1 nx 1 wmin 0.28 lmin 0.10 class resistor \
        rho 0.090 val 0.032 dummy 0 dw 0.0 term 0.0 \
        roverlap 0}
}

proc gf180mcu::rm4_defaults {} {
    return {w 0.280 l 0.100 m 1 nx 1 wmin 0.28 lmin 0.10 class resistor \
        rho 0.090 val 0.032 dummy 0 dw 0.0 term 0.0 \
        roverlap 0}
}

proc gf180mcu::rm5_defaults {} {
    return {w 0.440 l 0.100 m 1 nx 1 wmin 0.44 lmin 0.10 class resistor \
        rho 0.040 val 0.009 dummy 0 dw 0.0 term 0.0 \
        roverlap 0}
}

proc gf180mcu::ppolyf_u_1k_defaults {} {
    return {w 1.000 l 2.000 m 1 nx 1 wmin 1.000 lmin 1.000 class resistor \
        rho 1000 val 2000 dummy 0 dw 0.0296 term 0.0 \
        sterm 0.0 caplen 0.4 snake 0 \
        glc 1 grc 1 gtc 0 gbc 0 roverlap 0 endcov 100 \
        full_metal 1 guard 1 guard_type pwell \
        compatible {ppolyf_u_1k ppolyf_u_1k_6p0}}
}

proc gf180mcu::ppolyf_u_1k_6p0_defaults {} {
    return {w 1.000 l 2.000 m 1 nx 1 wmin 1.000 lmin 1.000 class resistor \
        rho 1000 val 2000 dummy 0 dw 0.0296 term 0.0 \
        sterm 0.0 caplen 0.4 snake 0 \
        glc 1 grc 1 gtc 0 gbc 0 roverlap 0 endcov 100 \
        full_metal 1 guard 1 guard_type pwell \
        compatible {ppolyf_u_1k ppolyf_u_1k_6p0}}
}

proc gf180mcu::compute_ltot {parameters} {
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

proc gf180mcu::res_check {device parameters} {

    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    set snake 0
    set sterm 0.0
    set caplen 0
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

    # Diffusion resistors must satisfy diffusion-to-tap spacing of 20um.
    # Therefore the maximum of guard ring width or height cannot exceed 40um.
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
          } elseif {$xext > 40.0 && $nx > 1} {
         incr nx -1
          } elseif {$yext > 40.0} {
         set l 36.6
         puts -nonewline stderr "Diffusion resistor length must be < 36.6 um"
         puts stderr " to avoid tap spacing violation."
         dict set parameters l $l
          } elseif {$xext > 40.0} {
         set w 38.2
         puts -nonewline stderr "Diffusion resistor width must be < 38.2 um"
         puts stderr " to avoid tap spacing violation."
         dict set parameters w $w
          }
          } else {
          break
      }
       }
       if {$m != $origm} {
      puts stderr "Y repeat reduced to prevent tap distance violation"
      dict set parameters m $m
       }
       if {$nx != $orignx} {
      puts stderr "X repeat reduced to prevent tap distance violation"
      dict set parameters nx $nx
       }
    }
    gf180mcu::compute_ltot $parameters
    return $parameters
}

proc gf180mcu::nwell_check {parameters} {
    return [gf180mcu::res_check nwell $parameters]
}

proc gf180mcu::ppolyf_u_check {parameters} {
    return [gf180mcu::res_check ppolyf_u $parameters]
}

proc gf180mcu::npolyf_u_check {parameters} {
    return [gf180mcu::res_check npolyf_u $parameters]
}

proc gf180mcu::ppolyf_s_check {parameters} {
    return [gf180mcu::res_check rpp1s $parameters]
}

proc gf180mcu::npolyf_s_check {parameters} {
    return [gf180mcu::res_check rpp1s $parameters]
}

proc gf180mcu::nplus_u_check {parameters} {
    return [gf180mcu::res_check nplus_u $parameters]
}

proc gf180mcu::nplus_u_6p0_check {parameters} {
    return [gf180mcu::res_check nplus_u $parameters]
}

proc gf180mcu::pplus_u_check {parameters} {
    return [gf180mcu::res_check pplus_u $parameters]
}

proc gf180mcu::pplus_u_6p0_check {parameters} {
    return [gf180mcu::res_check pplus_u $parameters]
}

proc gf180mcu::rm1_check {parameters} {
    return [gf180mcu::res_check rm1 $parameters]
}

proc gf180mcu::rm2_check {parameters} {
    return [gf180mcu::res_check rm2 $parameters]
}

proc gf180mcu::rm3_check {parameters} {
    return [gf180mcu::res_check rm3 $parameters]
}

proc gf180mcu::rm4_check {parameters} {
    return [gf180mcu::res_check rm4 $parameters]
}

proc gf180mcu::rm5_check {parameters} {
    return [gf180mcu::res_check rm5 $parameters]
}

proc gf180mcu::ppolyf_u_1k_check {parameters} {
    return [gf180mcu::res_check ppolyf_u_1k $parameters]
}

proc gf180mcu::ppolyf_u_1k_6p0_check {parameters} {
    return [gf180mcu::res_check ppolyf_u_1k_6p0 $parameters]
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
