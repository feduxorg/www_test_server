# Fill Strategic Requirement Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Plan-ID:** a3f7cf10

**Goal:** Replace the template stub in `REQUIREMENT.md` with the strategic requirement of the HTTP-proxy test server, derived from `AGENTS.md`, `README.md`, `README.dev.md` and `src/`.

**Architecture:** Doc-only change: one task rewrites `REQUIREMENT.md` (five template headings kept), adds one `CHANGES.llm.md` entry and commits both together with this plan on `master`.

**Tech Stack:** Markdown.

## Current State

- Branch `master`, tracking `origin/master`; `git rev-list --count @{u}..HEAD` = `0` (no unpushed commits); working tree clean before this plan was written.
- `REQUIREMENT.md` is byte-identical to the fx 9.16.0 template stub.
- `docs/fx/plans/` did not exist; this plan file is the only new (untracked) path.
- `.tmp/` is git-ignored, so `.tmp/commit-task-1*.txt` never shows up in `git status`.

## Global Constraints

- Work on the current default branch checkout (`master`); no new branch, no push.
- Stage explicit paths only; never `git add -A`; leave pre-existing untracked/dirty user files alone.
- Commits use `git commit -F .tmp/commit-task-N.txt` with subject `checkpoint(fill-strategic-requirement): task <N> — <summary>` and trailers `Plan-ID: a3f7cf10` and `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Never run `make deploy` or push images; never add real credentials (`src/.env`, `docker-compose.yml` hold development defaults only).
- Record the change in `CHANGES.llm.md` under `## [Unreleased]`, newest entry on top, in the existing wrapped format (`- <date> <what> — <why> — verification: <how>`).
- `README.md` / `README.dev.md` stay unchanged (no `make` target or `bin/` script changes).

## Progress And Commit Linkage

When the task is done, tick its boxes (`- [x]`) and add one `- Commit: <full-40-char-sha>` line per checkpoint commit directly under the task heading. Every checkpoint commit carries the `Plan-ID: a3f7cf10` trailer, so `git log --grep='Plan-ID: a3f7cf10'` finds all commits of this plan regardless of the plan's filename.

---

### Task 1: Fill strategic requirement

**Files:**
- Modify: `REQUIREMENT.md` (whole file, currently the 20-line template stub)
- Modify: `CHANGES.llm.md:9` (new first entry under `## [Unreleased]`)
- Create (commit): `docs/fx/plans/2026-12-12-fill-strategic-requirement.md`

**Interfaces:**
- Consumes: nothing.
- Produces: `REQUIREMENT.md` referenced by `AGENTS.md` § Strategic Requirement and `README.md` § For agents and contributors.

- [ ] **Step 1: Verify the baseline**

Run: `grep -c 'One sentence that states the project' REQUIREMENT.md && git status --short`
Expected:
```text
1
?? docs/
```

- [ ] **Step 2: Write `REQUIREMENT.md`**

Replace the whole file with:

