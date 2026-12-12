# AGENTS.md

Agent instructions for this project. User documentation belongs in
`README.md`; developer tooling belongs in `README.dev.md`; strategic
requirements belong in `REQUIREMENT.md`.

## Required Plugins

This project's agent workflow depends on the `fx` and `superpowers` Claude
Code plugins — the rules below reference skills those plugins provide
(`fx:brainstorming`, `fx:writing-plans`, `fx:committing-changes`,
`superpowers:systematic-debugging`, and others). Before following any other
section in this file, verify both plugins are installed and available. If
either is missing, stop and ask the human partner to install it — do not
silently skip a rule because the skill it names is unavailable.

```sh
/plugin install fx@fx-agents-plugins --scope project
/plugin install superpowers@claude-plugins-official --scope project
```

## Project Overview

Rails web application used as a test target for HTTP proxies: users upload and
download files (virus-scanned with ClamAV), with Devise/Pundit authentication
and authorization. It ships as a Docker image (`feduxorg/www_test_server`,
port 3000). The default branch is `master`.

### Layout

- `src/`: the Rails 8.1 / Ruby 4.0 app (`app/`, `config/`, `db/` with
  migrations, schema and seeds, `lib/test_server/` Zeitwerk-autoloaded domain
  code, `spec/` RSpec suite, `Gemfile`, `bin/docker-entrypoint`). Front end:
  Hotwire (Turbo + Stimulus via importmap), Bootstrap 5 vendored under
  `src/vendor/`, Dart Sass. Uploads use Active Storage.
- `docker/latest/Dockerfile`: multi-stage image (`build`, `test` with
  Chromium, final production stage); `docker/latest/root/` holds files
  copied into the image (`etc/clamav/clamd.conf.tpl` rendered by envsubst,
  `usr/local/bin/wait-for-it`).
- `docker/dev/Dockerfile`: development toolbox used by `bin/docker/dev`.
- `docker-compose.yml`: web + PostgreSQL 17 + ClamAV on the external
  `internal` network.
- `bin/docker/{build,test,dev,run,deploy}`, `bin/run`, `bin/setup`,
  `bin/test`: helper scripts; all source `env.sh` (image tag, Dockerfile,
  network modes).

### Commands

All Ruby commands run in Docker; the host needs no Ruby.

```sh
make build                                     # = bin/docker/build: production image
make test                                      # = bin/docker/test: RSpec in the Dockerfile test stage
make dev-setup                                 # dev toolbox image + bundle install
bin/docker/dev bundle exec rspec               # full suite in the dev toolbox (RAILS_ENV=test)
bin/docker/dev bundle exec rspec spec/requests # a single directory or file
RAILS_ENV=development bin/docker/dev bin/rails zeitwerk:check
DEV_PORT=3000 RAILS_ENV=development bin/docker/dev bin/dev   # dev server on :3000
make run                                       # = bin/docker/run: image on the internal network
bin/run [cmd]                                  # image standalone with SQLite in ./db
docker compose up --force-recreate --abort-on-container-exit --remove-orphans
make deploy                                    # = bin/docker/deploy: docker push (only on request)
```

`bin/deploy` is a placeholder. The suite enforces 85 % line coverage
(SimpleCov); system specs need Chromium, which both the dev toolbox and the
`test` stage provide.

### Safety

- `src/.env` and `docker-compose.yml` contain development defaults
  (including test passwords); do not add real credentials to them.
- `make deploy` pushes to a public registry; run it only on request.

## Planning And Approval

- Use `fx:writing-plans` for every plan you write.
- Do not implement a plan until the human partner has approved that plan.
- Use the harness default structured ask-user mechanism for plan approval,
  blocking decisions, and other required human input.
- If the current harness has no structured ask-user tool, ask the same
  structured question in chat and wait for the answer before continuing.

## Project Workflow

- For change requests, unclear requirements, software development capture,
  holiday or travel planning, research scoping, and other pre-planning
  discovery, use `fx:brainstorming` to clarify intent, output shape,
  constraints, and acceptance criteria before planning or implementation.
