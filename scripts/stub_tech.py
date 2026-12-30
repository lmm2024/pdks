"""Read the declaration subset of Laylark without executing the implementation."""
from __future__ import annotations

import ast
import hashlib
import json
import re
from pathlib import Path, PurePosixPath

ROOT = "backend/laylark/stub"
VIRTUAL = 60000


def require(ok, message):
    if not ok:
        raise ValueError(message)


def module(name):
    require(isinstance(name, str) and re.fullmatch(r"(?:[a-zA-Z0-9_-]+/)*[a-zA-Z0-9_-]+\.lyk", name),
            "Expected a relative Laylark module name")
    return name


def annotation(node):
    if node is None:
        return ""
    # Annotations can name public types, never expressions or literals.
    value = ast.unparse(node)
    require(re.fullmatch(r"[A-Za-z][\w\[\], |]*", value, re.ASCII), "Unsupported type annotation")
    return value


def signature(method):
    a = method.args
    require(not (a.posonlyargs or a.vararg or a.kwarg) and a.args and a.args[0].arg == "self",
            f"Unsupported method signature: {method.name}")
    args = [(v.arg, annotation(v.annotation), False, i >= len(a.args) - len(a.defaults))
            for i, v in enumerate(a.args)]
    args += [(v.arg, annotation(v.annotation), True, d is not None)
             for v, d in zip(a.kwonlyargs, a.kw_defaults)]
    return args, annotation(method.returns)


def is_call(node, name):
    return isinstance(node, ast.Call) and isinstance(node.func, ast.Name) and node.func.id == name


def is_abstract(node):
    return any(isinstance(x, ast.Name) and x.id == "abstract" for x in node.decorator_list)


