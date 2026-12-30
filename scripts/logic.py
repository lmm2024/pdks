"""Common pin order, CMOS networks and digital views for the small logic library."""
import json


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes((text.rstrip() + "\n").encode("utf8"))


FUNCTIONS = {
    "INV_X1": ("A", "~A"), "INV_X2": ("A", "~A"), "INV_X4": ("A", "~A"),
    "BUF_X1": ("A", "A"), "BUF_X2": ("A", "A"),
    "NAND2": ("A B", "~(A & B)"), "NAND3": ("A B C", "~(A & B & C)"),
    "NOR2": ("A B", "~(A | B)"), "NOR3": ("A B C", "~(A | B | C)"),
    "AND2": ("A B", "A & B"), "OR2": ("A B", "A | B"),
    "XOR2": ("A B", "A ^ B"), "XNOR2": ("A B", "~(A ^ B)"),
    "MUX2": ("A B S", "S ? B : A"), "DFF": ("D CLK", None),
    "DFFR": ("D CLK RESET_B", None), "DLATCH": ("D GATE", None),
    "TIEHI": ("", "1'b1"), "TIELO": ("", "1'b0"),
    "TAP": ("", None), "FILL": ("", None),
}


def pins(part):
    inputs = FUNCTIONS[part][0].split()
    outputs = [] if part in ("TAP", "FILL") else ["Q" if part.startswith("D") else "Y"]
    return inputs, outputs


def ports(part):
    ins, outs = pins(part)
    return ins + outs + ["VDD", "VSS"]


def network(part):
    # Flatten static CMOS NAND/NOR networks into one ordered list of transistors.
    devices = []
    seq = 0

    def internal():
        nonlocal seq
        seq += 1
        return f"n{seq}"

    def stage(kind, out, *inputs, drive=1):
        series = "pch" if kind == "nor" else "nch"
        last = out
        for i, gate in enumerate(inputs):
            to = internal() if i + 1 != len(inputs) else ("VDD" if series == "pch" else "VSS")
            for model, supply in [("nch", "VSS"), ("pch", "VDD")]:
                d, s = (last, to) if model == series else (out, supply)
                devices.append((model, d, gate, s, drive))
            last = to

    def inv(a, y, drive=1):
        stage("inv", y, a, drive=drive)

    def latch(d, en, q, reset=None):
        db, set_b, clear_b, qb = [internal() for _ in range(4)]
        inv(d, db)
        control = [reset] if reset else []
        stage("nand", set_b, d, en, *control)
        stage("nand", clear_b, db, en)
        stage("nand", q, set_b, qb)
        stage("nand", qb, clear_b, q, *control)

    if part.startswith("INV"):
        inv("A", "Y", int(part[-1]))
    elif part.startswith("BUF"):
        inv("A", "a_b")
        inv("a_b", "Y", int(part[-1]))
    elif part.startswith(("NAND", "NOR")):
        stage(part[:-1].lower(), "Y", *pins(part)[0])
    elif part in ("AND2", "OR2"):
        stage("nand" if part == "AND2" else "nor", "mid", "A", "B")
        inv("mid", "Y")
    elif part in ("XOR2", "XNOR2"):
        stage("nand", "ab", "A", "B")
        stage("nand", "left", "A", "ab")
        stage("nand", "right", "B", "ab")
        stage("nand", "Y" if part == "XOR2" else "xor", "left", "right")
        if part == "XNOR2":
            inv("xor", "Y")
    elif part == "MUX2":
        inv("S", "sn")
        stage("nand", "left", "A", "sn")
        stage("nand", "right", "B", "S")
        stage("nand", "Y", "left", "right")
    elif part in ("DFF", "DFFR"):
        reset = "RESET_B" if part == "DFFR" else None
        inv("CLK", "ckb")
        latch("D", "ckb", "master", reset)
        latch("master", "CLK", "Q", reset)
    elif part == "DLATCH":
        latch("D", "GATE", "Q")
    elif part.startswith("TIE"):
        inv("VSS" if part == "TIEHI" else "VDD", "Y")
    return devices


def verilog(part):
    ins, outs = pins(part)
    header = ["input " + p for p in ins] + ["output " + ("reg " if part.startswith("D") else "") + p for p in outs]
    header += ["inout VDD", "inout VSS"]
    body = {"DFF": "always @(posedge CLK) Q <= D;",
            "DFFR": "always @(posedge CLK or negedge RESET_B) Q <= !RESET_B ? 1'b0 : D;",
            "DLATCH": "always @* if (GATE) Q <= D;"}.get(part)
    if body is None and outs:
        body = "assign Y = " + FUNCTIONS[part][1] + ";"
    return "module " + part + "(" + ", ".join(header) + ");\n" + (("  " + body + "\n") if body else "") + "endmodule\n"


def symbols(dest, node, *, include_example=True):
    pkg = "logic-" + node.lower()
    lines = ['@RNL(type="header") {', '  @VERSION("0.4");', f'  @PACKAGE(name="{pkg}", version="1.0");']
    body = []
    example = ["* Logic package smoke drawing",
               f'* @RNL(type="header") {{ @VERSION("0.4"); @USE-PACKAGE(name="{pkg}", version="1.0", path="symbols.rnl"); }}']
    positions = []
    for i, part in enumerate(FUNCTIONS):
        ins, outs = pins(part)
        lines.append(f'  @DEVICE(name="*", model="{part}", terminals={json.dumps(ports(part))});')
        body.append(f"  ${part} = @DEFINE-SYMBOL {{")
        for j, key in enumerate(ins):
            y = len(ins) - 1 - 2*j
            body.extend([f'    %{key} = (-6, {y}) @PIN(terminal="{key}", direction="left");',
                         f'    @LINE {{(-6, {y}) (-4, {y})}};'])
        for key in outs:
            body.extend([f'    %{key} = (6, 0) @PIN(terminal="{key}", direction="right");',
                         '    @LINE {(4, 0) (6, 0)};'])
        body += ['    %VDD = (0, 5) @PIN(terminal="VDD", direction="up");',
                 '    %VSS = (0, -5) @PIN(terminal="VSS", direction="down");',
                 '    @LINE {(0, 5) (0, 3)};', '    @LINE {(0, -5) (0, -3)};',
                 '    @LINE {(-4, 3) (4, 3) (4, -3) (-4, -3) (-4, 3)};',
                 f'    ? @TEXT("{part}", key="function", halign="middle") => @PLACE(0, 0);',
                 '  };',
                 f'  # @SELECT-INSTANCE(model="{part}", recursive=true) => @SET-SYMBOL ${part};']
        example.append(f"X{i} " + " ".join(f"{x}{i}" for x in ports(part)) + " " + part)
        positions.append(f"*   #X{i} @PLACE({i % 5 * 32}, {-(i // 5) * 24});")
    write(dest/"symbols.rnl", "\n".join(lines+["}", "@RNL {"]+body+["}"]))
    if include_example:
        write(dest/"example.sp", "\n".join(example+["* @RNL {"]+positions+["* }", ".end"]))
    write(dest/"cells.v", "// Technology-independent functional models. No delays.\n"+"\n".join(map(verilog, FUNCTIONS)))
    return pkg
