# sky130A nominal interconnect

[stack.json](stack.json) uses the open sky130A stack and the nominal
[KPEX technology table](https://github.com/iic-jku/kpex/blob/5180f83e48cf36fec330e1067001fbc0ccbb32e6/scripts/gen_tech_pb/sky130A.py)
with the corresponding nominal base capacitance data. The
`foundry-published` category refers to the open process data. Sidewall
fits and this reduced model are estimates without signoff qualification.

* Conductors run from poly via li1 to met5.
  Only the poly contact is modeled at the bottom. All routing vias are
  included. The database unit is 1 nm. VSS is the default substrate name.
* Sheet and cut data convert milliohms to ohms. Substrate area, substrate
  fringe and conductor-pair overlaps convert aF to fF. For a full facing
  pair, lateral fF per micrometre at spacing S is K / (S + offset) / 1000.
  Use the stack's nominal spacing, an 8 um interaction distance and
  the engine's distance scaling. This reduction omits explicit shielding,
  process corners, and detailed edge integration.
* Exclude the active/poly intersection from the poly estimate. Channel
  capacitance belongs in the MOS models. Confirm net labels, split poly
  and body ties in the application. Diffusion, wells, special resistors
  and capacitor plates are outside the routing model.
* Remove met3 under capm (89/44) and met4 under capm2 (97/44). These
  markers identify the two MIM options in the LVS deck. The routing pad
  above each plate stays in the estimate. This also keeps the top-plate
  vias from shorting to the bottom metal during extraction.
  Keep the explicit capacitor in the schematic and label its access wires
  outside the plate. This geometric mask covers the regular PCell geometry.
* The resistor markers 66/13 through 72/13 cut only their respective
  conductors (poly, li1 and met1 through met5). Diffusion (65/20) is
  outside this stack, so its 65/13 marker does not cut routing layers.
  Keep the explicit resistor in the schematic. Contacts and routing on
  the two ends remain available to RC extraction.

From the pack directory, run the following example.

~~~sh
pa-verify pex --pdk . --gds stdcells/gds/sky130_fd_sc_hd__inv_1.gds --mode rc --out ../sky130A-inv.sp --json
~~~
