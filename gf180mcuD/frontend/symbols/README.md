# gf180mcuD — RNL 0.4 Symbol Library

Converted from upstream `open_pdks` / `gf180mcu_fd_pr` Xschem device symbols into
RNL 0.4 (`pdk-gf180mcud` v0.1). Preserves visible terminal names and pin ordering
(`73` symbols, `213` logical pins). Implicit bulk terminals are not fabricated as
extra graphic pins.

## Verification

Run from this directory:

```sh
rnl check symbols.rnl
rnl check example.sp
```

## Usage in SPICE Netlists

Place the header record immediately after the SPICE title line (adjust `path` relative
to your netlist):

```spice
* @RNL(type="header") { @VERSION("0.4"); @USE-PACKAGE(name="pdk-gf180mcud", version="0.1", path="symbols.rnl"); }
```

See [`catalog.json`](catalog.json) for per-cell `model`, `selectors`, `symbol`,
`terminals`, `order`, and pin coordinates. When multiple device variants share a model
name, select the desired symbol explicitly with `@SET-SYMBOL`.
