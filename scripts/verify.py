#!/usr/bin/env python3
"""Clean Lake build, then strict source validation and a kernel dependency audit."""
import hashlib
import re
import subprocess
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DECL = re.compile(r"^(?:private )?(?:theorem|lemma)\s+(\w+)", re.M)
SCOPE = re.compile(r"^(namespace|section|end)(?: ([\w.]+))?$")
FORBIDDEN = re.compile(r"\b(?:sorry|admit|sorryAx|native_decide)\b|^\s*(?:axiom|opaque)\s+", re.M)
ALLOWED = {"propext", "Classical.choice", "Quot.sound"}


def run(*args, capture=False):
    print("+", " ".join(map(str, args)), flush=True)
    out = subprocess.run(args, check=True, cwd=ROOT, text=True,
                         stdout=subprocess.PIPE if capture else None,
                         stderr=subprocess.STDOUT if capture else None)
    if capture:
        print(out.stdout, end="", flush=True)
    return out.stdout


def declarations(source):
    stack = []
    for line in source.splitlines():
        m = SCOPE.fullmatch(line)
        if m:
            kind, name = m.groups()
            if kind == "end":
                _, expected = stack.pop()
                assert name == expected, (name, expected)
            else:
                stack.append((kind, name))
        d = DECL.match(line)
        if d:
            yield ".".join([name for kind, name in stack if kind == "namespace"] + [d[1]])
    assert not stack, stack


def main():
    if not __debug__:
        raise SystemExit("Run verification without Python optimization.")
    run("lean", "--version")
    run("lake", "--version")
    run("lake", "clean")
    run("lake", "build")
    files = sorted((ROOT / "Harness").glob("*.lean"))
    names = []
    root_text = (ROOT / "Harness.lean").read_text(encoding="utf-8")
    for path in files:
        rel = path.relative_to(ROOT).as_posix()
        assert f"import Harness.{path.stem}" in root_text, rel
        source = path.read_text(encoding="utf-8")
        # The source style puts declarations at column 1. Reject unapproved
        # constructs as a separate check; transitive audit below is authoritative.
        scan = re.sub(r"/-.*?-/", "", source, flags=re.S)
        scan = re.sub(r"--[^\n]*", "", scan)
        assert not FORBIDDEN.search(scan), rel
        names.extend(declarations(scan))
        run("lake", "env", "lean", "-DwarningAsError=true", rel)
    audit = ROOT / "Audit.lean"
    commands = re.findall(r"^#print axioms (\S+)$", audit.read_text(encoding="utf-8"), re.M)
    assert sorted(commands) == sorted(names) and len(names) == len(set(names)), "Update Audit.lean."
    output = run("lake", "env", "lean", "-DwarningAsError=true", "Audit.lean", capture=True)
    seen = {}
    for line in output.splitlines():
        m = re.fullmatch(r"'([^']+)' (does not depend on any axioms|depends on axioms: \[([^]]*)\])", line)
        if not m:
            continue
        name, _, deps = m.groups()
        seen[name] = set(deps.split(", ")) if deps else set()
        assert seen[name] <= ALLOWED, (name, seen[name])
    assert set(seen) == set(names), (set(names) - set(seen), set(seen) - set(names))
    print(f"Audited {len(seen)} theorems; {sum(not xs for xs in seen.values())} axiom-free.")
    print("Dependency counts:", dict(sorted(Counter(x for xs in seen.values() for x in xs).items())))
    print("Source SHA-256:")
    for p in [ROOT / "lean-toolchain", ROOT / "lakefile.toml", ROOT / "lake-manifest.json",
              ROOT / "Harness.lean", *files, audit]:
        print(hashlib.sha256(p.read_bytes()).hexdigest(), p.relative_to(ROOT).as_posix())


if __name__ == "__main__":
    main()
