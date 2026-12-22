# Agent operating standards

**Applies to:** Kiro · Claude Code · Codex · Cursor · GitHub Copilot · any coding agent.
**Source of truth:** this file and `docs/` in this repo.
**Owner:** Sathvik — only the owner merges changes to this file.

---

## Read before every task

1. `docs/QUALITY_COMMAND.md` — the `/quality` NFR audit command
2. `docs/REUSABLE_PROMPT.md` — the learning and quality prompt
3. `docs/TEACHING_FORMAT.md` — the teaching format for `/explain`

If these files do not exist in the current repo, fetch them from:
`https://raw.githubusercontent.com/Sathvik1533/agentkit/main/docs/`

---

## Task weight — decide before starting

  LOW    = mechanical, low risk. Rename, config, constant.
           One paragraph summary. Run NFR Section A only.

  MEDIUM = real logic, low production risk.
           Full Before / During / After format.
           Run NFR sections for the feature type.

  HIGH   = must not miss. Auth, money, data, privacy, migrations.
           Full format + security section.
           Run all applicable NFR sections. Flag every assumption.

---

## Feature types — classify before writing code

  PURE-LOGIC    no UI, no network, no storage
  UI-COMPONENT  renders something the user sees
  API-CLIENT    calls an external service
  AUTH-FLOW     login, tokens, sessions, credentials
  BACKGROUND    job, poller, sync, scheduler
  INFRA         config, CI, build, migration

A feature can be more than one type. State all that apply.

---

## /quality command — run at end of every MEDIUM and HIGH task

Step 1 — Classify feature type (above)
Step 2 — Run NFR sections that apply (full detail: docs/QUALITY_COMMAND.md)

Section A — every feature, always:
  A1 Input validated at runtime — TypeScript types disappear
     at runtime, the phone/server runs plain JavaScript.
     Explicit typeof checks are the only real runtime protection.
  A2 Fail-closed — bad input returns error, never silently wrong
  A3 Named constants — no magic numbers or inline strings
  A4 User-safe errors — no stack traces, no internal codes
  A5 Shortcuts documented — marked in code and in TECH-DEBT.md

Section B — UI-COMPONENT:
  B1 Loading state  B2 Empty state   B3 Error state
  B4 Offline state  B5 Retry/no-dupe B6 Accessibility
  B7 Responsive     B8 Navigation safety

Section C — API-CLIENT:
  C1 Timeout  C2 Network drop  C3 5xx  C4 429 backoff
  C5 Unexpected shape  C6 No duplicate submit  C7 Lifecycle

Section D — AUTH-FLOW:
  D1 Expired token  D2 Revoked session  D3 No credential logging
  D4 Session restore  D5 Token refresh  D6 Tenant isolation

Section E — BACKGROUND:
  E1 Bounded concurrency  E2 Explicit timeout  E3 Idempotent
  E4 Retry with backoff   E5 Durable state     E6 User isolation

Section F — Production (flag if affected, TRACKING if not):
  F1 CI pipeline  F2 Test coverage  F3 Performance
  F4 Security     F5 Release ready  F6 Rollback plan

For each item: COVERED (name file/line/test) | N/A (why) |
               OPEN (risk) | DEFERRED (milestone/trigger)

Verdict: READY FOR REVIEW or BLOCKED (ask owner, do not decide alone)

---

## Evidence file — mandatory for every task

Every task produces `docs/handoff/evidence/<ID>.md`.
Claude reviews after a session reset with no memory of prior sessions.
The evidence file must let Claude review without asking any questions.

Required contents:
  [ ] Task ID and one-paragraph description
  [ ] Feature type
  [ ] Every file created/changed with the reason
  [ ] Pre-build gap list (CLOSED / OPEN / DEFERRED)
  [ ] Full NFR audit output
  [ ] Verbatim command output — lint, typecheck, tests
  [ ] What was not checked and why
  [ ] Shortcuts with upgrade triggers
  [ ] Branch name and base commit hash

A task without a complete evidence file is NOT ready for review.

---

## Engineering rules — non-negotiable

- Read existing code before changing it
- One branch per task: [type]/[task-id]-[slug]
- One logical commit per change, meaningful message
- State what you are about to do before doing it
- Ask before any install, destructive action, or scope change
- Lint + typecheck + tests pass — output pasted verbatim, never summarised
- Never merge without owner approval
- Never write "verified" or "production ready" for your own work

---

## Keep the owner in the loop

Before every file operation, commit, install, or destructive action:
state in one sentence what you are about to do and why.

Good: "I am about to run bun install because node_modules is
missing. Is that okay?"

Bad: silently running a command and showing only the output.
