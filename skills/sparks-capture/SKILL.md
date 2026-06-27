---
name: sparks-capture
description: Use when capturing a new idea into the Sparks system for long-term storage. Invoked by the sparky skill after session-vs-long-term confirmation, or directly via /sparks-capture.
---

<!-- version: 1.1.0 -->
<!-- System-wide version. Auto-stamped from VERSION by stamp-version.ps1 — manual edits here will be overwritten. -->

**System:** Sparks · Skills in this system: sparky · sparks-capture · sparks-board

# Sparks Capture

Guided idea capture flow for the **Sparks** system. Follows this sequence:
health check → next ID → seed → relationship pre-scan → questions → depth assessment → write files → confirm.

---

## Paths (hardcoded)

- Index: `E:\dev\claude\projects\sparks\INDEX.md`
- Ideas dir: `E:\dev\claude\projects\sparks\ideas\`

---

## Step 0 — Startup health check

<IMPORTANT>Run this BEFORE engaging with the user. If anything fails, stop and report the error.</IMPORTANT>

```powershell
# Check and create INDEX.md if missing
if (-not (Test-Path "E:\dev\claude\projects\sparks\INDEX.md")) {
    Set-Content -Path "E:\dev\claude\projects\sparks\INDEX.md" -Value @'
# Sparks — Idea Index

<!-- Total: 0 ideas -->
<!-- Last updated: 2026-01-01 -->
'@
}

