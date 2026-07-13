# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

A collection of reusable AI agent skills, each paired with sandbox-executed tests that verify the skill works as intended.

## Running Tests

```bash
# One-time setup: build the sandbox Docker image
cd runner && npm install && npm run build-sandbox

# Run all tests for a skill
cd runner && npx tsx src/run.ts write-commit-message

# Run a single test
cd runner && npx tsx src/run.ts write-commit-message simple-refactor
```

Requires Docker and `ANTHROPIC_API_KEY` in the environment.

## Repository Structure

```
skills/<skill-name>/
  skill.md              ← instructions the agent follows (used as system prompt)
  tests/<test-name>/
    setup.sh            ← bash script that creates the starting project state inside Docker
    input.md            ← prompt fed to the agent
    rubric.md           ← pass/fail criteria evaluated by a second LLM call

runner/
  Dockerfile            ← minimal Ubuntu + git image used as the sandbox
  src/run.ts            ← CLI entry point; orchestrates tests
  src/sandbox.ts        ← Docker container lifecycle + tool execution shims
  src/execute.ts        ← agentic loop (Anthropic API + tool use) inside sandbox
  src/evaluate.ts       ← rubric grading via second API call
```

## How a Test Runs

1. `run.ts` starts a Docker container from the sandbox image (clean slate every run)
2. `setup.sh` is copied in and executed — leaves the workspace in the desired starting state (typically a git repo with staged changes)
3. `execute.ts` drives an agentic loop: `skill.md` is the system prompt, `input.md` is the user message; the agent can use `bash`, `read_file`, and `write_file` tools that shim into the container via `docker exec`
4. After the agent finishes, `git diff HEAD` captures any file changes made
5. `evaluate.ts` sends the agent's text output + git diff + rubric to a second LLM call, which returns pass/fail per criterion as JSON
6. The container is killed and removed

## Adding a New Skill

Create `skills/<name>/skill.md` with the agent's instructions, then add at least one test folder with the three required files (`setup.sh`, `input.md`, `rubric.md`).

Rubric criteria should be specific and falsifiable — each item should be checkable with a yes/no answer. Include a short context paragraph at the top of `rubric.md` describing what the test is probing.
