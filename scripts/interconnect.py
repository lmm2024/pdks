"""Shared RC schema and synthetic defaults for the teaching packs."""
from itertools import combinations


def stack(node, layers, cuts, overlaps, active, source):
    rows = []
    for name, pair, label, sheet, area, fringe, lateral, spacing, halo in layers:
        row = dict(name=name, gds=pair, r_sheet_ohm_sq=sheet, c_area_fF_um2=area,
                   c_fringe_fF_um=fringe, c_lateral_fF_um_at_min_s=lateral,
                   min_space_um=spacing, max_coupling_dist_um=halo)
        if label:
            row["label_gds"] = label
        rows.append(row)
    assert len(cuts) == len(rows) - 1
    return dict(schema="plain-analog-pex-stack/1", pdk_id=node, source=source,
                dbu_um=0.001, substrate_net="VSS", layers=rows,
                vias=[dict(name=name, gds=pair, lower=rows[i]["name"],
                           upper=rows[i+1]["name"], r_via_ohm=resistance)
                      for i, (name, pair, resistance) in enumerate(cuts)],
                overlaps=[dict(lower=lo, upper=hi, c_overlap_fF_um2=area)
                          for lo, hi, area in overlaps],
                exclude_device_regions=[dict(op="and", layers=[active, rows[0]["name"]],
                                             apply_to=[rows[0]["name"]])])


def synthetic(spec):
    node, gds = spec["id"], spec["layers"]
    scale = (180 / int(node[4:])) ** 0.5
    names = ["PO", "M1", "M2", "M3", "M4"]
    layers = []
    for i, name in enumerate(names):
        spacing = spec["rules"][name + ".S"][-1]
        layers.append((name, gds[name], gds[name],
                       round([9, .085, .080, .055, .034][i] * scale, 6),
                       round([.102, .031, .018, .011, .007][i] * scale, 6),
                       [.050, .037, .034, .031, .030][i],
                       round([.055, .072, .078, .09, .103][i] * scale**.5, 6),
                       spacing, round(spacing * 12, 6)))
    cuts = [(name, gds[name], round(r * scale, 6))
            for name, r in zip(("CT", "V1", "V2", "V3"), (8, 4.5, 3.2, 2.1))]
    overlaps = [(names[i], names[j], round(.049 * scale / (j-i), 6))
                for i, j in combinations(range(5), 2)]
    data = stack(node, layers, cuts, overlaps, gds["OD"], "synthetic-scaled")
    # Each MOM can use any contiguous metal range, including M1 alone.
    # RES interrupts the poly strip between the two contact heads.
    data["exclude_device_regions"].extend([
        dict(gds=gds["MOM"], apply_to=names[1:]),
        dict(gds=gds["RES"], apply_to=["PO"]),
    ])
    return data


def extra_views():
    return dict(
        pex=dict(status="ready", tool="pa-verify", runner="pa-verify-pex",
                 entries=["verification/pex/stack.json", "verification/pex/README.md"],
                 notes="Nominal 2.5D interconnect estimate. See the stack notes for exclusions."),
        stdcells=dict(status="ready", tool="Laylark 0.2 / RNL 0.4 / SPICE", cell_count=21,
                      entries=["stdcells/" + f for f in (
                          "catalog.json", "README.md", "cells.sp", "cells.v", "symbols.rnl",
                          "example.sp", "cells.lyk", "eval-config.json")],
                      notes="21 portable names including two physical cells. See catalog.json for GDS and pin order."))
