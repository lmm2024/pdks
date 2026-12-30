# gf180mcuD nominal interconnect

[stack.json](stack.json) uses the open gf180mcuD stack and the nominal
[KPEX technology table](https://github.com/iic-jku/kpex/blob/5180f83e48cf36fec330e1067001fbc0ccbb32e6/scripts/gen_tech_pb/gf180mcuD.py)
with the corresponding nominal base capacitance data. The
`foundry-published` category refers to the open process data. Sidewall
fits and this reduced model are estimates without signoff qualification.

* Conductors run from Poly2 to Metal5 (5LM, 11K).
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
* Remove Metal4 under the overlap of FuseTop (75/0) and CAP_MK (117/5)
  for the variant D option B MIM. The top plate and its vias are separate
  from Metal4. Requiring the capacitor marker avoids clipping unrelated
  FuseTop regions. The Metal5 routing pad stays in the estimate.
  Keep the explicit capacitor in the schematic and label its access wires
  outside the plate. This geometric mask covers the regular PCell geometry.
* RES_MK (110/5) cuts Poly2. The five metal resistor markers (110/11
  through 110/15) each cut just the corresponding routing metal on 5LM.
  Diffusion and well resistors are outside this interconnect stack.
  Keep the explicit resistor in the schematic. Contacts and routing on
  the two ends remain available to RC extraction.

From the pack directory, run the following example.

~~~sh
pa-verify pex --pdk . --gds stdcells/gds/gf180mcu_fd_sc_mcu7t5v0__inv_1.gds --mode rc --out ../gf180mcuD-inv.sp --json
~~~
