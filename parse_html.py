#!/usr/bin/env python3
"""Parse speaker_28day_plan.html and emit a Swift static-data file."""
import re
import json
from html.parser import HTMLParser
import html as html_module

SRC = "/Users/Prajakta.Patil/Downloads/speaker_28day_plan.html"
DST = "/Users/Prajakta.Patil/PsApps/Speak/Speak/Models/PlanData.swift"

with open(SRC) as f:
    raw = f.read()

# Strip HTML tags, preserve text content with separators
def text_of(html_fragment: str) -> str:
    # Replace <br> with newlines
    s = re.sub(r'<br\s*/?>', '\n', html_fragment, flags=re.IGNORECASE)
    # Strip all other tags
    s = re.sub(r'<[^>]+>', '', s)
    # Decode HTML entities
    s = html_module.unescape(s)
    # Collapse whitespace but keep \n
    s = re.sub(r'[ \t]+', ' ', s)
    s = re.sub(r' *\n *', '\n', s)
    return s.strip()

def swift_string(s: str) -> str:
    """Escape a string for a Swift literal using the """+""""""+""" raw form."""
    s = s.replace("\\", "\\\\").replace('"', '\\"')
    s = s.replace("\n", "\\n")
    return '"' + s + '"'

# ─── Parse warmup ───────────────────────────────────────────────────────────
warmup_steps = []
for m in re.finditer(
    r'<div class="wstep"><div class="wstep-num">(.*?)</div><div class="wstep-time">(.*?)</div><div class="wstep-name">(.*?)</div><div class="wstep-how">(.*?)</div></div>',
    raw, re.DOTALL
):
    warmup_steps.append({
        "num": text_of(m.group(1)),
        "time": text_of(m.group(2)),
        "name": text_of(m.group(3)),
        "how": text_of(m.group(4)),
    })

# ─── Parse 4 weeks ──────────────────────────────────────────────────────────
weeks = []
week_pattern = re.compile(
    r'<div class="week-section (w\d)-color">\s*<div class="week-header">\s*<div class="week-number">W(\d)</div>\s*<div class="week-info">\s*<h2>(.*?)</h2>\s*<p class="week-theme">(.*?)</p>\s*<div class="week-focus-tags">(.*?)</div>',
    re.DOTALL
)
for m in week_pattern.finditer(raw):
    num = int(m.group(2))
    title = text_of(m.group(3))
    theme = text_of(m.group(4))
    tags = [text_of(t) for t in re.findall(r'<span class="wft">(.*?)</span>', m.group(5))]
    weeks.append({"num": num, "color": m.group(1), "title": title, "theme": theme, "tags": tags})

# ─── Parse 28 days ──────────────────────────────────────────────────────────
days = []

# Find every day-card start position, then bound by the next day-card start (or end of file)
header_re = re.compile(
    r'<div class="day-card (dc-[\w]+)"[^>]*>\s*<div class="day-header-row">\s*<div class="day-num-col">(\d+)</div>\s*<div class="day-meta">\s*<div class="day-title-group">\s*<span class="day-name">(.*?)</span>\s*<span class="day-focus">(.*?)</span>\s*</div>',
    re.DOTALL
)
header_matches = list(header_re.finditer(raw))
print(f"Found {len(header_matches)} day headers")

class FakeMatch:
    def __init__(self, groups):
        self._groups = groups
    def group(self, n):
        return self._groups[n - 1]

day_blocks = []
for i, hm in enumerate(header_matches):
    start = hm.start()
    end = header_matches[i + 1].start() if i + 1 < len(header_matches) else len(raw)
    chunk = raw[start:end]
    body_m = re.search(r'<div class="day-body">(.*)', chunk, re.DOTALL)
    body = body_m.group(1) if body_m else ""
    day_blocks.append(FakeMatch([hm.group(1), hm.group(2), hm.group(3), hm.group(4), body]))

def parse_exercises(body: str) -> list:
    """Robust extractor that doesn't depend on closing-tag balance."""
    exs = []
    # Split by exercise opener
    parts = re.split(r'<div class="exercise">', body)
    for part in parts[1:]:
        min_m = re.search(r'<div class="ex-min">(\d+)</div>', part)
        if not min_m:
            continue
        minutes = int(min_m.group(1))

        name_m = re.search(r'<div class="ex-name">(.*?)</div>', part, re.DOTALL)
        name_html = name_m.group(1) if name_m else ""
        tag_m = re.search(r'<span class="ex-tag">(.*?)</span>', name_html)
        tag = text_of(tag_m.group(1)) if tag_m else ""
        name = text_of(re.sub(r'<span class="ex-tag">.*?</span>', '', name_html))

        desc_m = re.search(r'<div class="ex-desc">(.*?)</div>', part, re.DOTALL)
        desc = text_of(desc_m.group(1)) if desc_m else ""

        steps_m = re.search(r'<ul class="ex-steps">(.*?)</ul>', part, re.DOTALL)
        steps = []
        if steps_m:
            for li in re.finditer(r'<li>(.*?)</li>', steps_m.group(1), re.DOTALL):
                steps.append(text_of(li.group(1)))

        tip_m = re.search(r'<div class="ex-tip">(.*?)</div>', part, re.DOTALL)
        tip = text_of(tip_m.group(1)) if tip_m else ""

        exs.append({"min": minutes, "tag": tag, "name": name, "desc": desc, "steps": steps, "tip": tip})
    return exs

