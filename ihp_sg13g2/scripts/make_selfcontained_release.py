#!/usr/bin/env python3
"""Build one archive containing the PlainAnalog pack and full IHP source tree."""
from __future__ import annotations
import argparse, hashlib, json, os, stat, tarfile
from pathlib import Path

def main() -> None:
    ap = argparse.ArgumentParser(); ap.add_argument("--pack", type=Path, required=True); ap.add_argument("--upstream", type=Path, required=True); ap.add_argument("--out", type=Path, required=True); args = ap.parse_args()
    pack, upstream, output = args.pack.resolve(), args.upstream.resolve(), args.out.resolve(); output.parent.mkdir(parents=True, exist_ok=True)
    with tarfile.open(output, "w:gz", format=tarfile.PAX_FORMAT) as archive:
        _add_tree(archive, pack, "ihp_sg13g2")
        _add_tree(archive, upstream, "upstream/ihp_sg13g2")
    digest = hashlib.sha256(output.read_bytes()).hexdigest(); output.with_suffix(output.suffix + ".sha256").write_text(f"{digest}  {output.name}\n", encoding="ascii")
    upstream_info = json.loads((pack / "upstream.json").read_text(encoding="utf-8")); commit = upstream_info.get("fetch", {}).get("commit") or upstream_info.get("provenance", {}).get("pdk_commit")
    inventory = {"schema":"ihp-sg13g2-selfcontained-release/1", "pack":"ihp_sg13g2", "pack_path":"ihp_sg13g2", "upstream_path":"upstream/ihp_sg13g2", "upstream_commit":commit, "sha256":digest, "bytes":output.stat().st_size}
    output.with_suffix(output.suffix + ".json").write_text(json.dumps(inventory, indent=2) + "\n", encoding="utf-8"); print(json.dumps(inventory, indent=2))

def _normalize(info: tarfile.TarInfo) -> tarfile.TarInfo:
    info.mtime = 1767225600; info.uid = 0; info.gid = 0; info.uname = ""; info.gname = ""; return info

def _native(path: Path) -> str:
    """Return a Windows extended-length path for long source trees."""
    value = str(path)
    if os.name != "nt" or value.startswith("\\\\?\\"):
        return value
    if value.startswith("\\\\"):
        return "\\\\?\\UNC\\" + value[2:]
    return "\\\\?\\" + value

def _regular_target(path: Path) -> str | None:
    """Resolve a file or file symlink while retaining long-path access."""
    source = _native(path)
    try:
        info = os.stat(source, follow_symlinks=True)
    except OSError:
        return None
    if not stat.S_ISREG(info.st_mode):
        return None
    if os.path.islink(source):
        return os.path.realpath(source)
    return source

def _add_tree(archive: tarfile.TarFile, root: Path, arcroot: str) -> None:
    # Walk the extended-length spelling as well. A normal Windows walk stops
    # descending once the resolved junction path crosses MAX_PATH.
    root_native = Path(_native(root))
    for current, directories, files in os.walk(_native(root), followlinks=False):
        current_path = Path(current)
        relative = current_path.relative_to(root_native)
        if relative != Path('.'):
            info = archive.gettarinfo(_native(current_path), arcname=str(Path(arcroot) / relative).replace('\\', '/'))
            archive.addfile(_normalize(info))
        for name in files:
            path = current_path / name
            target = _regular_target(path)
            if target is None:
                continue
            rel = path.relative_to(root_native)
            # gettarinfo follows the resolved target so long-path symlinks are
            # published as usable regular files at their original archive path.
            info = archive.gettarinfo(target, arcname=str(Path(arcroot) / rel).replace('\\', '/'))
            with open(target, 'rb') as handle:
                archive.addfile(_normalize(info), handle)

if __name__ == "__main__": main()
