# Nominal RC estimate

[stack.json](stack.json) describes poly and M1 through M4 on a 1 nm database
grid. Use the PDK root as the value of `pa-verify pex --pdk`. The default
substrate is VSS. Capacitance is in fF, distances in micrometres and
resistance in ohms. The CT entry applies to poly contacts only.

The synthetic generator uses s = sqrt(180 / node_nm). Sheet, cut and area
terms scale by s from nominal teaching values, lateral terms by sqrt(s).
Overlap decreases with layer separation. The lateral search extends to
12 times each layer's spacing rule. These are illustrative values.

The stack excludes three device regions already represented in the schematic.

* OD intersecting PO removes the MOS channel from the poly estimate.
* RES (20/1) cuts PO between the resistor heads. This keeps the external
  nets separate and leaves the contact heads in the routing estimate.
* MOM (23/1) excludes M1 through M4 inside the capacitor footprint. The
  PCell permits any contiguous subset of these metals. The single marker
  does not encode which subset was selected.

Keep unrelated routing out of a MOM footprint, even on unused metals.
Place net labels on the external wires beyond the marker. The extractor
clips conductors before tracing nets, so a label inside the footprint
cannot identify the surviving wire. The rc sample labels vout at its via.
Retain the explicit capacitor and resistor in the schematic. Run this
example from the pack directory.

~~~sh
pa-verify pex --pdk . --gds backend/samples/rc.gds --schematic backend/laylark/app/rc.spi --mode rc --out ../rc-post.sp --json
~~~

For a multilayer MOM, extractors that clip only conductors may report
isolated cuts as unnamed nets. Check the omitted-net summary when using
a schematic. Diffusion, junctions and substrate networks need separate
models. This estimate is for routing experiments only.
