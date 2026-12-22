# agentkit

> Universal agent standards for production-level software development.
> One repo. Every coding agent. Every project.

**Works with:** Kiro · Claude Code · Codex · Cursor · GitHub Copilot · ChatGPT · any agent that reads markdown.

---

## What this is

`agentkit` is a portable set of standards, commands, and prompts that makes every coding agent you work with behave consistently — with the same quality bar, the same teaching format, the same NFR checklist, and the same evidence requirements for code review.

**Without this:** every agent session starts from zero. The agent goes straight to the happy path, skips error states, skips accessibility, skips security checks, and produces code that works in development but breaks in production.

**With this:** every agent session starts from production standards. The agent classifies the feature, runs the right quality checks, teaches you what it is building and why, and produces an evidence file that a reviewer can read without asking any questions.

---

## What is inside

```
agentkit/
├── README.md                        ← you are here — humans and agents read this first
├── AGENTS.md                        ← copy to any project root — all agents read this on startup
├── install.sh                       ← bootstrap any new project in 30 seconds
│
├── commands/
│   ├── quality.md                   ← /quality command — NFR audit before review
│   └── explain.md                   ← /explain command — teaching format for any task
│
└── docs/
    ├── QUALITY_COMMAND.md           ← full /quality definition with all NFR sections
    ├── REUSABLE_PROMPT.md           ← paste this into any agent session on any project
    ├── TEACHING_FORMAT.md           ← full /explain teaching format reference
    └── SLASH_COMMANDS_GUIDE.md      ← how to create your own custom slash commands
```

---

## Quickstart

Pick the method that fits your situation.

---

### Method 1 — New project (recommended)

Run this once at the root of any new project repo:

```bash
curl -sSL https://raw.githubusercontent.com/Sathvik1533/agentkit/main/install.sh | bash
```

**What it does:**
- Creates `docs/agent-standards/` with all quality and prompt files
- Creates `docs/handoff/evidence/` where evidence files go
- Creates or updates `AGENTS.md` with agentkit reference
- Creates `.cursorrules` so Cursor picks up `/quality` and `/explain`
- Creates `.github/copilot-instructions.md` so GitHub Copilot picks up the commands
- Updates `~/.kiro/steering/commands/` if Kiro is installed

After this, every agent that opens the project picks up the standards automatically — no paste needed.

---

### Method 2 — Existing project (paste once)

Open any coding agent. Paste this at the very start of the session:

```
Read the following file and follow every instruction in it for this session:
https://raw.githubusercontent.com/Sathvik1533/agentkit/main/docs/REUSABLE_PROMPT.md

Project: [your project name and what it does in one sentence]
Task:    [task ID and what this specific task does]
Stack:   [language / framework / platform]
```

The agent fetches the standards, self-configures, and immediately works to production standards.

---

### Method 3 — Kiro globally (once per machine)

Run this once on any machine that uses Kiro. After this, `/quality` and `/explain` are available in every Kiro session on this machine, in every project, forever — no paste needed.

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

**What it does:** runs a beyond-happy-path NFR audit on a feature before it goes to review.

**Why it exists:** coding agents default to the happy path. They build the feature, it works when everything goes right, and they mark it done. This command forces the agent to check every state that actually matters in production — offline, error, timeout, duplicate submission, accessibility, tenant isolation, credential safety.

**How it works:** the command is dynamic. It does not run the same checklist on every feature. It classifies the feature type first, then runs only the relevant sections.

**Feature types:**

| Type | What it means |
|---|---|
| `PURE-LOGIC` | Function with no UI, no network, no storage |
| `UI-COMPONENT` | Renders something the user sees |
| `API-CLIENT` | Calls an external service |
| `AUTH-FLOW` | Touches login, tokens, sessions, credentials |
| `BACKGROUND` | Job, poller, sync, scheduler |
| `INFRA` | Config, CI, build, migration |

**NFR sections it runs:**