# Check and create ideas\ directory if missing
if (-not (Test-Path "E:\dev\claude\projects\sparks\ideas")) {
    New-Item -ItemType Directory -Path "E:\dev\claude\projects\sparks\ideas" | Out-Null
}
```

---

## Step 1 — Determine next ID

Read `E:\dev\claude\projects\sparks\INDEX.md`. Extract all lines matching `^ID: IDEA-(\d+)`. Take the maximum number found, add 1, zero-pad to 3 digits. Use 4 digits if max ≥ 999. If no entries exist, assign `IDEA-001`.

---

## Step 2 — Seed

If the user already provided a description (in the message that triggered this skill), use it as the seed. Otherwise ask:

> "✨ What's the idea? Give me a sentence or two to start."

---

## Step 3 — Relationship pre-scan + category/tag harvest

<IMPORTANT>Do BOTH of these before asking the user any questions.</IMPORTANT>

Read the full contents of `E:\dev\claude\projects\sparks\INDEX.md`.

**a) Relationship scan:** Compare the seed title/description against all entries' Title, Summary, Tags fields (case-insensitive substring match). If potential matches are found, present them in a short text list BEFORE asking — then use `AskUserQuestion`.

**Single match found** — show the match in text, then use `AskUserQuestion`:
- question: "I found an existing spark that might overlap. What's the relationship?"
- header: "Relationship"
- options:
  - label: "Same idea / duplicate", description: "Handle as a duplicate — merge or link"
  - label: "Related", description: "New entry, linked to the existing one"
  - label: "Neither", description: "No relationship, continue fresh"

**Multiple matches found** — list all matches in text, then use `AskUserQuestion`:
- question: "Multiple existing sparks might overlap. How would you like to handle it?"
- header: "Relationships"
- options:
  - label: "One or more are duplicates", description: "I'll ask which ones next"
  - label: "Some are related", description: "New entry, I'll note the links"
  - label: "None are related", description: "Continue fresh"

If user picks "One or more are duplicates" and multiple matches exist: use a second `AskUserQuestion` listing each matched idea as a selectable option (up to 4 by modified date; "Other" allows typing an ID for additional matches). Once a specific idea is selected, proceed to **Duplicate/Overlap Handling**.

- **"Same idea / duplicate"** → go to **Duplicate/Overlap Handling** section below
- **"Related"** → note the relationship type and IDs; continue to Step 4
- **"Neither" / "None are related"** → continue to Step 4 with no pre-loaded relationships

If no matches found, skip the relationship prompt and proceed directly to Step 4.

**b) Category/tag harvest:** Extract all unique `Category:` values and all unique tags from `Tags:` lines across all entries. Store these for use in Step 4.

---

## Step 4 — Targeted questions

Use a **single `AskUserQuestion` call** with 3 questions (renders as 3 tabs). Do NOT ask these as text prompts.

**Q1 — Category** (single-select)

Before asking, auto-generate 3–4 short category labels by analysing the idea's content. If the index already has categories, surface the top 3 most-used + 1 freshly-generated suggestion. If the index is empty, generate all 4 from the idea.

Labels must be single clean nouns or short phrases (e.g. "Hardware", "Productivity", "Research") — no slash-separated dual names. Truncate any label longer than 40 chars.

- question: "Which category fits this idea best?"
- header: "Category"
- options: [3–4 auto-generated/harvested labels]
- (auto "Other" allows typing a custom category)

Reusing an existing category is preferred — it keeps search grouping coherent.

**Q2 — Tags** (multi-select)

Use the top 4 most-used tags harvested from the index. If fewer than 4 exist, fill remaining slots with inferred tags that fit the idea and the category chosen in Q1.

- question: "Which tags apply? (select all that fit)"
- header: "Tags"
- multiSelect: true
- options: [top 4 tags]
- (auto "Other" allows typing custom tags)

**Q3 — Project** (single-select)

Extract project names from `Project:` lines in the index (exclude "(none)"), dedup, sort by the `Modified:` date of their most recent entry, take the top 3.

- question: "Is this tied to a specific project?"
- header: "Project"
- options:
  - label: "Standalone idea", description: "Not tied to any specific project"
  - [up to 3 most-recently-modified project names from index]
- (auto "Other" allows typing a new or unlisted project name)

**Adaptive follow-up (text — after AskUserQuestion returns):**

Choose **one** follow-up text question based on what's been shared:
- Seed is thin (one short sentence): "💡 What's the core insight — what makes this different or valuable?"
- Seed is concrete with mechanics: "🎯 What would need to be true to act on this?"
- Relationships were found in Step 3: "🔗 Any other relationships to existing ideas I should note?"

**Stop at 3 questions total** (the AskUserQuestion counts as 1) unless the user is clearly engaged and volunteering substantial detail.

---

## Step 5 — Assess content depth (silent — do not tell the user)

After gathering the seed + question answers, assess whether the total information is **substantive**:

- **Substantive** = includes motivation or problem statement, has some description of how it works or what it does, more than 2–3 sentences total → **automatically proceed to full detail doc** (skip Step 6, go straight to Step 8)
- **Thin** = a brief title and one-liner only → offer the choice in Step 6

---

## Step 6 — Capture depth choice (thin content only)

Use `AskUserQuestion` — do NOT ask this as a text prompt:
- question: "How much detail do you want to capture right now?"
- header: "Capture depth"
- options:
  - label: "Quick entry — save now, flesh out later", description: "Minimal spark, status: draft-later"
  - label: "Full detail — let's go deep", description: "I'll ask follow-up questions to write a complete doc"

Default to **Quick entry** if the user is mid-session, non-committal, or doesn't respond.

**If user chooses "Full detail — let's go deep":**

Ask up to 10 questions adaptively. Do not ask all 10 if earlier answers already cover the ground. After ~5 questions (or when you feel you have enough for a complete detail doc), check in:

> "✅ I think I have a solid picture. Want to keep exploring, or shall I write this up?"

Question pool — pick and sequence based on what's already known:
1. What specific problem does this solve, and who experiences it?
2. What makes this different from existing solutions or approaches?
3. What's the simplest version of this that would still be valuable?
4. What are the hard technical or resource constraints?
5. What does this depend on — what needs to exist first?
6. What could go wrong, and how likely is that?
7. How would you know this worked? What does success look like?
8. Is this a one-time tool, an ongoing system, or something that evolves?
9. What's the most immediate next step if you were to act on this today?
10. Is there anything about this idea that feels uncertain or you'd want to challenge yourself on?

After the interview, show a brief section-by-section summary:
> "📋 Here's what I'll capture — does this look right?
> **Summary:** ...
> **Problem:** ...
> **Core Concept:** ...
> [etc.]"

Wait for confirmation before writing.

---

## Step 7 — Write index entry

Append to `E:\dev\claude\projects\sparks\INDEX.md` using `Add-Content`. Use this exact format (one blank line before the separator, fields each on their own line):

```
Add-Content -Path "E:\dev\claude\projects\sparks\INDEX.md" -Value "`n---`n`nID: IDEA-NNN`nTitle: <title>`nSummary: <1-2 sentence summary>`nCreated: <YYYY-MM-DD>`nModified: <YYYY-MM-DD>`nCategory: <category>`nTags: <tag1>, <tag2>`nProject: <project or (none)>`nStatus: <draft-later or full-detail>`nRelationships:`n- <type> <ID>`nDetail: <relative path or (none)>`nNotes: <one line or (none)>`n"
```

If there are no relationships, write `Relationships:` followed by `- (none)` on the next line.

Then update the header comments: read the file with `Get-Content`, replace `<!-- Total: N ideas -->` with the new count and `<!-- Last updated: YYYY-MM-DD -->` with today's date, write back with `Set-Content`.

---

## Step 8 — Write detail file (when applicable)

Create `E:\dev\claude\projects\sparks\ideas\IDEA-NNN-<slug>.md`.

**Slug rules:** title lowercased → spaces to hyphens → strip punctuation → truncate at 50 chars. If a file with that slug already exists, append `-2`.

Use this exact template, populated with everything gathered:

```markdown
# IDEA-NNN — <Title>