for m in day_blocks:
    day_class = m.group(1)  # dc-structure / dc-voice / etc.
    day_num = int(m.group(2))
    day_name = text_of(m.group(3))
    day_focus = text_of(m.group(4))
    body = m.group(5)
    why_m = re.search(r'<div class="day-why">(.*?)</div>', body, re.DOTALL)
    why = text_of(why_m.group(1)) if why_m else ""
    exs = parse_exercises(body)
    days.append({
        "num": day_num,
        "type": day_class.replace("dc-", ""),
        "name": day_name,
        "focus": day_focus,
        "why": why,
        "exercises": exs,
    })

# Sort by num just in case
days.sort(key=lambda d: d["num"])

# ─── Parse 5 rules ──────────────────────────────────────────────────────────
rules = []
for m in re.finditer(
    r'<div class="rule-box"><div class="rule-num">(\d+)</div><div class="rule-title">(.*?)</div><div class="rule-body">(.*?)</div></div>',
    raw, re.DOTALL
):
    rules.append({
        "num": int(m.group(1)),
        "title": text_of(m.group(2)),
        "body": text_of(m.group(3)),
    })

# ─── Cover ──────────────────────────────────────────────────────────────────
cover_h1 = re.search(r'<h1>(.*?)</h1>', raw, re.DOTALL).group(1)
cover_sub = re.search(r'<p class="cover-sub">(.*?)</p>', raw, re.DOTALL).group(1)
cover = {
    "title": text_of(cover_h1),
    "subtitle": text_of(cover_sub),
}

# ─── Emit Swift ─────────────────────────────────────────────────────────────
out = []
out.append("// AUTO-GENERATED from speaker_28day_plan.html — do not edit by hand.")
out.append("// Generated by parse_html.py")
out.append("import Foundation")
out.append("")
out.append("enum PlanData {")
out.append("")
out.append(f"    static let coverTitle = {swift_string(cover['title'])}")
out.append(f"    static let coverSubtitle = {swift_string(cover['subtitle'])}")
out.append("")

out.append("    static let warmupSteps: [WarmupStep] = [")
for s in warmup_steps:
    out.append("        WarmupStep(")
    out.append(f"            num: {swift_string(s['num'])},")
    out.append(f"            time: {swift_string(s['time'])},")
    out.append(f"            name: {swift_string(s['name'])},")
    out.append(f"            how: {swift_string(s['how'])}")
    out.append("        ),")
out.append("    ]")
out.append("")

out.append("    static let weeks: [WeekInfo] = [")
for w in weeks:
    tags = "[" + ", ".join(swift_string(t) for t in w["tags"]) + "]"
    out.append("        WeekInfo(")
    out.append(f"            num: {w['num']},")
    out.append(f"            colorTag: {swift_string(w['color'])},")
    out.append(f"            title: {swift_string(w['title'])},")
    out.append(f"            theme: {swift_string(w['theme'])},")
    out.append(f"            focusTags: {tags}")
    out.append("        ),")
out.append("    ]")
out.append("")

out.append("    static let days: [PlanDay] = [")
for d in days:
    out.append("        PlanDay(")
    out.append(f"            num: {d['num']},")
    out.append(f"            type: {swift_string(d['type'])},")
    out.append(f"            name: {swift_string(d['name'])},")
    out.append(f"            focus: {swift_string(d['focus'])},")
    out.append(f"            why: {swift_string(d['why'])},")
    out.append("            exercises: [")
    for i, ex in enumerate(d["exercises"]):
        steps = "[" + ", ".join(swift_string(s) for s in ex["steps"]) + "]"
        out.append("                PlanExercise(")
        out.append(f"                    id: \"d{d['num']}e{i+1}\",")
        out.append(f"                    minutes: {ex['min']},")
        out.append(f"                    name: {swift_string(ex['name'])},")
        out.append(f"                    tag: {swift_string(ex['tag'])},")
        out.append(f"                    desc: {swift_string(ex['desc'])},")
        out.append(f"                    steps: {steps},")
        out.append(f"                    tip: {swift_string(ex['tip'])}")
        out.append("                ),")
    out.append("            ]")
    out.append("        ),")
out.append("    ]")
out.append("")

out.append("    static let rules: [PlanRule] = [")
for r in rules:
    out.append("        PlanRule(")
    out.append(f"            num: {r['num']},")
    out.append(f"            title: {swift_string(r['title'])},")
    out.append(f"            body: {swift_string(r['body'])}")
    out.append("        ),")
out.append("    ]")
out.append("}")

with open(DST, "w") as f:
    f.write("\n".join(out) + "\n")

print(f"Wrote {DST}")
print(f"  Cover: {cover['title'][:50]}…")
print(f"  Warmup steps: {len(warmup_steps)}")
print(f"  Weeks: {len(weeks)}")
print(f"  Days: {len(days)}  (total exercises: {sum(len(d['exercises']) for d in days)})")
print(f"  Rules: {len(rules)}")
