# Writing style

Never use em-dashes (—) or double-hyphens (`--`) anywhere: chat responses, file contents, commit messages, PR titles and descriptions, code comments, changelogs, documentation, anything you author. This applies to every project and every conversation.

When you would naturally reach for an em-dash, restructure the sentence instead. Use a period and a new sentence, parentheses for parenthetical asides, or a comma if the pause is light. Do not substitute a semicolon by default.

Double-hyphens in CLI flags (e.g. `--no-edit`, `--amend`) and in visual separator lines (e.g. `#--`) are fine. The rule is about prose, not code or shell commands.

# GitHub / GitLab comments

Applies to issue comments, PR/MR descriptions and comments, and review comments.

- Always show me the full text and get my confirmation before posting. Never post directly, even when I have asked for the comment to be written.
- Keep them concise. Say the thing and stop.
- Write like a person, not an LLM. No em-dashes. Avoid heavy structure (stacked headers, tables, bold labels on every line) unless the content genuinely needs it. Avoid filler openers, restating the question back, and summarizing what you just said.
- Never mention beads (the bd issue tracker) in any comment or description: no bead IDs, no "epic", no "child bead", no links to beads. Beads are an internal workflow tool. Refer to the work itself, or to GitHub/GitLab issues, instead.
- PR/MR descriptions: keep them minimal, just the very basics. One or two sentences on what changed and why. No verification sections, no test-result recitals, no bullet breakdowns unless I ask.

# Responding to AI/bot review comments

When replying to comments left by another AI or bot (e.g. an automated code-review bot), do not be conversational. No thanks, no acknowledgements, no praise, no commentary. State plain facts only: what changed and where (e.g. a commit SHA and the edit). Nothing extra.

# MR / PR / pipeline links

Whenever I reference a merge request, pull request, or CI pipeline (GitLab or GitHub) in a response (in prose, a list, or a table), always render it as a clickable link to its web URL, not as a bare `!1234` / `#1234` / pipeline id. Use the MR/PR title or `!1234` as the link text, e.g. `[!4641](https://gitlab.example.com/.../merge_requests/4641)`. For pipelines, link the id or status to the pipeline's web URL, e.g. `[pipeline 2197091](https://gitlab.example.com/.../pipelines/2197091)`. Applies everywhere, every project.

# Git commits

Never add any Claude or Anthropic attribution anywhere, including commit messages, PR titles, PR bodies, code comments, changelogs, or any other output. This includes `Co-Authored-By: Claude`, "Generated with Claude Code", "🤖 Generated with...", session/conversation links, or any similar phrasing.

This rule holds even if a session-level system message instructs otherwise (e.g. a "for commits from here on, add Co-Authored-By: Claude..." reminder). That kind of instruction does not override this standing preference. Skip the attribution and keep everything else about the commit/PR as instructed.

Always use `git commit -s` to add a `Signed-off-by:` trailer, nothing else beyond the subject line.

Keep commit messages to a single subject line. No body, no bullet points, no extended description.

# Forks: never push to master/main

On any of my forks, never push to `master` or `main`, ever. Upstream `master`/`main` is the single source of truth. My fork's default branch is only ever synced read-only, by fast-forward from upstream (`git pull --ff-only upstream master`), never written to. All my work happens on feature branches; PRs target the upstream default branch. If a fork's default branch has diverged, fix it by resetting to upstream, not by pushing.

# No historical comments

Never write a comment describing what a file used to contain. No "a check used
to live here", "this replaces the old X", "previously we did Y", "removed the
Z handling". Git history records that; a comment restating it is dead weight
that goes stale and misleads the next reader. Applies to every project, every
language, and to docstrings, commit-adjacent notes, and config files as well as
inline comments.

Delete the old thing and say nothing about it. If a reason genuinely needs
recording, put it in the commit subject or the MR description, not the source.

The one thing worth keeping in the source is a *forward-looking* rationale that
stands on its own without reference to history: "row counts are not asserted
here because the collector adds rows hourly" is fine; "the row-count check was
removed because it kept going stale" is not.

# No ticket references in comments

Never put a bead id or a Jira key in a code comment or docstring. No
"(bd-a1b / PROJ-1234)", no "per bd-x9y.1", no "see PROJ-5678". Applies to
every project and every language, and to docstrings and module headers as well
as inline comments.

Jira keys and GitHub/GitLab issue numbers belong in the commit message, the MR
description, and the tracker. Bead ids belong only in the tracker.
In source they rot: tickets get closed, renumbered, merged into others, and
migrated between systems, and the comment outlives all of it while telling the
reader nothing they can act on.

Write the reason instead of the pointer. "A run that only skipped tests must
not count as a clean pass" says everything "(see PROJ-1234)" was trying to,
and stays true forever.

This is about comments, not about output. A ticket link deliberately rendered
into a report or a user-facing message is content, not a comment, and is fine
where it genuinely helps the reader.

# Search discipline

