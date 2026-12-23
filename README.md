# agentkit

> Universal agent standards for production-level software development.
> One repo. Every coding agent. Every project.

**Works with:** Kiro · Claude Code · Codex · Cursor · GitHub Copilot · ChatGPT · any agent that reads markdown.

---

## What this is

`agentkit` is a portable set of standards, commands, and prompts that makes every coding agent you work with behave consistently — with the same quality bar, the same teaching format, the same NFR checklist, and the same evidence requirements for code review.

**Without this:** every agent session starts from zero. The agent goes straight to the happy path, skips error states, skips accessibility, skips security checks, and produces code that works in development but breaks in production.

**With this:** every agent session starts from production standards. The agent classifies the feature, estimates the time, runs the right quality checks, teaches you at the right depth for that specific task, and produces an evidence file that a reviewer can read without asking any questions.

---

## What is inside

```
agentkit/
├── README.md                        ← you are here
├── AGENTS.md                        ← copy to any project root
├── install.sh                       ← bootstrap any new project in 30 seconds
│
├── commands/
│   ├── quality.md                   ← /quality — NFR audit before review
│   └── explain.md                   ← /explain — adaptive teaching format
│
└── docs/
    ├── QUALITY_COMMAND.md           ← full /quality definition, all NFR sections
    ├── REUSABLE_PROMPT.md           ← paste into any agent session on any project
    ├── TEACHING_FORMAT.md           ← full /explain teaching format reference
    └── SLASH_COMMANDS_GUIDE.md      ← how to create your own slash commands
```

---

## Quickstart — 3 ways to use this

### Method 1 — New project (recommended)

Run once at the root of any new project repo:

```bash
curl -sSL https://raw.githubusercontent.com/Sathvik1533/agentkit/main/install.sh | bash
```

Sets up `docs/agent-standards/`, `AGENTS.md`, `.cursorrules`,
`.github/copilot-instructions.md`, and Kiro steering commands.
Every agent that opens the project picks up the standards automatically.

### Method 2 — Any agent session (paste once)

```
Read https://raw.githubusercontent.com/Sathvik1533/agentkit/main/docs/REUSABLE_PROMPT.md
and follow every instruction in it for this session.

Project: [name and what it does]
Task:    [task ID and what it does]
Stack:   [language / framework / platform]
```

### Method 3 — Kiro globally (once per machine)

```bash
mkdir -p ~/.kiro/steering/commands
curl -sSL https://raw.githubusercontent.com/Sathvik1533/agentkit/main/commands/quality.md \
  -o ~/.kiro/steering/commands/quality.md
curl -sSL https://raw.githubusercontent.com/Sathvik1533/agentkit/main/commands/explain.md \
  -o ~/.kiro/steering/commands/explain.md
curl -sSL https://raw.githubusercontent.com/Sathvik1533/agentkit/main/docs/TEACHING_FORMAT.md \
  -o ~/.kiro/steering/teaching-mode.md
```

---

## The two commands

### `/quality [task ID]`

Runs a beyond-happy-path NFR audit before any task goes to review.

Coding agents default to the happy path. This command forces a check
of every state that matters in production: offline, error, timeout,
duplicate submission, accessibility, tenant isolation, credential safety.

**Dynamic — classifies the feature type first, then runs only relevant sections:**

| Type | What it means |
|---|---|
| `PURE-LOGIC` | Function with no UI, no network, no storage |
| `UI-COMPONENT` | Renders something the user sees |
| `API-CLIENT` | Calls an external service |
| `AUTH-FLOW` | Login, tokens, sessions, credentials |
| `BACKGROUND` | Job, poller, sync, scheduler |
| `INFRA` | Config, CI, build, migration |

