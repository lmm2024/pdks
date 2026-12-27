# PDK conversion procedure for coding agents

Run from the pack repository root. Use non-interactive commands and check
every exit code. All paths below are supplied by the operator or derived
from an assigned workspace. Never search unrelated home directories or
network shares for process data.

## Inputs

- RAW is a read-only directory containing authorized source material.
- WORK is an empty writable staging parent. For private work it must be
  outside every Git checkout, sync folder and public build tree.
- ID is a single new alphanumeric-led pack identifier. KIND is complete,
  adapter or synthetic. Use the selected process revision, metal stack,
  model corners and allowed toolchain. Record missing inputs as gaps.

The following shell examples assume RAW, WORK, ID and KIND have already
been set. PACK is the absolute local output path. Keep diagnostics in WORK.

## 1. Inspect without executing

List the source top level and the explicitly selected model, symbol,
technology and verification directories. Read licensing and version
metadata. Record file hashes, the active model section, layer-map revision,
DBU, grid and stack in a local-only ledger. Do not evaluate callbacks, source
shell scripts, load binary packages or follow external links during inventory.
If a source is unavailable or restricted, leave that capability external or
planned and continue independent work.

## 2. Create the pack and baseline

~~~sh
set -eu
PACK="$WORK/$ID"
python -B pdk.py init "$ID" --kind "$KIND" --out "$WORK" --json
python -B pdk.py check "$PACK" --hashes --json
~~~

The CLI creates WORK/ID and refuses to reuse it. For a resumed run use the
existing pack after checking its identity and inventory. The starter's strip
checks only the scaffolding. Its status must not be promoted as device coverage.

## 3. Collect reviewable drafts

Use actual inventoried filenames in place of the example relative names.
Pass only the chosen ASCII files. Omit --drf when absent. Use a fresh
staging folder on every conversion attempt.

~~~sh
python -B scripts/convert/spice.py "$RAW/models.lib" "$RAW/cells.spi" --out "$WORK/cells"
python -B scripts/convert/layers.py --techfile "$RAW/techfile" --layermap "$RAW/layermap" --drf "$RAW/display.drf" --out "$WORK/layers"
rnl check "$WORK/cells/frontend/symbols/symbols.rnl"
rnl check "$WORK/cells/frontend/symbols/example.sp"
laylark check "$WORK/layers/tech.lyk"
~~~

Inspect every warning. Confirm the .subckt terminal sequence, implicit pins,
primitive type and defaults, name collisions and corner-specific variants.
Treat inferred device orders and box graphics as drafts. The scanner does
not resolve includes, conditional netlists or proprietary syntax.
Check each stream pair against the active layer map. Inspect fallback
colors and duplicate mappings. An internal layer ID is not a stream number.

## 4. Integrate one capability at a time

1. Set ID, version, process fields, source record, distribution terms and
   license files. Validate pdk.json against schemas/pdk-v1.schema.json.
   Never copy private material to the public repository.
2. After review, move the staged devices.csv and frontend/symbols into
   PACK, replacing only starter data. Update package, version, count and pins
   from the converter output. Verify each model lookup and symbol binding.
3. Copy the reviewed tech.lyk and viewer.styles.json together to
   backend/laylark/tech. Mirror the style to backend/styles. Update the demo
   to reference real fields. Commit no assumed electrical layer mappings.
4. Add authorized model includes and a corner test. Resolve external
   dependencies through local bindings. For an adapter put overlay metadata
   in upstream.json and keep tracked notes outside excluded overlay trees.
5. Implement and test callbacks independently of layout. Compare valid,
   boundary and rejected inputs against the authorized reference. Verify
   total width, width per finger, multiplier and unit conversions explicitly.
6. Implement supported PCells from documented construction logic or use
   an authorized generator externally. Keep fixed masters distinct from
   parameterized devices. Never infer formulas from a few polygons. Verify
   geometry, shape counts, pins and connectivity before declaring support.
7. Add positive and negative physical checks. Declare only referenced files
   within the pack. Record layout assertion counts from full replay. Register
   verification cases only if the runner implements the documented CLI.
   Include a wiring fault and a parameter fault that must fail.

## 5. Gate and report

The tools gate executes local code. Review callbacks, simulation includes,
verification runners and references before invoking it. Keep the raw source
read-only. Inventory only files intended to remain in the private or public
pack. Review changed files before refreshing hashes.

~~~sh
python -B pdk.py hashes "$PACK" --write
python -B pdk.py check "$PACK" --tools --hashes --json > "$WORK/check.json"
python -c 'import json,sys; r=json.load(open(sys.argv[1])); sys.exit(0 if r["ok"] and all(x["ok"] and not x["warnings"] for x in r["results"]) else 1)' "$WORK/check.json"
~~~

Require completed builds, no unexpected violations, no unchecked or waived
assertions, independent replay, zero unexpected RNL diagnostics, validated
physical references and explicit model-corner results where applicable.
If a capability lacks a registered automated test, report that gap separately.
Placeholder packs must build in development mode and fail the production
gate. Never disable the gate to promote a placeholder.

Return the pack identifier, revision, tested options, model/port names,
entry modules, pass counts and unresolved limitations. Return public-safe
summaries only. Do not publish a private pack, raw dependency ledger,
design data or private log. Do not commit, push or upload unless authorized.