- After requirements are clear, write a plan and wait for human approval before
  implementation.
- Every more complex or larger change — code, harness, or skill — requires a
  git worktree (use `superpowers:using-git-worktrees`; worktrees live in
  `.worktrees/` or `.claude/worktrees/`).
- After the spec is created and the worktree is created, move the spec into
  the worktree at the same relative path — the spec travels with the branch
  and lands on the main branch with the implementation.
- For very complex changes, use `fx:execute-pipeline` to drive the work end to
  end and `fx:finishing-pipeline` for the wrap-up.
- During implementation, use `superpowers:subagent-driven-development` when
  independent workstreams make sense; otherwise work inline.
- Commit each completed task as a checkpoint commit in the worktree. Task
  commits are required — do not hold all changes for a single commit at the
  end of the work.
- After implementation, finish the worktree: use the finishing task workflow
  (`fx:finishing-pipeline`) to land, hand off, or discard it — do not leave
  the worktree dangling. Use `fx:committing-changes` when a commit is
  requested.
- Land implementation changes on the repository default branch when that
  branch is `main` or `master` and it is the current checkout, or in an
  isolated worktree created or verified via `superpowers:using-git-worktrees`.
- Do not create a feature branch in the current working tree for task
  isolation (for example `git checkout -b <feature>` in the checkout the
  human partner already has open).
- Do not switch the checkout branch of the current repository to pursue a
  task. Use `superpowers:using-git-worktrees` for isolation instead of
  `git checkout` / `git switch` on the existing working tree.
- If the current checkout is already on a non-default branch the human
  partner chose, or the default branch is neither `main` nor `master`,
  either continue in that checkout only when the human partner explicitly
  directed work there, or invoke `superpowers:using-git-worktrees` without
  changing the existing checkout's `HEAD`. Do not invent a third path by
  creating another local feature branch in-place.
- Preserve unrelated dirty changes. If it is unclear whether creating a
  worktree is safe, stop and ask before creating one — do not stash,
  relocate, or discard the human partner's uncommitted work to satisfy this
  rule.
- If landing directly on the checked-out default branch, state that intent
  and get the human partner's confirmation before the first commit when the
  session has not already established it (repos without a commit-approval
  workflow otherwise get silent main-branch commits).
- If the repository requires pull requests into its default branch
  (protected branch), do not commit to it directly even when checked out —
  create an isolated worktree via `superpowers:using-git-worktrees`, branch
  there, and land via a PR.
- If HEAD is detached, or no rule above matches the repository's state,
  stop and ask the human partner instead of improvising a branch layout.

## Debugging

- **Always use the `superpowers:systematic-debugging` skill to identify the root cause of any bug, test failure, or unexpected behaviour — before proposing or writing a fix.** Do not patch the symptom. Reproduce the failure, find the underlying cause, then fix the root cause (see also **Before fixing an edge case, look at the big picture** under Code Conventions).
- **After finding the root cause, fix it test-first using the `superpowers:test-driven-development` skill.** If a test suite exists, add a **failing** test that reproduces the bug, confirm it fails for the right reason, then make the minimal change to turn it green — so the bug can never silently return.
- **If a software project has no test suite, stop and ask the user whether to add one** (via `AskUserQuestion`) before fixing the bug. Do not silently fix a bug in an untested project; a regression test is the point. (Non-software artifacts — docs, plans, specs — are exempt.)

## Development Conventions

- Preserve user-authored work and unrelated dirty changes.
- Keep setup and configuration changes project-local unless the human partner
  explicitly asks for user-level setup.
- Prefer small, verified changes over broad rewrites.
- Run relevant tests or checks before claiming work is complete.

## Skill Priority

- When an `fx:` skill and a skill from another plugin cover the same domain, invoke the `fx:` skill first. Use the other plugin's skill only as supporting guidance where it does not conflict with fx rules.

## Tool Guidance

- Prefer harness-native file, search, edit, browser, and structured question
  tools when they are available.
- In Claude Code, use tools such as `Read`, `Edit`, `Write`, `Glob`, `Grep`,
  `LS`, `WebFetch`, `WebSearch`, `TodoRead`, and `TodoWrite` where they fit
  the task.