| Section | Applies to | What it checks |
|---|---|---|
| A — Feature-level | Every feature | Input validation at runtime, fail-closed, named constants, safe errors, shortcuts documented |
| B — UI states | UI-COMPONENT | Loading, empty, error, offline, retry, accessibility, responsive, navigation safety |
| C — API reliability | API-CLIENT | Timeout, network drop, 5xx, 429 backoff, unexpected shape, duplicate submission, lifecycle |
| D — Auth safety | AUTH-FLOW | Expired token, revoked session, no credential logging, session restore, token refresh, tenant isolation |
| E — Job safety | BACKGROUND | Bounded concurrency, explicit timeout, idempotent, retry backoff, durable state, user isolation |
| F — Production | All (flag if affected) | CI, test coverage, performance, security, release readiness, rollback plan |

**Verdict:** `READY FOR REVIEW` or `BLOCKED`.
Runs automatically at the end of every MEDIUM and HIGH weight task.

Full definition: [`docs/QUALITY_COMMAND.md`](docs/QUALITY_COMMAND.md)

---

### `/explain [task ID] [optional modifier]`

Teaches you the feature at the right depth and speed for that specific task.
Not every task gets the same treatment. Depth and speed adapt to priority.

**How priority is decided — four factors, in order:**

1. **Deadline pressure** — if time is tight, LOW and already-understood MEDIUM
   tasks get a one-paragraph summary and move on. No ceremony.

2. **Task weight** — LOW / MEDIUM / HIGH based on production risk.

3. **Practice mode** — HANDS-ON (you do something before seeing the code)
   or THEORETICAL (reading is enough). Concepts involving runtime behaviour,
   state machines, auth, or money are always HANDS-ON.

4. **Concept ownership** — if you already own the concept from a previous task,
   the agent says so and skips the explanation. No repeating things you know.

**Time estimate — always given before starting:**

Before any explanation or code, the agent states:
- Estimated time for this task end-to-end
- How much of that is implementation vs CI waiting vs teaching
- Which parts you can do in parallel (if any)

This lets you decide: go deep now, or move fast and come back.

**Depth levels:**

| Weight + Situation | What the agent does |
|---|---|
| LOW, any | One paragraph. Key facts only. Move on. |
| MEDIUM, concept already owned | Skip teaching. Pre-build report + implement. |
| MEDIUM, concept new | Full Before/During/After. One HANDS-ON exercise. |
| HIGH, any | Full format + security section. Two exercises minimum. Slow down. |
| Deadline critical | Flag it. Ask: "Go fast (implement only) or go deep (teach + implement)?" Wait for answer. |

**Override modifiers:**

| Command | What it does |
|---|---|
| `/explain K2` | Adapts automatically |
| `/explain K2 deep` | Full deep dive regardless of weight or deadline |
| `/explain K2 fast` | Pre-build report + implement only, no teaching |
| `/explain K2 concept` | Concept section only |
| `/explain K2 arch` | Architecture diagram only |
| `/explain K2 nfr` | NFR audit only |

**What the full format covers (MEDIUM and HIGH):**

```
TIME ESTIMATE (always first)
  - Total time for this task
  - Implementation / teaching / CI split
  - What you can do in parallel

PRACTICE MODE
  - HANDS-ON: pre-code exercise before any code
    "Draw the states." "Trace this flow." "Answer: what if X?"
    Wait for attempt. Correct. Then show code. Then break exercise.
  - THEORETICAL: explain once, appear in check questions

BEFORE
  1. The problem — real user scenario
  2. Why it matters — one concrete production failure
  3. The concept — plain English, domain analogy, runtime rule
     [HANDS-ON: pre-code exercise runs here — wait for attempt]
  4. Recommended approach
  5. Alternative and tradeoffs
  6. Architecture — text diagram, what breaks if removed

DURING (per file)
  Importance / What it does / Data flow /
  What can go wrong / How we prevent it /
  NFR coverage / Test cases

AFTER
  What changed / How to run / Production requirement /
  NFR audit / Actual output / What is incomplete /
  Evidence file checklist

BREAK-AND-UNDERSTAND (HANDS-ON only)
  One specific break. Wait for report.

CHECK MY UNDERSTANDING
  Three questions. Wait for answers.
  Level 1: Concept. Level 2: Decision. Level 3: Ownership.
```