| Section | Applies to | What it checks |
|---|---|---|
| A — Feature-level | Every feature, always | Input validation at runtime, fail-closed, named constants, user-safe errors, shortcuts documented |
| B — UI states | UI-COMPONENT | Loading, empty, error, offline, retry, accessibility, responsive layout, navigation safety |
| C — API reliability | API-CLIENT | Timeout, network drop, 5xx, 429 backoff, unexpected shape, duplicate submission, lifecycle |
| D — Auth safety | AUTH-FLOW | Expired token, revoked session, no credential logging, session restore, token refresh, tenant isolation |
| E — Job safety | BACKGROUND | Bounded concurrency, explicit timeout, idempotent, retry backoff, durable state, user isolation |
| F — Production | All (flag if affected) | CI pipeline, test coverage, performance, security, release readiness, rollback plan |

**For each item the agent states:**
- `COVERED` — handled, with the exact file, line, or test name
- `N/A` — does not apply, with one sentence explaining why
- `OPEN` — not handled, with the risk if shipped as-is
- `DEFERRED` — acceptable gap now, with the milestone or trigger that will close it

**Verdict:** `READY FOR REVIEW` or `BLOCKED` — if blocked, the agent lists what must be fixed and asks the owner before deciding anything.

**Runs automatically:** at the end of every MEDIUM and HIGH weight task, before the evidence file is written.

Full definition: [`docs/QUALITY_COMMAND.md`](docs/QUALITY_COMMAND.md)

---

### `/explain [task ID] [optional modifier]`

**What it does:** teaches you the feature before the agent touches any code.

**Why it exists:** coding agents write code without explanation. You end up with a codebase that works but that you do not own — you cannot explain it, you cannot change it confidently, and you cannot catch it when it goes wrong. This command forces the agent to teach first, then build.

**Depth follows task weight automatically:**

| Weight | Depth | When |
|---|---|---|
| `LOW` | One paragraph summary | Rename, config, constant |
| `MEDIUM` | Full Before / During / After | Pure function, UI component, utility |
| `HIGH` | Full format + security section | Auth, money, data, privacy, migrations |

**Practice mode — hands-on vs theoretical:**

Before depth, before code, the agent classifies whether the concept needs practice or just reading.

| Mode | When the agent uses it | What happens |
|---|---|---|
| `HANDS-ON` | Runtime behaviour, state machines, timing, HIGH weight tasks, any concept you misunderstood before | Agent gives you a **pre-code exercise** first — draw the states, trace the data flow, answer a question. Waits for your attempt. Then shows the code. Then gives the break exercise. |
| `THEORETICAL` | Simple one-rule concept, already owned in a previous task, LOW weight mechanical change | Agent explains once, clearly. No pre-code exercise. Concept appears in the check questions. |

Default when unsure: **HANDS-ON**. A redundant exercise costs five minutes. A gap costs hours in production.

**Override the depth when you need to:**

| Command | What it does |
|---|---|
| `/explain K2` | Weight decides depth automatically |
| `/explain K2 deep` | Full deep dive regardless of weight |
| `/explain K2 concept` | Concept explanation only |
| `/explain K2 arch` | Architecture diagram only |
| `/explain K2 nfr` | NFR audit only |

**What the full format covers:**

```
PRACTICE MODE (always first)
  - Classify: HANDS-ON or THEORETICAL
  - HANDS-ON: pre-code exercise before any code is shown,
    break-and-understand exercise after
  - THEORETICAL: explain once, include in check questions

BEFORE
  1. The problem — real user scenario, not developer jargon
  2. Why it matters — one concrete production failure
  3. The concept — plain English, domain analogy, runtime rule
     [HANDS-ON: pre-code exercise runs here — wait for attempt]
  4. Recommended approach — why right for this stage
  5. Alternative and tradeoffs — honest comparison table
  6. Architecture — text diagram, what breaks if removed

DURING (for each file)
  - Importance — what is missing from user experience without it
  - What it does — one paragraph, no code
  - Data flow — step-by-step recipe with failure paths shown
  - What can go wrong — real failure modes
  - How we prevent it — exact checks and what they return
  - NFR coverage — which items this file addresses
  - Test cases — automated + real-world scenario

AFTER
  - What changed — exact file paths
  - How to run — exact commands, real output pasted
  - Production requirement covered
  - NFR audit results
  - What is incomplete — honest list with upgrade triggers

BREAK-AND-UNDERSTAND (HANDS-ON tasks only)
  - One specific break: file, line, change, failure message,
    production risk, revert command
  - Agent stops and waits for you to report back

CHECK MY UNDERSTANDING
  - Three questions: concept, decision, ownership
  - Agent waits for your answers
  - Corrects gaps without judgment
  - Never marks a concept understood without a correct answer
```

