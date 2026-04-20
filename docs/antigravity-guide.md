# Caveman for Antigravity — User Guide

> **why use many token when few do trick**

This guide explains how to install, use, and manage caveman skills with [Antigravity](https://github.com/AntimatterAI/antigravity), Google DeepMind's AI coding assistant.

---

## Table of Contents

- [What is Caveman?](#what-is-caveman)
- [Quick Start](#quick-start)
- [Installation](#installation)
  - [Install to a Project](#install-to-a-project)
  - [What Gets Installed](#what-gets-installed)
  - [Updating Skills](#updating-skills)
  - [Uninstalling](#uninstalling)
- [Skills Reference](#skills-reference)
  - [caveman — Terse Communication Mode](#caveman--terse-communication-mode)
  - [caveman-commit — Commit Message Generator](#caveman-commit--commit-message-generator)
  - [caveman-review — Code Review Comments](#caveman-review--code-review-comments)
  - [caveman-compress — File Compression](#caveman-compress--file-compression)
- [How It Works](#how-it-works)
- [Configuration](#configuration)
- [FAQ](#faq)
- [Troubleshooting](#troubleshooting)

---

## What is Caveman?

Caveman makes your AI coding agent respond in compressed, caveman-style prose — cutting **~75% of output tokens** while keeping full technical accuracy. Instead of:

> "Sure! I'd be happy to help you with that. The issue you're experiencing is most likely caused by your authentication middleware not properly validating the token expiry."

You get:

> "Bug in auth middleware. Token expiry check use `<` not `<=`. Fix:"

Same fix. 75% less word. Brain still big.

---

## Quick Start

```bash
# 1. Clone caveman (if you haven't already)
git clone https://github.com/JuliusBrussee/caveman.git
cd caveman

# 2. Install into your project
./scripts/antigravity-install.sh /path/to/your/project

# 3. Open Antigravity in your project and say:
#    /caveman
```

That's it. One rock. Done.

---

## Installation

### Install to a Project

From the caveman repository root, run:

```bash
./scripts/antigravity-install.sh /path/to/your/project
```

Example:

```bash
./scripts/antigravity-install.sh ~/projects/my-nextjs-app
./scripts/antigravity-install.sh ~/projects/my-python-api
./scripts/antigravity-install.sh ~/projects/personal-website
```

The installer will:
1. Create `.caveman/skills/` in your project
2. Copy 4 skill files into it
3. Create or update `AGENTS.md` with `@file` references
4. Create or update `GEMINI.md` with `@file` references
5. Add `.caveman/` to `.gitignore` (unless you pass `--no-gitignore`)

#### Options

| Flag | Description |
|------|-------------|
| `--no-gitignore` | Don't add `.caveman/` to `.gitignore`. Use this if you want the skills committed to your repo. |
| `--uninstall` | Remove caveman skills from the project |
| `--help` | Show help |

### What Gets Installed

After installation, your project looks like this:

```
your-project/
├── AGENTS.md              ← Updated with @file references
├── GEMINI.md              ← Updated with @file references
├── .caveman/
│   └── skills/
│       ├── caveman.md          ← Core terse mode
│       ├── caveman-commit.md   ← Commit message generator
│       ├── caveman-review.md   ← Code review comments
│       └── caveman-compress.md ← File compression
├── .gitignore             ← .caveman/ added
└── ... your project files
```

The `AGENTS.md` and `GEMINI.md` files contain a marked block like:

```markdown
# >>> caveman skills
@./.caveman/skills/caveman.md
@./.caveman/skills/caveman-commit.md
@./.caveman/skills/caveman-review.md
@./.caveman/skills/caveman-compress.md
# <<< caveman skills
```

Antigravity reads these `@file` references and loads the skill content as user rules into its system prompt.

### Updating Skills

Re-run the installer. It's idempotent — running it again on the same project will overwrite the skill files with the latest versions and update the references cleanly:

```bash
# Pull latest caveman
cd /path/to/caveman && git pull

# Re-install into your project
./scripts/antigravity-install.sh /path/to/your/project
```

### Uninstalling

```bash
./scripts/antigravity-install.sh /path/to/your/project --uninstall
```

This removes:
- The `.caveman/` directory and all skill files
- The caveman reference block from `AGENTS.md` and `GEMINI.md`
- The `.caveman/` entry from `.gitignore`

If `AGENTS.md` or `GEMINI.md` are empty after cleanup, they are deleted automatically.

---

## Skills Reference

All skills are **dormant by default**. They are loaded into Antigravity's context but do nothing until you explicitly activate them. This keeps your normal Antigravity experience unchanged until you want caveman.

### caveman — Terse Communication Mode

**Activate:** `/caveman` or "caveman mode" or "talk like caveman" or "less tokens"
**Deactivate:** "stop caveman" or "normal mode"

Once activated, caveman persists for the entire conversation. Every response will be terse. The agent drops articles, filler, pleasantries, and hedging while keeping all technical substance exact.

#### Intensity Levels

| Level | Trigger | What it does |
|-------|---------|-------------|
| **Lite** | `/caveman lite` | No filler, keep grammar. Professional but tight |
| **Full** | `/caveman` or `/caveman full` | Default. Drop articles, fragments OK. Classic caveman |
| **Ultra** | `/caveman ultra` | Maximum compression. Abbreviate everything. Telegraphic |
| **Wenyan-Lite** | `/caveman wenyan-lite` | Semi-classical Chinese. Grammar intact, filler gone |
| **Wenyan-Full** | `/caveman wenyan` | Full 文言文. Maximum classical terseness |
| **Wenyan-Ultra** | `/caveman wenyan-ultra` | Extreme ancient compression |

#### Examples

| Level | Response to "Why React component re-render?" |
|-------|---------------------------------------------|
| Lite | "Your component re-renders because you create a new object reference each render. Wrap it in `useMemo`." |
| Full | "New object ref each render. Inline object prop = new ref = re-render. Wrap in `useMemo`." |
| Ultra | "Inline obj prop → new ref → re-render. `useMemo`." |

#### Auto-Clarity

Caveman automatically drops terse mode for:
- Security warnings (these must be unambiguous)
- Irreversible action confirmations (data deletion, etc.)
- Multi-step sequences where fragments could be misread
- When you ask for clarification

Normal clarity resumes automatically after the critical section, then caveman continues.

---

### caveman-commit — Commit Message Generator

**Activate:** `/caveman-commit` or "write a commit" or "commit message"

Generates a terse Conventional Commits message for your staged changes. **One-shot** — runs once and returns to normal mode.

#### Output Format

```
<type>(<scope>): <imperative summary>

<optional body — only when "why" isn't obvious>

<optional footer — Closes #42, BREAKING CHANGE, etc.>
```

#### Example

Instead of:
> "feat: add a new endpoint to get user profile information from the database"

You get:
```
feat(api): add GET /users/:id/profile

Mobile client needs profile data without the full user payload
to reduce LTE bandwidth on cold-launch screens.

Closes #128
```

The body is included only when needed. Breaking changes, security fixes, and data migrations always get full explanation.

---

### caveman-review — Code Review Comments

**Activate:** `/caveman-review` or "review this PR" or "code review"

Produces one-line code review comments. **One-shot** — runs once and returns to normal mode.

#### Output Format

```
L<line>: <severity> <problem>. <fix>.
```

#### Severity Prefixes

| Prefix | Meaning |
|--------|---------|
| `🔴 bug:` | Broken behavior, will cause incident |
| `🟡 risk:` | Works but fragile (race, null, swallowed error) |
| `🔵 nit:` | Style, naming, micro-optim. Author can ignore |
| `❓ q:` | Genuine question, not a suggestion |

#### Example

Instead of:
> "I noticed that on line 42 you're not checking if the user object is null before accessing the email property. This could potentially cause a crash if the user is not found in the database. You might want to add a null check here."

You get:
```
L42: 🔴 bug: user can be null after .find(). Add guard before .email.
```

Security findings, architectural disagreements, and onboarding reviews get full paragraphs — then caveman resumes.

---

### caveman-compress — File Compression

**Activate:** `/caveman:compress <filepath>` or "compress memory file"

Compresses prose in markdown/text files to caveman-speak. Saves tokens on every conversation start for files that Antigravity reads repeatedly (like `AGENTS.md` content).

#### How It Works

1. Reads the target file
2. Compresses all prose sections (removes filler, shortens phrases)
3. Overwrites the original with the compressed version
4. Saves a human-readable backup as `<filename>.original.md`

#### What Gets Preserved

- Code blocks (everything inside ``` fences)
- Inline code (everything in backticks)
- URLs, file paths, commands
- Technical terms, proper nouns
- Dates, version numbers
- All markdown structure (headings, lists, tables)

#### Example

Before:
> "You should always make sure to run the test suite before pushing any changes to the main branch. This is important because it helps catch bugs early."

After:
> "Run tests before push to main. Catch bugs early, prevent broken prod deploys."

---

## How It Works

Antigravity loads user rules from `AGENTS.md` and `GEMINI.md` at the project root. The `@file` syntax tells it to read and inject referenced files into its system prompt.

When caveman is installed, Antigravity sees the skill instructions in its system prompt on every conversation — but the skills say **"this is DORMANT by default, do NOT apply until user activates"**. So your normal experience is completely unchanged.

When you say `/caveman`, the model recognizes the activation trigger from the loaded rules and switches to terse mode. When you say "stop caveman", it deactivates.

```
┌─────────────────────────────────────────────────┐
│  Antigravity starts conversation                │
│  ├── Reads AGENTS.md / GEMINI.md                │
│  ├── Loads @file references (.caveman/skills/*) │
│  ├── Injects as system rules                    │
│  └── Skills are DORMANT ← normal experience     │
│                                                 │
│  User says "/caveman"                           │
│  ├── Model reads activation trigger from rules  │
│  ├── Switches to terse mode                     │
│  └── Persists until "stop caveman"              │
└─────────────────────────────────────────────────┘
```

There are no hooks, no background processes, no daemons. It's just markdown instructions that the model follows.

---

## Configuration

### Committing Skills to Your Repo

By default, `.caveman/` is added to `.gitignore` so skills are local to your machine. If you want your whole team to use caveman:

```bash
# Install without gitignore exclusion
./scripts/antigravity-install.sh /path/to/project --no-gitignore

# Or remove the gitignore entry manually
# Then commit .caveman/ to your repo
```

### Selective Skills

If you only want some skills, edit `AGENTS.md` and `GEMINI.md` after installation. Remove the `@file` lines for skills you don't want:

```markdown
# >>> caveman skills
@./.caveman/skills/caveman.md
# @./.caveman/skills/caveman-commit.md   ← commented out
# @./.caveman/skills/caveman-review.md   ← commented out
@./.caveman/skills/caveman-compress.md
# <<< caveman skills
```

### Coexisting with Other Rules

The installer adds a clearly marked block to `AGENTS.md` / `GEMINI.md`. Your existing rules are untouched. If you already have rules in these files, caveman's block is appended at the end.

---

## FAQ

**Q: Does caveman affect code output?**
No. Code blocks, commits, and PRs are always written in normal style. Only conversational prose gets compressed.

**Q: Can I use caveman in every project?**
Yes. Run the installer on each project directory. Each install is independent.

**Q: Does this affect other AI agents in the same project?**
The `AGENTS.md` file is read by multiple agents (Copilot, Antigravity). If you have Copilot or other agents that read `AGENTS.md`, they will also see the caveman instructions. The `GEMINI.md` file is specific to Gemini-based agents.

**Q: How much token savings should I expect?**
Real benchmarks show 22%–87% output token savings depending on the task. Average is ~65%. The biggest win is readability and speed — cost savings are a bonus.

**Q: Does it affect thinking/reasoning?**
No. Caveman only compresses output tokens. Thinking and reasoning are untouched. Brain still big. Mouth just smaller.

**Q: What if I have an existing AGENTS.md with other rules?**
The installer appends a clearly marked block. Your existing rules are preserved. The uninstaller only removes the marked block.

---

## Troubleshooting

### Skills Not Loading

1. Check that `AGENTS.md` or `GEMINI.md` exists at your project root
2. Verify the `@file` references point to existing files:
   ```bash
   cat AGENTS.md
   ls -la .caveman/skills/
   ```
3. Make sure Antigravity is opened in the project root directory (not a parent or child)

### /caveman Not Activating

The model should recognize the trigger from the loaded rules. If it doesn't:
1. Try being explicit: "Activate caveman mode"
2. Check that the skill file contains the activation trigger section
3. Try starting a new conversation (rules load at conversation start)

### Caveman Drifting Back to Verbose

Long conversations can cause the model to drift. Remind it:
- "Still in caveman mode"
- "/caveman" again
- "Why you use many word?"

### Conflict with Other Rules

If you have other rules that instruct the model to be verbose or professional, they may conflict with caveman. The model will try to follow all rules, which can cause inconsistent behavior. If this happens, either:
- Remove the conflicting rule when using caveman
- Make caveman's activation explicit so the model knows it takes priority when active

---

## License

MIT — free like mass mammoth on open plain. 🪨
