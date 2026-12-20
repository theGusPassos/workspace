#!/usr/bin/env python3
"""Fail when opencode.json is looser than settings.json's permission rules.

OpenCode has no sandbox, so it may be stricter than Claude, never looser.
"""
import json, os, re, sys
from fnmatch import fnmatchcase

REPO = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
HOME = os.path.expanduser("~")
claude = json.load(open(os.path.join(REPO, "settings.json")))["permissions"]
oc = json.load(open(os.path.join(REPO, "opencode.json")))["permission"]


def tilde(p):
    return "~" + p[len(HOME):] if p.startswith(HOME) else p


def decide(rules, value):
    # OpenCode applies the last matching rule; no match means ask.
    hit = "ask"
    for pat, effect in rules.items():
        if fnmatchcase(value, tilde(pat)):
            hit = effect
    return hit


def sample(pat):
    return re.sub(r"\*+", "x", pat)


def rules(kind, lst):
    return [m.group(1) for r in claude.get(lst, []) if (m := re.fullmatch(kind + r"\((.*)\)", r))]


def external(path):
    return path.startswith("~/") and not path.startswith(("~/projects/", "~/selfhost/"))


fails = []
for pat in rules("Read", "deny"):
    s = sample(pat)
    if decide(oc["read"], s) != "deny":
        fails.append(f"read {s}: Claude denies {pat}")
    if external(s) and decide(oc["external_directory"], s) != "deny":
        fails.append(f"external_directory {s}: Claude denies {pat}")

for pat in rules("Edit", "deny"):
    s = sample(pat)
    if decide(oc["edit"], s) != "deny":
        fails.append(f"edit {s}: Claude denies {pat}")

for pat in rules("Edit", "ask"):
    s = sample(pat)
    if decide(oc["edit"], s) == "allow":
        fails.append(f"edit {s}: Claude asks for {pat}")

for cmd in rules("Bash", "ask") + rules("Bash", "deny"):
    s = sample(cmd.replace(":*", " x"))
    if decide(oc["bash"], s) == "allow":
        fails.append(f"bash {s}: Claude asks for or denies {cmd}")

allowed = [tilde(os.path.expanduser(c.removesuffix(":*"))) for c in rules("Bash", "allow")]
for pat, effect in oc["bash"].items():
    s = tilde(sample(pat))
    if effect == "allow" and not any(s.startswith(a) for a in allowed):
        fails.append(f"bash {pat}: allowed in OpenCode, not in Claude")

for f in fails:
    print("FAIL", f)
print(f"{len(fails)} failures")
sys.exit(1 if fails else 0)