Full definition: [`commands/explain.md`](commands/explain.md)

---

## The reusable prompt

Full prompt: [`docs/REUSABLE_PROMPT.md`](docs/REUSABLE_PROMPT.md)

Fill in three fields: `Project:` · `Task:` · `Stack:`

The agent will estimate time, classify weight and feature type, adapt
teaching depth to priority, run `/quality` at the end, and produce
a complete evidence file for review.

---

## How to create your own slash commands

A slash command is a markdown file. The agent reads it and follows it.

```markdown
# /commandname

Trigger: user types /commandname
Meaning: one sentence

## What to do when triggered
Step 1 — classify first
Step 2 — run only relevant checks
Step 3 — produce output in this exact format
Step 4 — verdict, wait for owner if decision needed
```

| Agent | Where to put it |
|---|---|
| Kiro (global) | `~/.kiro/steering/commands/yourcommand.md` |
| Kiro (project) | `.kiro/steering/commands/yourcommand.md` |
| Claude Code | One line in `CLAUDE.md` |
| Codex | One line in `AGENTS.md` |
| Cursor | One line in `.cursorrules` |
| GitHub Copilot | One line in `.github/copilot-instructions.md` |
| ChatGPT / any agent | Paste file contents into first message |

Full guide: [`docs/SLASH_COMMANDS_GUIDE.md`](docs/SLASH_COMMANDS_GUIDE.md)

---

## Evidence files and Claude review

Every task produces `docs/handoff/evidence/<ID>.md`.

Claude reviews after a session reset with no memory of previous sessions.
The evidence file must let Claude review cold — no questions needed.

Required contents:
```
Task ID and one-paragraph description
Feature type
Every file created or changed, with the reason
Pre-build gap list — CLOSED / OPEN / DEFERRED
Full NFR audit output from /quality
Verbatim command output — lint, typecheck, tests
What was not checked and why
Shortcuts with upgrade triggers
Branch name and base commit hash
```

---

## Keeping agentkit up to date

```bash
curl -sSL https://raw.githubusercontent.com/Sathvik1533/agentkit/main/install.sh | bash
```

Overwrites only `docs/agent-standards/` files. Never touches your project files.

---

## Standards raised after Claude's first production review

These rules were added after Claude reviewed K1 and found specific gaps.
They apply to every task in every project using agentkit.

**Rule 1 — Touched files must match the task exactly.**
Every task has a named list of allowed files. Only those files change
on that branch. If a file not in the list needs changing, stop and
ask the owner. Infrastructure changes (AGENTS.md, CLAUDE.md, project
config) go on a separate branch with explicit owner approval.

**Rule 2 — String checks are not enough for URL validation.**
`url.startsWith('https://')` and `afterScheme.trim() === ''` are
insufficient. Use `new URL(url)` and check `parsed.hostname.trim() === ''`.
The URL constructor catches malformed URLs that string checks miss.
Note: `https:///host/path` (triple-slash) is spec-compliant per the
JS URL spec — `hostname` = "host". Do not add a test expecting it to fail.

**Rule 3 — A gap is CLOSED only when a named test proves it.**
Evidence files must name the exact test that closes each gap.
"Handled in code" without a test is OPEN, not CLOSED.
The test must have failed before the fix and passed after.

**Rule 4 — No home-directory paths in evidence files.**
Evidence files are public repo documents. `~/.agents/`, `~/.kiro/`,
and machine-specific paths mean nothing to other reviewers.
Use repo-relative paths only.

**Rule 5 — NFR source-scan tests are structural checks, not behaviour tests.**
Tests that read the source file and assert absence of banned strings
prove structure, not runtime behaviour. Label them clearly as structural
checks. They count toward NFR coverage, not toward functional test count.

---

## Repository

**Owner:** Sathvik1533 · **License:** MIT · **Visibility:** public
https://github.com/Sathvik1533/agentkit

Every change must come from a real gap in a real task.
No theoretical improvements. No change ships untested.