```markdown
# Strategic Requirement

`www_test_server` is a Rails web application that serves as a controllable test target for HTTP proxies, so proxy behaviour (content scanning, header handling, timeouts, uploads, downloads, DNS and WHOIS lookups) can be reproduced with exact requests against a known server.

## Goals

- Offer deterministic test endpoints under `/test_server/`: generated plain, random and EICAR strings and streams (with `count`, `base64`, `gzip`, `wait`), reflectors for request headers, body, parameters and client IP, active content, and DNS/WHOIS triggers.
- Let users upload and download files through the proxy, with uploads virus-scanned by ClamAV, and access controlled by Devise (approved users) and Pundit (only admins manage users and files).
- Ship as one Docker image (`feduxorg/www_test_server`, port 3000) that starts with SQLite by default, or runs as a full stack with Postgres 11 and ClamAV via `docker-compose.yml`.

## Non-Goals

- Not a public production service: credentials in `src/.env` and `docker-compose.yml` are development defaults only.
- No framework or Ruby major upgrade as a side effect of small fixes (Rails 5.2 on Ruby 2.6 stays until a dedicated upgrade is decided).
- Not a proxy itself; it only provides the server side a proxy is tested against.

## Constraints

- Legacy stack: Rails 5.2, Ruby 2.6 (`docker/latest/Dockerfile`), Bundler versions per `src/Gemfile.lock`; the RSpec suite in `src/spec/` often runs more easily inside the image than on the host.
- Full-stack runs need an existing external Docker network `internal`; `bin/docker/build` builds with `--network internal` unless `CI_NETWORK_MODE` overrides it.
- `make deploy` pushes to the public Docker Hub registry and runs only on explicit request.
- [Open: Which HTTP proxies or proxy features is the server currently used to test, and are new endpoints still planned, or is it in maintenance-only mode?]

## Acceptance Criteria

- `make build` builds the image from `docker/latest/Dockerfile`, and `docker run --rm -p 3000:3000 feduxorg/www_test_server` serves the dashboard at `http://localhost:3000/`.
- `curl -s 'http://localhost:3000/test_server/string/plain?count=100'` returns generated content, and `curl -s -H 'X-Test: 1' 'http://localhost:3000/test_server/reflectors/request_headers'` shows the `X-Test` header.
- `curl -s 'http://localhost:3000/test_server/string/eicar'` returns the EICAR test string, so a scanning proxy in between blocks it.
- `(cd src && bundle exec rspec)` passes, run on the host or inside the image.
```

- [ ] **Step 3: Verify the new content**

Run: `grep -c 'One sentence that states the project\|\[Primary goal\|\[Observable condition' REQUIREMENT.md; grep -c '^## \(Goals\|Non-Goals\|Constraints\|Acceptance Criteria\)$' REQUIREMENT.md; head -1 REQUIREMENT.md`
Expected:
```text
0
4
# Strategic Requirement
```

- [ ] **Step 4: Add the `CHANGES.llm.md` entry**

Insert these lines directly below `## [Unreleased]` and its blank line (above the existing 2026-12-12 setup entry):

```markdown
- 2026-12-12 Filled REQUIREMENT.md with the strategic requirement of the
  HTTP-proxy test server (one open question on current proxy targets) —
  replaces the fx template stub — verification: grep shows no template
  placeholders and all five headings.
```

Run: `sed -n '7,13p' CHANGES.llm.md`
Expected: line 7 `## [Unreleased]`, line 8 empty, lines 9-12 the new entry, line 13 starting `- 2026-12-12 Added agent setup (fx 9.16.0)`.

- [ ] **Step 5: Commit**

Write `.tmp/commit-task-1.txt`:

```text
checkpoint(fill-strategic-requirement): task 1 — fill REQUIREMENT.md

Replace the fx template stub with the strategic requirement of the
HTTP-proxy test server, derived from AGENTS.md, README.md and src/.
One open question on current proxy targets is marked in Constraints.

Plan-ID: a3f7cf10
Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

Run:
```bash
git add REQUIREMENT.md CHANGES.llm.md docs/fx/plans/2026-12-12-fill-strategic-requirement.md
git commit -F .tmp/commit-task-1.txt
git status --short
```
Expected: commit succeeds; `git status --short` prints nothing.

- [ ] **Step 6: Record plan progress**

Tick Steps 1-6 in this file and add `- Commit: <sha from git rev-parse HEAD>` under the Task 1 heading. Write `.tmp/commit-task-1b.txt`:

```text
checkpoint(fill-strategic-requirement): task 1 — record plan progress

Plan-ID: a3f7cf10
Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
```

Run:
```bash
git add docs/fx/plans/2026-12-12-fill-strategic-requirement.md
git commit -F .tmp/commit-task-1b.txt
git status --short && git log --oneline -2 && git rev-list --count @{u}..HEAD
```
Expected: `git status --short` prints nothing; the two checkpoint commits are on top; `2` unpushed commits (do not push).
