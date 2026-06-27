---
name: sparks-board
description: Use when showing or searching the Sparks idea board. Invoked by the sparky skill for SHOW or SEARCH intent, or directly via /sparks-board. Triggers include "show me my ideas", "show sparks", "what's in sparks", "my sparks", "ideas about X", "search sparks for X", "any ideas on X".
---

<!-- version: 1.1.0 -->
<!-- System-wide version. Auto-stamped from VERSION by stamp-version.ps1 — manual edits here will be overwritten. -->

**System:** Sparks · Skills in this system: sparky · sparks-capture · sparks-board

# Sparks Board

Show and search the **Sparks** idea index. Three modes: SHOW (recent ideas), SEARCH-BROAD (keyword across all projects), SEARCH-SPECIFIC (keyword within a project).

---

## Paths (hardcoded)

- Index: `E:\dev\claude\projects\sparks\INDEX.md`
- Ideas dir: `E:\dev\claude\projects\sparks\ideas\`

---

## Step 0 — Startup health check

Verify `E:\dev\claude\projects\sparks\INDEX.md` exists before proceeding.

```powershell
if (-not (Test-Path "E:\dev\claude\projects\sparks\INDEX.md")) {
    Set-Content -Path "E:\dev\claude\projects\sparks\INDEX.md" -Value @'
# Sparks — Idea Index

<!-- Total: 0 ideas -->
<!-- Last updated: 2026-01-01 -->
'@
    Write-Host "Created empty INDEX.md"
}
```

---

## Step 1 — Detect mode

| User says | Mode |
|-----------|------|
| "show", "list", "my sparks", "idea board", no search terms | **SHOW** |
| "ideas about X", "find sparks on X", "any ideas for X", "search sparks" (with terms) | **SEARCH-BROAD** |
| "ideas about X for [project]", "X ideas in [project]", "X for [project]" | **SEARCH-SPECIFIC** |

---

## SHOW mode

Read `E:\dev\claude\projects\sparks\INDEX.md`. Parse all entries (blocks between `---` separators that contain `ID:` fields). Sort by `Modified:` date descending. Display the most recent 20 in this compact format:

```
📋 Your Sparks (sorted by last modified)

IDEA-002 · 2026-06-20 · [AI/Tooling] · full-detail
**Observability dashboard for multi-agent pipelines**
Tags: observability, agents · Project: (none)
A unified dashboard showing per-agent step traces, token spend, and error rates.
🔗 related-to IDEA-001 · child-of IDEA-003

IDEA-001 · 2026-06-17 · [AI/Tooling] · draft-later
**Token-efficient log streaming for Claude agents**
Tags: claude, streaming · Project: job-search-bot
Stream state diffs instead of full payloads to cut token overhead.
🔗 related-to IDEA-002
```

Omit the `🔗` line if Relationships is `(none)`.

If total > 20:
> "📋 Showing 20 of N sparks (sorted by last modified). Full index: `E:\dev\claude\projects\sparks\INDEX.md`"

If index is empty:
> "📋 Your Sparks board is empty. Say 'I have a new idea' to capture your first spark! ✨"

---

## SEARCH-BROAD mode

Search across these fields of every entry (all comparisons **case-insensitive**):
- `Title`
- `Summary`
- `Tags`
- `Category`
- `Notes`

Match = any field contains the search term as a substring.

Sort results by: **best match relevance first** (title match > tag match > summary/notes match), then by `Modified` date descending within each relevance tier.

Display matching entries in the same compact SHOW format, prefixed with:
> "🔍 Found N sparks matching '[query]':"

**After results — cross-project callout:**
- If results include entries from multiple different projects: "💡 Some of these are tied to specific projects — want me to filter by project?"
- If results include both project-specific AND project-less entries: "💡 X of these results are specifically in [project] context — want those only?"

**No results:**
> "🔍 No sparks found matching '[query]'. Want to capture this as a new idea? ✨"

---

## SEARCH-SPECIFIC mode

Same as SEARCH-BROAD but apply a **Project field filter first** (case-insensitive match on the project name/slug mentioned by the user).

Show filtered results first:
> "🔍 Found N sparks matching '[query]' in [project]:"

Then add at the end:
> "💡 There are also N broader results not filtered by project — want to see those too?"

(Only show the broader offer if broader results actually exist beyond the filtered set.)

---

## Token cost gate for detail-file search

<IMPORTANT>ALWAYS show this warning before reading any detail files. Never read detail files without explicit user confirmation — even if the user's original message implied a deep search.</IMPORTANT>

Trigger this gate when:
- User says "search everything", "look in the full docs", "deep search", "search the details"
- The index results are clearly insufficient to answer a specific question and detail files would help

Count the number of detail files in `E:\dev\claude\projects\sparks\ideas\` using:
```powershell
(Get-ChildItem -Path "E:\dev\claude\projects\sparks\ideas\" -Filter "*.md").Count
```

Then show:
> "⚠️ **Token warning:** Searching detail files means reading N additional documents. This could consume a significant number of tokens depending on how detailed your sparks are.
>
> How would you like to proceed?
> **(A)** Index search only — searches Title, Summary, Tags, Category, Notes (fast, low cost)
> **(B)** Full detail search — reads all N detail documents (thorough, higher token cost)
> **(C)** Cancel"

Only read detail files if the user explicitly chooses **B**.

When doing a full detail search (B): read each file under `E:\dev\claude\projects\sparks\ideas\` one at a time and match the search terms against all content. Present results in the same compact format, noting the match location (e.g., "matched in Key Details section").
