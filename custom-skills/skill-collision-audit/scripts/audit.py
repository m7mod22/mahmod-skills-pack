#!/usr/bin/env python3
"""Audit installed agent skills for overlap and quality problems.

Reports: (1) skills whose descriptions overlap heavily (likely trigger collisions),
(2) the same skill name present in several folders, (3) description problems
(too long, too short, no 'use when' trigger). Read-only: changes nothing.

Usage: python3 audit.py [--threshold 0.30] [folder ...]
Default folders: ~/.gemini/config/skills and ~/.gemini/antigravity/skills
"""
import argparse
import math
import re
from collections import Counter
from pathlib import Path

DEFAULT_ROOTS = [Path.home() / ".gemini/config/skills", Path.home() / ".gemini/antigravity/skills"]
# Words that appear in nearly every skill description and carry no signal.
STOP = set("""a an the and or of to in on for with is are be by as at it this that these those from
use used using when whenever before after any all you your user users can will should must not no
skill skills agent agents code project work task tasks need needs make making build building
create creating write writing new existing one every each also into out up about than then if
""".split())


def frontmatter(text):
    m = re.match(r"^---\s*\n(.*?)\n---", text, re.S)
    if not m:
        return "", ""
    fields, key = {}, None
    for line in m.group(1).splitlines():
        km = re.match(r"^([A-Za-z0-9_-]+):\s*(.*)$", line)
        if km and not line.startswith((" ", "\t")):
            key = km.group(1)
            fields[key] = km.group(2).strip()
        elif key:
            fields[key] += " " + line.strip()
    clean = lambda s: re.sub(r"^[>|][-+]?\s*", "", s).strip("\"' ")
    return clean(fields.get("name", "")), clean(fields.get("description", ""))


def tokens(text):
    words = re.findall(r"[a-z][a-z0-9-]{2,}", text.lower())
    return Counter(w for w in words if w not in STOP)


def cosine(a, b):
    common = set(a) & set(b)
    num = sum(a[w] * b[w] for w in common)
    den = math.sqrt(sum(v * v for v in a.values())) * math.sqrt(sum(v * v for v in b.values()))
    return num / den if den else 0.0, sorted(common, key=lambda w: -(a[w] * b[w]))[:6]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("folders", nargs="*", type=Path)
    ap.add_argument("--threshold", type=float, default=0.30, help="overlap score 0-1 to report")
    args = ap.parse_args()
    roots = args.folders or DEFAULT_ROOTS

    skills, seen = [], {}
    for root in roots:
        if not root.is_dir():
            continue
        for d in sorted(p for p in root.iterdir() if p.is_dir()):
            f = d / "SKILL.md"
            if f.is_file():
                name, desc = frontmatter(f.read_text(encoding="utf-8", errors="replace"))
                name = name or d.name
                skills.append((name, desc, root))
                seen.setdefault(name, []).append(root)

    print(f"Scanned {len(skills)} skills in {len([r for r in roots if r.is_dir()])} folder(s).\n")

    dups = {n: r for n, r in seen.items() if len(r) > 1}
    print(f"== Duplicates (same name in several folders): {len(dups)} ==")
    for n, rs in sorted(dups.items()):
        print(f"  {n}: " + ", ".join(str(r) for r in rs))

    uniq = {}
    for name, desc, root in skills:
        uniq.setdefault(name, (desc, root))
    names = sorted(uniq)
    vec = {n: tokens(uniq[n][0]) for n in names}
    pairs = []
    for i, a in enumerate(names):
        for b in names[i + 1:]:
            score, shared = cosine(vec[a], vec[b])
            if score >= args.threshold:
                pairs.append((score, a, b, shared))
    pairs.sort(reverse=True)
    print(f"\n== Possible trigger collisions (overlap >= {args.threshold}): {len(pairs)} ==")
    for score, a, b, shared in pairs:
        print(f"  {score:.2f}  {a}  <->  {b}   [shared: {', '.join(shared)}]")

    print("\n== Description problems ==")
    problems = 0
    for n in names:
        desc = uniq[n][0]
        issues = []
        if not desc:
            issues.append("no description (the agent can't decide when to use it)")
        else:
            if len(desc) > 1024:
                issues.append(f"too long ({len(desc)} chars; many hosts cap at 1024)")
            if len(desc) < 40:
                issues.append("very short / vague")
            if not re.search(r"\b(use when|use for|use this|use before|use after|triggers?)\b", desc, re.I):
                issues.append("no clear 'use when...' trigger")
        if issues:
            problems += 1
            print(f"  {n}: " + "; ".join(issues))
    if not problems:
        print("  none")


if __name__ == "__main__":
    main()
