# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

A collection of reusable AI agent skills, each paired with sandbox-executed tests that verify the skill works as intended.

## Running Tests

```bash
# Run a test (path is relative to tests/)
./test.sh frontend-a11y/dialog-test
```

Requires Docker (with the Compose plugin) and a `.env` file (see `.env.example`) with `CLAUDE_CODE_OAUTH_TOKEN` set. Exits `0` and prints `PASS` if the run's `GRADE.md` starts with `PASS`, exits `1` and prints `FAIL` if it starts with `FAIL`, and exits `1` with an `ERROR:` message if `GRADE.md` is missing or invalid.

## Repository Structure

```
skills/<skill-name>/
  SKILL.md               ← real Claude Code Skill: YAML frontmatter (name, description) + instructions
  references/*.md         ← optional detail docs, linked from SKILL.md, read on demand rather than always loaded

skills/evaluate-skill/
  SKILL.md                ← meta-skill: grades a completed test run against RUBRIC.md, writes GRADE.md

tests/<skill-name>/<test-name>/
  template/                ← pristine starting fixture, copied fresh into the sandbox at the start of every run
  PROMPT.md                ← prompt given to `claude` to exercise the skill under test
  RUBRIC.md                ← pass/fail criteria evaluate-skill grades against
  workspace/                ← bind-mounted output dir; wiped and repopulated by every run — not meaningful to edit by hand

tests/Dockerfile            ← shared sandbox image for every test, parameterized by `ARG TEST_DIR`
tests/entrypoint.sh          ← shared entrypoint (see "How a Test Runs" below)
tests/proxy/                  ← tinyproxy image that allowlists sandbox egress by hostname (tests/proxy/filter)

docker-compose.yml            ← defines the `sandbox` and `proxy` services and the network split between them
test.sh                       ← entry point: builds/runs via docker compose, then reads workspace/results/GRADE.md
```

## How a Test Runs

1. `test.sh` exports `.env` and `TEST_DIR`, then runs `docker compose build` and `docker compose run --rm sandbox` (which also brings up the `proxy` service).
2. The sandbox container has no direct route to the internet — it sits on an `internal` Docker network whose only bridge out is the `proxy` service, which denies any CONNECT target not listed in `tests/proxy/filter`.
3. Inside the container, `entrypoint.sh` copies `template/` into `/work` — a container-internal path, *not* the bind-mounted `/workspace` — and works there. The whole `skills/` directory is installed into `~/.claude/skills`, so `claude` can discover and invoke the real skills.
4. It runs `claude --dangerously-skip-permissions -p "$(cat PROMPT.md)"` to exercise the skill under test, capturing output to `results/execution-output.md`.
5. It copies `RUBRIC.md` into `/work`, then runs `claude ... -p "Execute the evaluate-skill skill."` to grade the result, capturing output to `results/evaluation-output.md` and producing `results/GRADE.md`.
6. Only after both `claude` invocations finish does it export `/work` into the bind-mounted `/workspace`, via `rsync -a --safe-links --delete`. This is a deliberate chokepoint: `--safe-links` drops any symlink that's absolute or resolves outside `/work`, so nothing Claude wrote — including a symlink aimed at escaping the sandbox — reaches the host filesystem unfiltered.
7. Back on the host, `test.sh` reads `workspace/results/GRADE.md` and exits `0`/`1` accordingly.

## Adding a New Skill

Create `skills/<name>/SKILL.md` with YAML frontmatter (`name`, `description`) and instructions. Keep the body lean — it's fully loaded into context every time the skill triggers — and push detailed rules or examples into `references/*.md`, linked from `SKILL.md` by relative path, so Claude only reads them when the task actually needs that detail.

## Adding a New Test

Create `tests/<skill-name>/<test-name>/` with `template/`, `PROMPT.md`, and `RUBRIC.md`. No Dockerfile or entrypoint needed — those are shared across all tests. Rubric criteria should be specific and falsifiable, each checkable with a yes/no answer.
