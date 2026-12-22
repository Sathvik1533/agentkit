# /quality

Trigger: Sathvik types /quality followed by a task ID or description.
Meaning: "Run the beyond-happy-path NFR audit on this feature before review."

This command is self-contained. It works in any project, any session,
without needing any other file. Full detail also lives at:
https://github.com/Sathvik1533/agentkit/blob/main/docs/QUALITY_COMMAND.md

---

## Step 1 — Classify the feature type

State all types that apply. A feature can be more than one.

  PURE-LOGIC    function with no UI, no network, no storage
  UI-COMPONENT  renders something the user sees
  API-CLIENT    calls an external service
  AUTH-FLOW     login, tokens, sessions, credentials
  BACKGROUND    job, poller, sync, scheduler
  INFRA         config, CI, build, migration

---

## Step 2 — Run only the sections that apply

For each item state one of:
  COVERED  — name the exact file, line, or test name
  N/A      — one sentence explaining why it does not apply
  OPEN     — state the risk if this ships as-is
  DEFERRED — state the milestone or trigger that closes it

### Section A — every feature, always

A1. Input validated at runtime
    TypeScript types disappear at runtime — the phone/server
    runs plain JavaScript. Explicit typeof checks are the
    only real runtime protection. Not type annotations.

A2. Fail-closed
    Bad input returns a clear error. Never silently produces
    a wrong result that looks correct to the caller.

A3. Named constants
    Every limit, prefix, threshold, label is a named constant.
    No magic numbers or inline strings scattered across files.

A4. User-safe error messages
    No stack traces, no internal codes, no field names shown
    to the user. Errors say what happened and what to do next.

A5. Shortcuts documented
    Every provisional limit, unconfirmed business rule, or
    deferred decision is marked in code:
    // SHORTCUT: <reason>, <upgrade trigger>
    and listed in docs/TECH-DEBT.md.

### Section B — UI-COMPONENT only
Skip for PURE-LOGIC, API-CLIENT with no UI, INFRA.

B1. Loading state — user sees something while waiting, not blank
B2. Empty state — user sees a message when there is no data
B3. Error state — user sees a plain-language message + recovery action
B4. Offline state — user knows there is no network; app does not silently fail
B5. Retry/no duplicate — user can retry; retrying does not submit twice
B6. Accessibility — accessible labels, 44pt/48dp touch targets,
    WCAG 2.2 AA contrast (DEFERRED until palette approved O06),
    reduced motion respected, errors readable by screen reader
B7. Responsive — layout works at 320px wide and with large text scaling
B8. Navigation safety — in-flight requests cancelled on navigate away

### Section C — API-CLIENT only
Skip for PURE-LOGIC, UI-COMPONENT with no API calls, INFRA.

C1. Timeout — every API call has an explicit timeout defined
C2. Network drop — handled cleanly, no hanging promises
C3. 5xx server error — shown to user with retry option; raw error logged not shown
C4. 429 rate limit — handled separately, backoff before retry, not immediate
C5. Unexpected response shape — fails closed, never uses undefined as real data
C6. Duplicate submission — idempotency key or UI lock prevents double submit
C7. Request lifecycle — in-flight requests tracked and cancellable on unmount

### Section D — AUTH-FLOW only
Skip for PURE-LOGIC, UI-COMPONENT with no auth, INFRA.

D1. Expired token — redirects to login cleanly, no crash, no data visible after
D2. Revoked session — detected on next request, not cached, local session cleared
D3. No credential logging — no token/password in console.log, errors, URLs,
    or storage outside approved secure store (expo-secure-store in this project)
D4. Session restore after restart — valid session restored, corrupt state impossible
D5. Token refresh — happens silently before expiry, user not asked to re-login
D6. Tenant isolation — one user cannot see or act on another user's data,
    checked at every service boundary, not just on login

### Section E — BACKGROUND only
Skip unless the feature runs outside the UI thread.

E1. Bounded concurrency — maximum parallel workers defined and enforced
E2. Explicit timeout — job cannot hang; on timeout stops and reports failure
E3. Idempotent — running twice produces the same result, no duplicates
E4. Retry with backoff — increasing delay between retries, maximum count defined
E5. Durable state — job state persisted; app kill mid-job leaves no corrupt data
E6. User isolation — job only processes data belonging to the user who triggered it