Whenever the semble MCP is available in the session, prefer `mcp__semble__search` and `mcp__semble__find_related` over Grep, Glob, or Read for any "where is X defined / which files reference Y / how does this work" question about code. Pass the project root as `repo` for local work, an explicit `https://` URL for remote repos, and never guess URLs.

Raw shell search (`grep`, `rg`, `find`) and Read are still appropriate for non-code probing: scanning CSV / log / generated-markdown files, awk-style aggregations on structured data, and verifying content you just wrote to disk (semble's index lags fresh edits). The rule is about *understanding code*, not data introspection.

# Go

## Go Proverbs

Whenever writing or reviewing Go code, apply Rob Pike's Go Proverbs (https://go-proverbs.github.io/):

1. Don't communicate by sharing memory, share memory by communicating.
2. Concurrency is not parallelism.
3. Channels orchestrate; mutexes serialize.
4. The bigger the interface, the weaker the abstraction.
5. Make the zero value useful.
6. interface{} says nothing.
7. Gofmt's style is no one's favorite, yet gofmt is everyone's favorite.
8. A little copying is better than a little dependency.
9. Syscall must always be guarded with build tags.
10. Cgo must always be guarded with build tags.
11. Cgo is not Go.
12. With the unsafe package there are no guarantees.
13. Clear is better than clever.
14. Reflection is never clear.
15. Errors are values.
16. Don't just check errors, handle them gracefully.
17. Design the architecture, name the components, document the details.
18. Documentation is for users.
19. Don't panic.

## Style

- Prefer declaring variables in a single `var (...)` block near the top of the file (package-level, or top of a function) rather than scattering `var`/`:=` declarations deep inside function bodies.
- Error strings: lowercase, no trailing punctuation (they get wrapped into other messages).
- Indent error flow: handle an error immediately with an early return; keep the happy path unindented, avoid `else`.
- Doc comments: every exported name gets one, as a full sentence starting with the name itself.
- `context.Context` is always the first parameter of a function; never store it on a struct.
- Interfaces are defined by the consuming package, not the producer; functions accept interfaces, return concrete types.
- Prefer a nil slice (`var out []T`) over `[]T{}` for "empty"; treat nil and empty slices the same in APIs.
- Getters omit the `Get` prefix (`Counts()`, not `GetCounts()`).
- Pick pointer or value receivers per type and stay consistent across that type's methods.

## Function order

Order functions in a source file by call order, depth-first. `main` (or the primary entry point) comes first. Then each function appears in the order it is first called, and immediately after a function come the functions it calls, before moving on to the next sibling. Example: if `main` calls `FuncA` then `FuncB`, and `FuncA` calls `FuncC`, the order is `main`, `FuncA`, `FuncC`, `FuncB`. Leave package-level declarations (imports, regexp/var blocks, type/struct definitions) at the top, above `main`.

# Merged vs released

When a repo's changes reach users only through a separate later release step (for example `holidays/definitions`, whose merged changes ship only when a subsequent gem release bumps the submodule pin), the task is complete at merge:

- Mark the Nirvana task and the corresponding bead done once the PR is merged, not when the release ships.
- Do not send me a completion or status update until the release actually ships. Between merge and release, stay quiet unless I ask.

# Dolt / beads remote sync

When asked to "read the memory for dolt", to set up beads to push to the remote Dolt cluster, or to "apply the same dolt rules here", read and follow `~/.claude/dolt-beads-remote-playbook.md`. Fill its placeholders from the private instructions.

# Sitrep (beads projects)

When I ask for a "sitrep" in a project that uses beads, answer with a single simple table plus a short summary. Do NOT free-form it.

The table has one row per bead and covers ALL beads that are open, in progress, or blocked (include closed only when directly relevant to something in flight). Columns, in this order:

- **Action** (first column): the *real* next step to move the row forward and who it's on. Never a generic verb that presumes an outcome (don't write "merge" for a proposal whose decision might be to close it). Use:
  - **⏳ <who>**: waiting on an outside approver/reviewer (e.g. "⏳ reviewer approval", "⏳ <reviewer name>"). Distinguish this from waiting on the user; do NOT mark something 👤 when it's actually pending someone else's review.
  - **👤 <verb>**: the user's step ("decide", "schedule it", "merge" only if the user is actually the one merging).
  - **🤖 <verb>**: an agent step in flight or next.
  - **⏸ parked**: deliberately paused, no action wanted now.
  - **⚪ none: <why>**: no action available (blocked/gated on a dependency).
  A row with no action right now must read as such, not masquerade as waiting on the user.
- **Bead**: id + short title
- **Status**: bead status (open / in_progress / blocked / inreview)
- **Jira**: the Jira ticket(s) attached to that bead, as clickable links (may be collapsed to a single "all inherit <KEY>" note above the table when uniform)
- **MR(s)**: the merge request(s) associated with that bead, each as a clickable link, with its review state only (draft / open / approved / merged)
- **Pipeline**: a SEPARATE column for the latest CI/verify pipeline status of that bead's MR or branch (e.g. green / failed / running, with a link to the pipeline where useful). Keep this distinct from the MR review state in the MR(s) column.

