# LVS scope

The headless runner flattens GDS in memory, builds conductor islands, attaches
metal text ports, connects overlapping cuts and well taps, and compares a
bijection of extracted and reference nets. MOS source and drain may exchange.
Supported inputs are small flat subcircuits with one device per line,
literal w/l, vertical single-finger MOS (four terminals), horizontal rpoly
and regular rectangular MOM combs. See the rc example for the equivalent
width and length of a comb. No general SPICE elaboration, parasitics,
finger reduction or device matching by tolerance is provided.