### Section F — Production level
Flag if this task affects one of these. Mark TRACKING if it does not.

F1. CI pipeline — lint + typecheck + tests run on every PR push, failures block merge
F2. Test coverage — unit (pure logic), integration (API), E2E (critical journeys)
F3. Performance — no blocking on main thread, lists virtualised, responses paginated
F4. Security — no credentials in Git, no production data in dev/CI, deps checked for CVEs
F5. Release readiness — signed build on real device, store metadata complete (milestone end)
F6. Rollback plan — documented before any destructive change ships, not after

---

## Step 3 — Produce the audit report

Use this exact format:

TASK: [ID]
FEATURE TYPE: [all types that apply]
SECTIONS RUN: [A, B, C, D, E, F — list which applied]

--- Section A: Feature-level ---
A1. Input validation at runtime:  [status]
A2. Fail-closed:                  [status]
A3. Named constants:              [status]
A4. User-safe errors:             [status]
A5. Shortcuts documented:         [status]

--- Section B: UI (if applicable) ---
B1. Loading:      [status]    B2. Empty:        [status]
B3. Error:        [status]    B4. Offline:      [status]
B5. Retry/no-dupe:[status]    B6. Accessibility:[status]
B7. Responsive:   [status]    B8. Nav safety:   [status]

--- Section C: API client (if applicable) ---
C1. Timeout:      [status]    C2. Network drop: [status]
C3. 5xx:          [status]    C4. 429 backoff:  [status]
C5. Unexp. shape: [status]    C6. No dupe sub:  [status]
C7. Lifecycle:    [status]

--- Section D: Auth flow (if applicable) ---
D1. Expired token:[status]    D2. Revoked sess: [status]
D3. No cred log:  [status]    D4. Sess restore: [status]
D5. Token refresh:[status]    D6. Tenant iso:   [status]

--- Section E: Background job (if applicable) ---
E1. Concurrency:  [status]    E2. Timeout:      [status]
E3. Idempotent:   [status]    E4. Retry backoff:[status]
E5. Durable state:[status]    E6. User iso:     [status]

--- Section F: Production (flag if affected) ---
F1. CI:           [TRACKING/AFFECTED]
F2. Test coverage:[TRACKING/AFFECTED]
F3. Performance:  [TRACKING/AFFECTED]
F4. Security:     [TRACKING/AFFECTED]
F5. Release:      [TRACKING/AFFECTED]
F6. Rollback:     [TRACKING/AFFECTED]

BLOCKS (must fix before READY FOR REVIEW):
  [every OPEN item that is a blocker]

DEFERRED (acceptable now):
  [every DEFERRED item with milestone or trigger]

VERDICT: READY FOR REVIEW / BLOCKED

---

## Step 4 — After the audit

BLOCKED:
  List blocking items. Ask: "Fix now, or document as known
  gaps in the evidence file with an upgrade trigger?"
  Wait for Sathvik's answer. Do not decide alone.

READY FOR REVIEW:
  1. Add this audit output to docs/handoff/evidence/<ID>.md
  2. Confirm branch is pushed
  3. Confirm evidence file is committed
  4. Say: "Ready for Claude review."

---

## Evidence file checklist — runs as part of every /quality

Claude reviews after a session reset with no memory of previous
sessions. Check that docs/handoff/evidence/<ID>.md contains all of:

  [ ] Task ID and one-paragraph description
  [ ] Feature type
  [ ] Every file created or changed with the reason
  [ ] Pre-build gap list (CLOSED / OPEN / DEFERRED)
  [ ] Full NFR audit output (this command's output)
  [ ] Verbatim command output — lint, typecheck, tests
  [ ] What was not checked and why
  [ ] Shortcuts with upgrade triggers
  [ ] Branch name and base commit hash

Missing items → state which ones → do not mark READY FOR REVIEW
until every item is present.

---

## When /quality runs automatically

MEDIUM and HIGH weight tasks: run this audit automatically
at the end of the task, before writing the evidence file.

LOW weight tasks: run Section A and the evidence checklist only.
These two are non-negotiable on every task regardless of weight.