class Interface:
    """Flatten the concrete implementation chain and retain the public abstract base graph."""

    def __init__(self, root, entry, name=None):
        self.root = Path(root).resolve()
        self.entry = module(entry)
        self.modules = {}
        self.layers = {}
        self.methods = {}
        self.abstract = {}
        self.visited = set()
        self.pairs = set()
        _, classes = self.parse(self.entry)
        concrete = [k for k, v in classes.items() if not k.startswith("_") and not is_abstract(v)]
        if name is None and len(concrete) == 1:
            name = concrete[0]
        require(name in concrete, "Expected one public technology class or an explicit laylark_class")
        self.name = name
        self.bases = self.visit(self.entry, name)
        require(self.layers and self.methods, "An empty technology is not a usable interface")
        # Include literal layers in auxiliary modules, even outside the inheritance chain.
        for file in self.root.rglob("*.lyk"):
            self.parse(file.relative_to(self.root).as_posix())

    def parse(self, path):
        if path in self.modules:
            return self.modules[path]
        file = (self.root / module(path)).resolve()
        require(self.root in file.parents, "Module escapes the technology root")
        tree = ast.parse(file.read_bytes(), filename=path)
        imports, classes = {}, {}
        for n in ast.walk(tree):
            if is_call(n, "layer"):
                require(len(n.args) in (1, 2) and not n.keywords, "Expected literal layer pairs")
                pair = [ast.literal_eval(x) for x in n.args]
                require(all(type(x) is int for x in pair), "Expected integer layers")
                self.pairs.add((pair[0], pair[1] if len(pair) == 2 else 0))
        for stmt in tree.body:
            if isinstance(stmt, ast.ClassDef):
                classes[stmt.name] = stmt
            elif isinstance(stmt, ast.Expr) and is_call(stmt.value, "load"):
                call = stmt.value
                target = str(PurePosixPath(path).parent / ast.literal_eval(call.args[0]))
                for item in call.args[1:]:
                    key = ast.literal_eval(item)
                    imports[key] = target, key
                for kw in call.keywords:
                    imports[kw.arg] = target, ast.literal_eval(kw.value)
        self.modules[path] = imports, classes
        return imports, classes

    def visit(self, path, name):
        imports, classes = self.parse(path)
        cls = classes[name]
        if (path, name) in self.visited:
            return [name] if is_abstract(cls) else []
        self.visited.add((path, name))
        bases = []
        for base in cls.bases:
            if base.id != "BaseTech":
                bases.extend(self.visit(*imports.get(base.id, (path, base.id))))
        if is_abstract(cls):
            self.abstract[name] = (path, bases)
        for item in cls.body:
            if isinstance(item, ast.FunctionDef) and not item.name.startswith("_") and item.name != name:
                self.methods[item.name] = signature(item)
            if not isinstance(item, (ast.Assign, ast.AnnAssign)):
                continue
            target = item.targets[0] if isinstance(item, ast.Assign) else item.target
            key, value = target.id, item.value
            if key.startswith("_"):
                continue
            if is_call(value, "layer"):
                self.layers[key] = 1
            elif isinstance(value, ast.Name) and value.id in self.layers:
                self.layers[key] = value.id
            elif isinstance(value, ast.Tuple) and value.elts and all(is_call(x, "layer") for x in value.elts):
                self.layers[key] = len(value.elts)
        return [name] if is_abstract(cls) else bases

    def digest(self):
        data = [self.entry, self.name, self.bases, list(self.abstract.items()), self.layers, self.methods]
        return hashlib.sha256(json.dumps(data, sort_keys=True).encode()).hexdigest()

    def render(self, process, pins):
        parent = PurePosixPath(self.entry).parent
        header = "from __future__ import laylark_0_2\n\n"
        modules = {}
        lines = [header.rstrip(), ""]
        for name, (path, bases) in self.abstract.items():
            require(PurePosixPath(path).parent == parent and path != self.entry,
                    "Abstract interfaces must be in sibling modules")
            modules.setdefault(path, header)
            for base in bases:
                require(self.abstract[base][0] == path, "Cross-module abstract bases need a dedicated profile")
            modules[path] += f'@abstract\nclass {name}({", ".join(bases) or "BaseTech"}):\n    pass\n\n'
        for name in self.bases:
            sibling = PurePosixPath(self.abstract[name][0]).name
            lines.append(f'load("{sibling}", "{name}")')
        lines += ["", f'class {self.name}({", ".join(self.bases) or "BaseTech"}):',
                  f'    dbu = {process["dbu_nm"]} * nm', f'    grid = {process["grid_nm"]} * nm']
        number = VIRTUAL
        for key, kind in self.layers.items():
            if isinstance(kind, str):
                rhs = kind
            else:
                values = [f"layer({number+i}, {VIRTUAL})" for i in range(kind)]
                number += kind
                rhs = values[0] if kind == 1 else "(" + ", ".join(values) + ")"
            lines.append(f"    {key} = {rhs}")
        require(number <= 65536, "Virtual layer range exhausted")
        for name, (args, returns) in self.methods.items():
            formals = []
            keyword = False
            for key, hint, kw, optional in args:
                if kw and not keyword:
                    keyword = True
                    formals.append("*")
                arg = key + (": " + hint if hint else "")
                if optional:
                    # Only optionality is contractual. Never carry a source expression across.
                    default = {"num": "1", "int": "1", "str": '""', "tuple": "()",
                               "bool": "False", "dict": "{}", "list": "[]"}.get(hint, "None")
                    arg += "=" + default
                formals.append(arg)
            lines.append("")
            if returns == "Structure":
                lines.append(f'    @cell(name="Stub_{name}_{{arg_hash()}}")')
            result = " -> " + returns if returns else ""
            lines.append(f'    def {name}({", ".join(formals)}){result}:')
            if returns != "Structure":
                body = {"num": "return 1", "Region": "return region()", "dict": "return {}",
                        "tuple": "return ()"}.get(returns, "pass")
                lines.append("        " + body)
                continue
            terms = pins.get(name, [])
            for i, term in enumerate(terms):
                layer = "l_m2" if term.upper() == "G" and "l_m2" in self.layers else "l_m1"
                if layer not in self.layers:
                    layer = next(k for k, v in self.layers.items() if v == 1)
                lines.append(f'        place(pin("{term}", layer=self.{layer}, '
                             f'shape=box(({2*i}, 0), ({2*i+1}, 1))))')
            lines.append(f"        set_bbox(box((0, 0), ({max(10, len(terms)*2)}, 2)))")
        modules[self.entry] = "\n".join(lines) + "\n"
        return modules
