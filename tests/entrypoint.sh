#!/bin/bash

set -euo pipefail

WORK=/work

mkdir -p "$WORK"
cp -r /template/* "$WORK"
mkdir -p "$WORK/results"
cd "$WORK"

# Runs claude capturing the full event stream (not just the final message),
# so we retain a record of every tool call — including whether a Skill was
# actually invoked. $1 = prompt, $2 = basename for the result files.
run_claude() {
	local prompt="$1"
	local name="$2"
	local stream="$WORK/results/$name-stream.jsonl"

	claude --dangerously-skip-permissions \
		--output-format stream-json --verbose \
		-p "$prompt" > "$stream"

	# The human-readable final message, extracted from the stream.
	jq -r 'select(.type == "result") | .result' < "$stream" \
		> "$WORK/results/$name-output.md"
}

echo "Executing the Skill"
run_claude "$(cat /evaluation/PROMPT.md)" execution

# Which tools did the agent actually call, and did it invoke a Skill?
# This is the evidence for "did the skill get used at all" vs. "the skill
# was used but wasn't good enough".
echo "Recording tool/skill invocations"
jq -r 'select(.type == "assistant") | .message.content[]?
	| select(.type == "tool_use")
	| if .name == "Skill" then "Skill: \(.input.skill // .input.command // "?")" else .name end' \
	< "$WORK/results/execution-stream.jsonl" \
	| sort | uniq -c | sort -rn \
	> "$WORK/results/tools-used.txt"

echo "--- tools used during execution ---"
cat "$WORK/results/tools-used.txt"
echo "-----------------------------------"

echo "Copying the rubric"
cp /evaluation/RUBRIC.md "$WORK/RUBRIC.md"

echo "Evaluating the result"
run_claude "Execute the evaluate-skill skill." evaluation

# Full session transcripts, as an audit trail of what the agent actually did.
mkdir -p "$WORK/results/transcripts"
find /home/claude/.claude/projects -name '*.jsonl' -exec cp {} "$WORK/results/transcripts/" \; 2>/dev/null || true

# The purpose of this is to prevent Claude from leaking data into the container via symlinks.
# Its actual working space is not volume mounted, and this deterministic process
# puts the output into the volume.
echo "Exporting results to workspace"
rsync -a --safe-links --delete "$WORK"/ /workspace/
