# mock130 provenance

The public [OpenPDK snapshot](https://github.com/ted-team/openpdk/tree/ae7bd2d86f2cc6803fd210ce6a4a7c18d21b459b/pdks/mock130)
and its MIT SDK supply the layer pairs, display packets, rule table, nominal supply (with the SDK
default for mini), dimensions and device geometry. See LICENSE.openpdk.
The shared implementation ports the layout equations into Laylark and adds
explicit body access, tap generation, routing and connectivity.

PlainAnalog supplies independent synthetic BSIM3 curves, the R/C mapping,
symbols, callbacks, examples and limited physical checks under LICENSE.
The ngspice parameters are teaching choices, not the upstream transistor cards.
No measurements or manufacturing qualification are implied.