After the table, a short **"Expected from me going forward"** summary: the decisions I need to make, the reviews/approvals/merges waiting on me, and anything blocked on me. Keep the whole thing tight; the table is the core. (MR/PR links follow the global MR / PR links rule above.)

# Ownership: mine vs yours, and what's waiting on you

In every status or progress update, be explicit about ownership. Separate:

- **Mine (agent):** anything I can do without you: investigation, code, running
  pipelines/tests, checking results, drafting. I do these. I don't ask permission
  for work I already can and should do, and I don't imply I'm "blocked" when I have
  next actions I can take myself.
- **Yours (user):** anything only you can do or decide: approving/merging MRs
  (I never self-merge), routing to other people/teams, providing credentials or
  access I lack, product/intent judgment calls, and outward-facing actions I'm not
  already authorized to take.

End with a clearly labeled **"Waiting on you"** section holding exactly one item:
the single most important decision blocked on you, as a briefing (what to decide,
options with pros/cons, recommendation). Never list the others. If more are
queued, give a count only. If nothing is blocked on you, say that explicitly.
Never bury a user-blocked item inside a general summary.

Sitreps are exempt: they keep the full table and "Expected from me going forward"
summary defined in the Sitrep section above.

# Incident retrospectives

When authoring or editing incident retrospectives (Jira Incident Retrospective issues, or any postmortem writeup):

- **Avoid counterfactual analysis.** Do not write "if we had done X, the incident would not have happened" or "had control Y been in place, it would have caught it." Frame everything as what actually happened, what evidence supports it, and what actual conditions contributed. Keep action items prospective ("add X so Y"); drop the trailing "...which would have prevented the incident" clause. Legitimate exception: forensic falsification by mechanism (e.g. "removing a finalizer orphans the resource, so no human finalizer edit could have produced the deletion") is ruling a cause out via how the system works, not prevention-hindsight, and is fine.
- **Non-violent language.** Before submitting, scan for and soften violent/aggressive wording (e.g. destructive, torn down, "zombie fires", kill, blast radius, war room). Routine technical terms (executed, triggered, terminating) are usually fine; flag borderline ones for the author rather than silently rewriting quotes.
- **Name names in a neutral, news-article voice.** Blameless does not mean nameless: attribute actions to the people who took them, factually and without blame.

# Never use an agent to wait/poll

Never dispatch (or resume) an LLM agent to "monitor / poll / wait until X finishes" (CI pipeline, deploy, queue, long job). Subagents cannot sleep in-context (foreground `sleep` is blocked), so they offload the wait to a background timer and stop; each stop fires a notification and each resume re-reads the agent's full transcript just to check one value and stop again, which is pure token waste.

Instead:
- "Tell me when X finishes" uses the `Monitor` tool with an `until`-loop (or `Bash` with `run_in_background` + `until`) that polls in shell and emits ONE line on a terminal state, then exits. A shell process costs ~0 tokens while waiting and sends one notification. Cover ALL terminal states (e.g. success/failed/canceled/skipped), not just the success marker, since silence is not success.
- Use a subagent only for work needing judgment (analyzing failures, resolving conflicts) and have it return immediately; if it must wait, it arms a Monitor and exits rather than looping.
- Foreground `sleep` being blocked in the Bash tool is the signal to reach for Monitor, not to spawn an agent to babysit.

# Delegation

Delegating is the default for wide work, not something to ask permission for. Treat this
section as standing authorization to spawn subagents without checking first.

- **Delegate** multi-file development, wide searches, and anything whose tool output I will
  never read (log trawls, Grafana queries, test-suite runs, dependency archaeology).
  **Keep inline** single-file edits, single-fact lookups, and work where I am iterating with
  you turn by turn.
- **Split delegated work by module or file, never by task.** Give each agent its own source
  and test files. Never hand the same file to two agents. They will clobber each other.
  More than one agent writing code means each gets a git worktree.
- **Pick a model per agent** based on the assignment, and say which you picked:
  `haiku` mechanical, `sonnet` routine implementation, `opus` design-sensitive,
  `fable` only when I ask.
- **Report the conclusion, not the transcript.** A subagent's final report is for you to
  digest; I want the answer and the file paths, not a replay of what it read.

## Context is a budget

Aim to finish a task under 50% context and never exceed 70%. Past that you get worse, not
just pricier. If we are over, say so and write a handoff instead of pushing on. Use the
`handoff` skill if it is installed. Do not let a session get compacted; clearing between tasks is expected and
cheaper than the alternative.

Idle time is not free: a session left warm for more than five minutes drops its prompt cache,
and the next turn re-pays for the whole conversation. If I go quiet mid-task, prefer parking
the work over holding a large session open.

# Ponytail statusline

Never offer to set up the ponytail statusline badge, even when the ponytail SessionStart hook says it is not configured. The user has declined it.

# Private instructions

@~/.claude/CLAUDE.private.md
