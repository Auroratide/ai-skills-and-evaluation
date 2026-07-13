#!/bin/bash

set -e

WORK=/work

mkdir -p "$WORK"
cp -r /template/* "$WORK"
mkdir -p "$WORK/results"
touch "$WORK/results/execution-output.md"
cd "$WORK"

echo "Executing the Skill"
claude --dangerously-skip-permissions -p "$(cat /evaluation/PROMPT.md)" > "$WORK/results/execution-output.md"

echo "Copying the rubric"
cp /evaluation/RUBRIC.md "$WORK/RUBRIC.md"

echo "Evaluating the result"
claude --dangerously-skip-permissions -p "Execute the evaluate-skill skill." > "$WORK/results/evaluation-output.md"

# The purpose of this is to prevent Claude from leaking data into the container via symlinks.
# Its actual working space is not volume mounted, and this deterministic process
# puts the output into the volume.
echo "Exporting results to workspace"
rsync -a --safe-links --delete "$WORK"/ /workspace/
