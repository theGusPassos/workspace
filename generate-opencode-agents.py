#!/usr/bin/env python3
"""Generate opencode-agents/ from agents/ (the single source).

The body is copied verbatim. Only the frontmatter changes: Claude Code's `model`
aliases (sonnet/opus) aren't valid OpenCode IDs, so they're mapped; `tools`
becomes `permissions` deny rules; `name` is dropped (OpenCode derives it from the
filename).
"""

from pathlib import Path

ROOT = Path(__file__).resolve().parent
SRC = ROOT / "agents"
OUT = ROOT / "opencode-agents"

MODEL = {
    "sonnet": "opencode/claude-sonnet-5-5",
    "opus": "opencode/claude-opus-5-5",
    "haiku": "opencode/claude-haiku-5-5",
}


def grab(frontmatter: str, key: str) -> str:
    for line in frontmatter.splitlines():
        if line.startswith(key + ":"):
            return line.split(":", 1)[1].strip()
    return ""


def convert(path: Path) -> None:
    frontmatter, body = path.read_text().split("---\n", 2)[1:]
    description = grab(frontmatter, "description")
    model = grab(frontmatter, "model")
    tools = grab(frontmatter, "tools")

    out = ["---\n", f'description: "{description}"\n', "mode: subagent\n"]
    if model in MODEL:
        out.append(f"model: {MODEL[model]}\n")

    permissions = []
    if tools and "Edit" not in tools and "Write" not in tools:
        permissions.append("edit")
    if tools and "Skill" not in tools:
        permissions.append("skill")
    if permissions:
        out.append("permissions:\n")
        for action in permissions:
            out.append(f'  - action: {action}\n    resource: "*"\n    effect: deny\n')

    out.append("---\n")
    out.append(body)
    (OUT / path.name).write_text("".join(out))


OUT.mkdir(exist_ok=True)
for path in sorted(SRC.glob("*.md")):
    convert(path)
