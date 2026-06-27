# ✨ Sparks — Idea Capture System for Claude Code

**Sparks** is a personal idea management system that runs inside [Claude Code](https://claude.ai/code). It lets you capture, browse, and search ideas without leaving your coding session.

---

## 💡 How it works

When you say **"I have an idea"** (or any trigger phrase), Claude Code automatically invokes **Sparky** — a friendly front-door persona that routes your request:

**Capturing an idea:**
- **Save to Sparks** → guided capture flow with category, tags, and project context. Sparky auto-suggests categories based on your idea, lets you pick tags from existing ones, and optionally walks you through a deep-detail interview to produce a full structured document.
- **This session only** → the idea stays in the conversation and is immediately acted on. Nothing is written to disk.

**Finding ideas:**
- Ask "show me my ideas" to browse your board, sorted by most recently modified.
- Ask "ideas about X" or "search sparks for X" to search across titles, summaries, tags, categories, and notes.
- Ask "X ideas in [project]" to scope a search to a specific project.
- For a deeper search across full detail documents, Sparky will warn you of the token cost before proceeding.

---

## 🗣️ Trigger phrases

| What you say | What happens |
|---|---|
| `I have a new idea`, `I had an idea`, `spark this`, `capture this`, `add to sparks` | Opens capture flow |
| `show me my ideas`, `show sparks`, `what's in sparks`, `my sparks` | Shows the idea board |
| `ideas about X`, `search sparks for X`, `any ideas on X` | Searches the board |

---

## 🗂️ How ideas are stored

### Index file
[`INDEX.md`](INDEX.md) is the master list of all ideas. Every captured idea gets an entry:

```
ID: IDEA-001
Title: A clear title for the idea
Summary: One or two sentence description.
Created: 2026-06-17
Modified: 2026-06-17
Category: Hardware
Tags: cooking, device, kitchen
Project: (none)
Status: draft-later
Relationships:
- (none)
Detail: (none)
Notes: (none)
```

**Fields:**
- `ID` — Sequential identifier (`IDEA-001`, `IDEA-002`, ...)
- `Category` — Single clean label auto-suggested by the LLM from the idea content
- `Tags` — Comma-separated. Selected from existing tags or inferred from the idea
- `Project` — Which project this idea belongs to, or `(none)`
- `Status` — `draft-later` (quick entry) or `full-detail` (has a detail doc)
- `Relationships` — Links to related ideas (`related-to IDEA-002`, `child-of IDEA-003`, etc.)
- `Detail` — Relative path to the detail doc, or `(none)`

### Detail files
Full-detail ideas get a dedicated file in [`ideas/`](ideas/). Each file follows a standard template with sections: Summary, Problem/Motivation, Core Concept, Key Details, Open Questions, Relationships, Next Steps, and a Capture History log.

---

## 📁 Repo structure

```
sparks/
├── skills/                  # Skill source files (dev here, deploy to global store)
│   ├── sparky/SKILL.md      # Front-door persona + routing
│   ├── sparks-capture/      # Guided idea capture flow
│   └── sparks-board/        # Board display and search
├── ideas/                   # Full-detail idea documents (personal data)
├── INDEX.md                 # Master idea index (personal data)
├── VERSION                  # System version (single source of truth)
├── stamp-version.ps1        # Stamp VERSION into all skill files
├── deploy.ps1               # Deploy skills to global Claude Code store
├── CHANGELOG.md             # Version history
├── .gitignore
└── README.md
```

---

## 🚀 Deploy skills

Skills are developed in this repo and deployed to the Claude Code global skills store (`~/.claude/skills/`) when ready.

```powershell
# Preview what would be deployed
.\deploy.ps1 -DryRun

# Deploy all skills
.\deploy.ps1
```

After deploying, **start a new Claude Code session** to pick up the changes — the running session loaded skill files at startup and won't see updates mid-session.

**Verify the deployed version** by asking Claude: *"What version of the Sparky skill are you running?"*

---

## 🔢 Versioning

The system uses a **single version** shared across all skills — they are always deployed together.

The canonical version lives in [`VERSION`](VERSION). Each skill file contains a matching comment for reference:

```
<!-- version: 1.1.0 -->
```

**To bump the version:**
1. Edit `VERSION` with the new number
2. Add a CHANGELOG entry
3. Run `.\stamp-version.ps1` — writes the new version into all skill files

The version comment in each skill file is written by `stamp-version.ps1` and should not be edited by hand.

SEMVER: patch for wording/fixes, minor for new behaviour, major for flow restructure.

---

## 🤝 Contributing

1. Edit skill files under `skills/`
2. Edit `VERSION` to bump the system version (SEMVER)
3. Add a CHANGELOG entry
4. Run `.\stamp-version.ps1` to write the new version into all skill files
5. Run `.\deploy.ps1 -DryRun` to preview
6. Run `.\deploy.ps1` to copy skill files to the global store
7. Start a new Claude Code session and test

### Skill file format

Each `SKILL.md` starts with YAML frontmatter:

```yaml
---
name: skill-name
description: One-line description — this is what Claude reads to decide when to invoke the skill.
---
```

The description is the most important part — it must list trigger phrases precisely to ensure reliable auto-invocation.

---

## 🔒 Personal data note

`INDEX.md` and the `ideas/` folder contain your personal idea data. They are included in this repo for backup purposes. If you prefer to keep them private, add them to `.gitignore` before pushing.
