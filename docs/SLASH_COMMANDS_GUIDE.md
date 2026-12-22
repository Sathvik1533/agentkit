# How to create custom slash commands

A slash command is a plain markdown file that tells a coding agent
exactly what to do when you type a trigger word. No plugins.
No installations. No APIs. Just a markdown file the agent reads.

This guide shows you the pattern, the structure, and how to wire
a command into every major coding agent.

---

## The pattern every command follows

```markdown
# /commandname

Trigger: user types /commandname [optional arguments]
Meaning: one sentence — what does this command do?

---

## What to do when triggered

Step 1 — [first action the agent takes]
Step 2 — [second action]
Step 3 — [produce output in this exact format]
Step 4 — [what to do after output is produced]

## Waiting rules
[when does the agent stop and wait for the user?]
[what must the user provide before the agent continues?]

## When this runs automatically
[does this command run without being typed? under what conditions?]

## Example usage
/commandname example-one
/commandname example-two argument
```

---

## How it adapts to the feature

A good slash command does not run the same checklist on every
feature. It classifies first, then selects.

The pattern:

```markdown
## Step 1 — Classify
Identify the type: [TYPE-A / TYPE-B / TYPE-C]
State all types that apply.

## Step 2 — Select checks
If TYPE-A: run Section A checks only.
If TYPE-B: run Section B checks only.
If TYPE-A and TYPE-B: run both.

## Step 3 — Report
For each check: COVERED / N/A / OPEN / DEFERRED
```

This is exactly how `/quality` works. It identifies the feature
type (PURE-LOGIC, UI-COMPONENT, API-CLIENT, etc.) and runs only
the relevant NFR sections. A pure function never gets asked about
loading states. An auth flow always gets asked about credential logging.

---

## Wiring commands into each agent

### Kiro

Save the command file to:
```
~/.kiro/steering/commands/yourcommand.md
```

Kiro picks it up immediately. No restart. Available in every
project on this machine.

To scope it to one project only:
```
[project-root]/.kiro/steering/commands/yourcommand.md
```

### Claude Code

Add this line to `CLAUDE.md` at the project root:
```
Custom command /commandname: follow instructions in
docs/agent-standards/commands/yourcommand.md exactly.
```

### Codex

Add this to `AGENTS.md` at the project root:
```
When the user types /commandname, read and follow
docs/agent-standards/commands/yourcommand.md exactly.
```

### Cursor

Add this to `.cursorrules` at the project root:
```
When I type /commandname, follow the instructions in
docs/agent-standards/commands/yourcommand.md exactly.
Do not interpret /commandname as anything else.
```

For global Cursor rules (every project on this machine):
Save to `~/.cursor/rules/yourcommand.md`

### GitHub Copilot

Add this to `.github/copilot-instructions.md`:
```
When the user types /commandname in a chat, follow the
instructions in docs/agent-standards/commands/yourcommand.md.
```

### ChatGPT / any agent without file access

Paste the contents of the command file directly into the
system prompt or the first message of the session. The agent
will follow the instructions for that session.

---

## Making a command universal (all agents, all projects)

Three-step process:

1. Write the command file following the pattern above.
   Save it to this repo: `commands/yourcommand.md`

2. Add it to `install.sh` so it copies to new projects automatically:
   ```bash
   cp commands/yourcommand.md "$TARGET/docs/agent-standards/commands/"
   ```

3. Add a one-line reference to `AGENTS.md`:
   ```
   /commandname — see docs/agent-standards/commands/yourcommand.md
   ```

After step 3, any agent that reads `AGENTS.md` on startup
(Kiro, Claude Code, Codex, Cursor) will know the command exists
and where to find its definition.

---

## Commands in this repo

| Command | File | What it does |
|---|---|---|
| `/quality` | `commands/quality.md` | NFR audit before review |
| `/explain` | `commands/explain.md` | Teaching format for any task |

---

## Example: creating /checkpoint

Suppose you want a `/checkpoint` command that saves the current
state of a session to a handoff file so another agent can continue.

```markdown
# /checkpoint

Trigger: user types /checkpoint
Meaning: save session state to a handoff file so another
agent can continue without asking questions.

---

## What to do when triggered

Step 1 — Read the current working state:
  - Current branch name
  - Last commit hash and message
  - Files modified but not committed
  - Any open questions or blockers

Step 2 — Write docs/handoff/CHECKPOINT.md with:
  - Date and agent name
  - Task ID and what was being done
  - What is complete
  - What is in progress (exact file and line)
  - What is blocked and why
  - Exact next action for the next agent

Step 3 — Commit the checkpoint file:
  git add docs/handoff/CHECKPOINT.md
  git commit -m "checkpoint: [task ID] [one-line state]"

Step 4 — Report:
  "Checkpoint saved. Another agent can resume from
  docs/handoff/CHECKPOINT.md."

## Waiting rules
None — this command runs to completion without waiting.

## Example usage
/checkpoint
/checkpoint K2 mid-implementation
```

Save this to `~/.kiro/steering/commands/checkpoint.md`
and it is available immediately in Kiro. Add it to `AGENTS.md`
and it reaches every other agent.
