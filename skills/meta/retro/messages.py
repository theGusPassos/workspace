#!/usr/bin/env python3
"""Print the user's typed messages from a project's Claude Code sessions in the last N days.

Usage: messages.py [days] [project dir, default: cwd]"""
import glob, json, os, sys, time

days = float(sys.argv[1]) if len(sys.argv) > 1 else 7
cutoff = time.time() - days * 86400
# Claude Code stores a project's sessions under its path with "/" and "." turned into "-".
project_dir = os.path.abspath(os.path.expanduser(sys.argv[2])) if len(sys.argv) > 2 else os.getcwd()
project = project_dir.replace("/", "-").replace(".", "-")
base = os.path.join(os.environ.get("CLAUDE_CONFIG_DIR", os.path.expanduser("~/.claude")), "projects", project)

files = sorted((f for f in glob.glob(os.path.join(base, "*.jsonl")) if os.path.getmtime(f) >= cutoff), key=os.path.getmtime)
if not files:
    sys.exit(f"No sessions in {base} in the last {days:g} days.")

SKIP = ("<command", "<local-command", "<task-notification", "<bash-", "<system-reminder", "Caveat:",
        "This session is being continued")
for f in files:
    out = []
    for line in open(f, encoding="utf-8"):
        try:
            d = json.loads(line)
        except ValueError:
            continue
        if d.get("type") != "user" or d.get("isSidechain") or d.get("isMeta"):
            continue
        c = d.get("message", {}).get("content")
        if isinstance(c, list):
            c = " ".join(x.get("text", "") for x in c if isinstance(x, dict) and x.get("type") == "text")
        if not isinstance(c, str) or not c.strip() or c.lstrip().startswith(SKIP):
            continue
        out.append(f"[{d.get('timestamp', '')[:16]}] {c.strip()[:1200]}")
    if out:
        print(f"\n===== session {os.path.basename(f)[:8]} ({len(out)} messages) =====")
        print("\n".join(out))
