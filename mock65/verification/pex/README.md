# Nominal RC estimate

[stack.json](stack.json) describes poly and M1 through M4 on a 1 nm database
grid. Use the PDK root as the value of `pa-verify pex --pdk`. The default
substrate is VSS. Capacitance is in fF, distances in micrometres and
resistance in ohms. The CT entry applies to poly contacts only.

The synthetic generator uses s = sqrt(180 / node_nm). Sheet, cut and area
terms scale by s from nominal teaching values, lateral terms by sqrt(s).
Overlap decreases with layer separation. The lateral search extends to
12 times each layer's spacing rule. These are illustrative values.

The OD and PO intersection is excluded from PO so intrinsic gate charge
stays in the transistor model. Check labels and split poly segments before
using an annotated netlist. Diffusion resistance, junctions, resistor bodies,
intentional capacitors and substrate networks require separate device modeling.
For passives, check for overlap with explicit circuit capacitors. This
estimate is for routing experiments and has no manufacturing qualification.