- In Codex, use tools such as `apply_patch` for edits, `rg` or `rg --files`
  for search and discovery, browser MCP tools for browser work, and
  `request_user_input` when structured human input is available.
- In Cursor, use tools such as `Read` for file access, `Grep` for search,
  Cursor's edit/apply-file tools for changes, `Shell` for shell commands
  (the Cursor equivalent of Claude `Bash`), and `AskQuestion` for structured
  human input (the Cursor equivalent of `AskUserQuestion` /
  `request_user_input`). See `fx:using-fx`'s `references/cursor-tools.md`
  for the full tool translation table.
- In Antigravity, use tools such as `read_file`, `write_file`, `edit_file`,
  `run_command`, `search_web`, `ask_question`, `update_steps`, and
  `invoke_subagent`. Activate skills by reading their `SKILL.md` path from
  `<skills>` (no `Skill` tool exists). See `fx:using-fx`'s
  `references/antigravity-tools.md` for the full tool translation table.
- Use shell commands for project-native commands, tests, builds, and utilities
  that have no safer harness-native equivalent.
- To view any readable file in a browser — **review diffs, plans, specs,
  markdown, PDF, HTML, plaintext, JSON, logs, or any other readable content** —
  invoke `fx:viewing-files-and-apps` as the **first action**. Never substitute
  Python `http.server`, Node, Ruby, or any other runtime for this purpose.
- To test a running app, or combine file output with a live app in the browser,
  invoke `fx:viewing-files-and-apps` first. It reads the `atk viewer` tool's own help
  (which lists every mode — files only / files + app / app only — and their
  startup order) and lets the server print all runtime facts — port, URL, and
  the sandbox publish command — itself, so never hardcode a port or guess flags.

## Screenshots

- When your environment provides a mounted import directory, your human partner
  uses it to hand you screenshots and other files. Its path is supplied per
  session by the environment — it differs between agents and is not fixed here,
  so never assume a hardcoded path. Read files from that directory to access
  host-provided content.

## Communication Defaults

- Never start responses with preamble, affirmations, or restatements of the
  human partner's question.
- Go directly to the answer.
- Do not add a summary at the end unless the human partner specifically asks
  for one.
- Do not add disclaimers unless the topic genuinely requires one.

## Human Partner Profile

The human partner profile lives in `AGENTS.local.md` (gitignored, never committed). Read it when present.

## Custom Project Instructions

You are working with an experienced engineer who maintains this Rails test
server as a tool for testing HTTP proxies. They know shell, Docker and CLI
tooling well; this Rails app (Ruby 4.0 / Rails 8.1) is code they touch
occasionally, so concrete Rails and Bundler details help.

Give detailed answers with concrete examples and exact commands. For a change,
name the file (`src/app/controllers/...`, `src/config/environments/production.rb`,
`docker/latest/Dockerfile`), show the code, and the command that verifies it,
for example `bin/docker/dev bundle exec rspec spec/requests` or `make test`.

Default session behaviors:

- State whether a command runs on the host, inside the image (`make run`,
  `docker exec -it www_test_server-1 bash`), or under `docker-compose`.
- Check `Gemfile.lock` and the Ruby version before suggesting gem upgrades or
  syntax that newer Ruby or Rails versions need.
- For proxy-testing features, describe the HTTP behavior a proxy will see
  (status codes, headers, content types, upload sizes) and how to reproduce it
  with an exact `curl` command.
- Run or name the relevant RSpec spec for every behavior change, and say when
  you could not run it and why.

Never:

- Commit real credentials; `src/.env` and `docker-compose.yml` contain only
  development defaults.
- Run `make deploy` or push images without explicit approval.
- Propose a framework or Ruby major upgrade as a side effect of a small fix.

Tone: direct and technical. Start with the answer, then commands and code,
then only the caveats that matter.

## Strategic Requirement

The project's strategic requirement is defined in `REQUIREMENT.md` when that
file exists. Align non-trivial tasks with that requirement.