Full definition: [`commands/explain.md`](commands/explain.md)

---

## The reusable prompt

The complete prompt to paste into any agent is in [`docs/REUSABLE_PROMPT.md`](docs/REUSABLE_PROMPT.md).

Fill in three fields:
- `Project:` — what the project does in one sentence
- `Task:` — what this specific task does
- `Stack:` — language, framework, platform

The agent will weight the task, classify the feature type, apply the right depth of explanation, run `/quality` before marking anything done, and produce a complete evidence file for review.

---

## How to create your own slash commands

Every slash command in agentkit is a plain markdown file. The agent reads it and follows the instructions. The pattern:

```markdown
# /commandname

Trigger: user types /commandname
Meaning: one sentence on what this command does

## What to do when triggered

Step 1 — classify or identify something first
Step 2 — run only the checks relevant to what was classified
Step 3 — produce output in this exact format: [define the format]
Step 4 — verdict and next action

## Waiting rules
State when the agent stops and waits for the user.
Never let the agent make irreversible decisions alone.
```

**To wire it into each agent:**

| Agent | Where to put it |
|---|---|
| Kiro (global) | `~/.kiro/steering/commands/yourcommand.md` |
| Kiro (project) | `.kiro/steering/commands/yourcommand.md` |
| Claude Code | Add one line to `CLAUDE.md`: `Custom command /name: see docs/agent-standards/commands/name.md` |
| Codex | Add one line to `AGENTS.md`: `When user types /name, follow docs/agent-standards/commands/name.md` |
| Cursor | Add one line to `.cursorrules`: `When I type /name, follow docs/agent-standards/commands/name.md exactly.` |
| GitHub Copilot | Add one line to `.github/copilot-instructions.md` |
| ChatGPT / any agent | Paste the command file contents into the first message |

Full guide with examples: [`docs/SLASH_COMMANDS_GUIDE.md`](docs/SLASH_COMMANDS_GUIDE.md)

---

## Evidence files and Claude review

Every task this system produces includes an evidence file at `docs/handoff/evidence/<ID>.md`.

**Why this matters:** Claude (and any reviewer) works after a session reset with no memory of previous sessions. The evidence file must let Claude review the work cold — without asking any questions.

**Every evidence file contains:**

```
Task ID and one-paragraph description
Feature type
Every file created or changed, with the reason for each
Pre-build gap list — CLOSED / OPEN / DEFERRED
Full NFR audit output from /quality
Verbatim command output — lint, typecheck, tests
What was not checked and why
Shortcuts taken, each with the upgrade trigger
Branch name and base commit hash
```

If any item is missing, the task is not ready for review.

---

## Keeping agentkit up to date

To update agentkit in any project:

```bash
curl -sSL https://raw.githubusercontent.com/Sathvik1533/agentkit/main/install.sh | bash
```

Run this at the project root. It overwrites the standards files with the latest version. Your `AGENTS.md`, `.cursorrules`, and project files are not overwritten — only the files inside `docs/agent-standards/`.

---

## Repository

**Owner:** Sathvik1533
**Visibility:** public
**Source:** https://github.com/Sathvik1533/agentkit

Standards evolve as projects evolve. Every change to this repo must come from a real gap encountered in a real task — not a theoretical improvement. No change ships without being tested in an actual agent session first.