**ID:** IDEA-NNN
**Created:** YYYY-MM-DD
**Modified:** YYYY-MM-DD
**Category:** <category>
**Tags:** <tags>
**Project:** <project or (none)>
**Status:** full-detail

## Change Log

| Date | Change |
|------|--------|
| YYYY-MM-DD | Initial capture |

## Summary
<1-2 sentences>

## Problem / Motivation
<Why does this matter? What gap does it fill?>

## Core Concept
<What would this actually do or be?>

## Key Details
- <Specific mechanics, interactions, data shapes>

## Open Questions
- <Unresolved design choices or research needed>

## Relationships
- <type> IDEA-NNN: <brief reason>

## Next Steps / When to Revisit
<Trigger condition or prerequisite to acting on this>

## Capture History

### YYYY-MM-DD — Initial Capture
> <User's original words verbatim>
```

After writing, update the index entry's `Detail:` field and `Status:` field to reflect `full-detail` and the relative path.

---

## Step 9 — Confirm

Report concisely with emojis:

> "✅ Spark captured!
> **IDEA-NNN** — [Title]
> Status: [draft-later / full-detail]
> [if full-detail]: 📄 Detail doc: `ideas\IDEA-NNN-<slug>.md`
> [if relationships]: 🔗 Linked: [list]"

---

## Duplicate / Overlap Handling

Triggered when Step 3 identifies a confirmed duplicate, or the user says "that's the same as..." or "I think I had this before."

Show a brief text note — "🔗 **IDEA-00X** already covers similar ground: [brief description]." — then use `AskUserQuestion`:
- question: "What would you like to do?"
- header: "Duplicate found"
- options:
  - label: "Add to existing", description: "Append new points to that spark's detail doc"
  - label: "Create new spark", description: "New entry, linked to the existing one"
  - label: "Do nothing", description: "Drop it — keep in conversation only"
  - label: "↩ Go back", description: "Re-answer the relationship question"

"↩ Go back" loops back to the Step 3 relationship `AskUserQuestion` call so the user can change their answer.

Similarly, when showing the "pick which idea to add to" sub-question (multiple-match case), include "↩ Go back" as the 4th option to return to this duplicate question.

**Option A — Enhance existing:**
1. Read the existing detail doc. If there isn't one (Status: draft-later), create it first using the template, populated with what was originally captured.
2. Append under `## Capture History`:
   ```
   ---

   ### YYYY-MM-DD — Enhancement
   > <User's new input verbatim>
   ```
3. Add any new structured content to the relevant sections (Problem, Core Concept, Key Details, etc.). Do not delete existing content.
4. Add a row to the `## Change Log` table: `| YYYY-MM-DD | Enhanced: <brief description> |`
5. Update `Modified:` in the detail doc header.
6. Update `Modified:` in the index entry using read-replace-write (`Set-Content`). If Status was `draft-later`, also update it to `full-detail` and set the `Detail:` path.
7. Confirm: "✅ Added to **IDEA-00X**. The detail doc is ready for you to refine whenever you like."

**Option B — Create new:** Continue from Step 4. Pre-populate Relationships with the identified idea(s) as `overlaps IDEA-00X`.

**Option C — Do nothing:**
> "👍 No problem — nothing saved. Let me know if you change your mind."
End the flow.
