---
name: eng-pr-review
description: Perform a thorough but balanced engineering code review for a GitHub PR. Use this skill whenever the user shares a GitHub PR URL and asks for a review, code feedback, or PR analysis — even if they just paste a link with no other context. Fetches PR diff, description, linked Jira tickets, and Notion tech specs automatically. Stack: Java, Spring Boot, DDD, unit tests, MySQL, ActiveMQ. Only raises serious concerns (prod incidents, data loss, missing spec features) — not stylistic nitpicks.
---

# eng-pr-review

Review a GitHub PR thoroughly but with a bias toward accepting. Only block or flag issues that are genuinely serious. Don't be a nitpicker.

---

## Inputs

The user will provide:
- A GitHub PR URL (required)
- Optionally: a Jira ticket URL/ID and/or Notion spec URL — if not provided, extract them from the PR description

---

## Step 1 — Fetch PR data

Use the GitHub CLI (`gh`) or the GitHub MCP integration to fetch:

```bash
# Get PR metadata + description
gh pr view <PR_NUMBER> --repo <owner/repo> --json title,body,author,baseRefName,headRefName,additions,deletions,changedFiles

# Get the full diff
gh pr diff <PR_NUMBER> --repo <owner/repo>

# List changed files
gh pr view <PR_NUMBER> --repo <owner/repo> --json files
```

Extract from the PR description:
- Jira ticket link(s)
- Notion spec link(s)
- Any other relevant context (e.g. "how to test", "known limitations")

---

## Step 2 — Fetch Copilot review instructions

Always fetch the team's review guidelines from the `doola-data` repo:

```bash
gh api repos/doola-data/doola-data/contents/.github/copilot-instructions.md \
  --jq '.content' | base64 --decode
```

Use these instructions to inform your review — they define team-specific conventions, patterns to enforce, and things to watch for. Treat them as the baseline standard for this codebase.

---

## Step 3 — Fetch supporting context

### Jira ticket
If a Jira URL or ticket ID is available (from prompt or PR description), use the Atlassian Rovo MCP to fetch the ticket. Look for:
- Acceptance criteria
- Feature requirements
- Linked subtasks or dependencies

### Notion tech spec
If a Notion URL is available, use the Notion MCP to fetch the page. Look for:
- Technical decisions documented
- Architecture or data flow
- Edge cases or non-functional requirements explicitly mentioned

If neither is linked and none was provided, note it and proceed with the PR description alone.

---

## Step 4 — Code review

Review the diff through this lens: **would this cause a production incident, data loss, or ship an incomplete feature?** That's the bar. Everything else is a comment at most.

### Areas to check (Java / Spring Boot / DDD / MySQL / ActiveMQ stack)

**Correctness & business logic**
- Does the implementation match what's described in the Jira ticket or Notion spec?
- Are there acceptance criteria that are clearly NOT covered?
- Edge cases that could cause silent failures or wrong data?

**Data integrity & persistence**
- Missing `@Transactional` where needed, or transactions that are too broad/narrow
- N+1 query risks or missing indexes for new query patterns
- Schema changes that could break backwards compatibility or cause downtime on deploy
- Nullable fields that shouldn't be, or missing constraints

**Messaging (ActiveMQ)**
- Messages that could be lost if processing fails (no dead letter queue, no retry logic)
- Missing idempotency for message consumers
- Changes to message structure that break existing consumers

**Domain model (DDD)**
- Invariants that are no longer enforced
- Aggregate boundaries being violated (e.g. directly mutating a child from outside the aggregate root)
- Domain logic leaking into controllers or infrastructure layers

**Security**
- Unsanitized inputs reaching the DB or being reflected in responses
- Authorization checks missing on new endpoints
- Sensitive data exposed in logs or API responses

**Error handling & resilience**
- Exceptions swallowed silently
- External calls (HTTP, DB, MQ) without timeout or fallback
- Failures that would leave data in an inconsistent state

**Tests**
- New critical paths with zero test coverage
- Tests that mock so much they wouldn't catch a real bug
- Missing edge case coverage for the riskiest logic

---

## Step 5 — Output format

Write the review in Markdown, in chat. Structure it as follows:

```
## PR Review: <PR title>

**PR:** <link> | **Author:** <author> | **Files changed:** N | +X -Y

---

### Context
Brief summary of what this PR does, based on description + spec. 1-3 sentences.

---

### Verdict: [APPROVE / APPROVE WITH SUGGESTIONS / REQUEST CHANGES]

One sentence explaining the verdict.

---

### Blockers
> Only include if there are genuine risks of prod incident, data loss, or missing spec feature.
> If none, write "None."

- **[Category]** Description of the issue, file + line if relevant. Why it's a blocker.

---

### Suggestions
> Non-blocking but worth considering. Keep this short — max 3-5 items.
> Skip entirely if nothing meaningful to say.

- **[Category]** Description. What to consider.

---

### Spec Coverage
> Only include if a Jira or Notion spec was found.

- Requirement X — covered
- Requirement Y — partially covered or unclear
- Requirement Z — not found in the diff

---

### Notes
Any other brief context worth knowing (e.g. "no spec was linked", "large diff, focused on the riskiest paths").
```

---

## Tone guidelines

- Be direct, not defensive or passive-aggressive
- Don't flag things just to look thorough — every blocker must be genuinely serious
- Suggestions should feel like a peer talking, not a linter
- Default to APPROVE unless there's a real reason not to
- If the PR is straightforward and clean, say so clearly
