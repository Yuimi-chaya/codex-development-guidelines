"""Check a release tree or regenerate both bundled policy assets (Python 3.10+)."""
import argparse
import re
from pathlib import Path
from urllib.parse import unquote, urlsplit

import yaml

ROOT = Path(__file__).resolve().parents[1]
SKILLS = ROOT / "skills"
NOTES = SKILLS / "maintain-development-notes"
ADOPT = SKILLS / "adopt-agent-policy"
TAG = r"\[([A-Z]+-\d{3})\]"
LINK = re.compile(r"\[[^\]\n]*\]\(([^)\n]+)\)")


def require(condition, message):
    if not condition:
        raise ValueError(message)


def read(path):
    text = path.read_text(encoding="utf-8")
    require(text.strip() and not text.startswith("\ufeff"), f"Empty or BOM: {path}")
    return text


class UniqueLoader(yaml.SafeLoader):
    def construct_mapping(self, node, deep=False):
        mapping = super().construct_mapping(node, deep)
        require(len(mapping) == len(node.value), f"Duplicate key at {node.start_mark}")
        return mapping


def metadata(text, source):
    try:
        result = yaml.load(text, Loader=UniqueLoader)
        require(isinstance(result, dict), "Expected a mapping")
        return result
    except (yaml.YAMLError, ValueError) as error:
        raise ValueError(f"{source}: {error}") from error


def check_skill(folder):
    entry = folder / "SKILL.md"
    text = read(entry)
    header, _, body = text.removeprefix("---\n").partition("\n---\n")
    require(text.startswith("---\n") and body.strip(), f"Missing header or body: {entry}")
    meta = metadata(header, entry)
    require(meta.get("name") == folder.name, f"Wrong skill name: {entry}")
    desc = meta.get("description")
    require(isinstance(desc, str) and 0 < len(desc.strip()) <= 1024, f"Bad description: {entry}")
    ui_path = folder / "agents/openai.yaml"
    ui = metadata(read(ui_path), ui_path)
    interface = ui.get("interface")
    require(isinstance(interface, dict), f"Missing interface: {ui_path}")
    for key in ("display_name", "short_description", "default_prompt"):
        value = interface.get(key)
        require(isinstance(value, str) and value.strip(), f"Bad {key}: {ui_path}")
    require(25 <= len(interface["short_description"]) <= 64, f"Bad short description: {ui_path}")
    require(re.search(r"\$" + re.escape(folder.name) + r"(?![\w-])", interface["default_prompt"]),
            f"Prompt must invoke {folder.name}")
    policy = ui.get("policy")
    require(isinstance(policy, dict) and isinstance(policy.get("allow_implicit_invocation"), bool),
            f"Bad invocation flag: {ui_path}")
    if folder == NOTES:
        schema = "references/note-schema.md"
        read(folder / schema)
        require(schema in LINK.findall(body), f"Link {schema} from {entry}")


def check_links():
    # The repository uses inline Markdown links. Keep each installed Skill self-contained.
    for base in (ROOT, ROOT / "docs", ROOT / "examples", ROOT / "reference", ROOT / "references",
                 ROOT / "workflows", ROOT / "tests", NOTES, ADOPT):
        for path in (base.glob("*.md") if base == ROOT else base.rglob("*.md")):
            for href in LINK.findall(read(path)):
                url = urlsplit(href)
                if url.scheme or url.netloc or not url.path:
                    continue
                target = (path.parent / unquote(url.path)).resolve()
                limit = base if base in (NOTES, ADOPT) else ROOT
                require(target.is_relative_to(limit) and target.exists(), f"{path} -> {href}")


def assets():
    catalog = read(ROOT / "references/rule-catalog.md")
    rows = re.findall(r"^\| ([A-Z]+-\d{3}) \| (\d+|-) \| ([\w-]+) \| (active|deprecated) \|", catalog, re.M)
    require(rows and len({row[0] for row in rows}) == len(rows), "Missing or duplicate catalog IDs")
    active = {}
    for key, number, module, state in rows:
        if state == "active":
            active[key] = number
            require(key in read(ROOT / f"references/modules/{module}.md"), f"{module} lacks {key}")
    require(active, "No active rules")
    order = None
    for suffix, lang in [("", "en"), (".zh-CN", "zh-CN")]:
        source = ROOT / f"reference/AGENTS{suffix}.md"
        text = read(source)
        seen = {}
        for number, line in re.findall(r"^(\d+)\. (.+)$", text, re.M):
            ids = re.findall(TAG, line)
            require(ids, f"Missing ID: {source} rule {number}")
            for key in ids:
                require(key not in seen, f"Repeated {key}: {source}")
                seen[key] = number
        require(seen and seen == active, f"Catalog mismatch: {source} {set(seen.items()) ^ set(active.items())}")
        require(order is None or order == list(seen), "Bilingual ID order differs")
        order = list(seen)
        clean = re.sub(r"^(\d+\. )(?:\[[A-Z]+-\d{3}\] )+", r"\1", text, flags=re.M)
        require(not re.search(TAG, clean), f"Unexpected tag: {source}")
        yield ADOPT / f"assets/runtime-policy.{lang}.md", clean


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--write", action="store_true", help="regenerate just the bundled assets")
    args = parser.parse_args()
    outputs = list(assets())
    for path, expected in outputs:
        if args.write:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(expected.encode())
        require(read(path) == expected, f"Stale {path}. Run scripts/policy.py --write")
    for folder in (ADOPT, NOTES):
        check_skill(folder)
    for file in ("README.md", "README.zh-CN.md", "LICENSE", "CHANGELOG.md"):
        read(ROOT / file)
    check_links()
    print("Policy assets, catalog IDs, Skill packages and local links passed.")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError) as error:
        raise SystemExit(str(error)) from error
