#!/bin/bash

set -e

rm -rf /workspace/*
cp -r /template/* /workspace
mkdir -p /workspace/results
touch /workspace/results/execution-output.md

echo "Executing the Skill"
claude --dangerously-skip-permissions -p "$(cat /evaluation/PROMPT.md)" > /workspace/results/execution-output.md

echo "Copying the rubric"
cp /evaluation/RUBRIC.md /workspace/RUBRIC.md

echo "Evaluating the result"
exec claude --dangerously-skip-permissions -p "Execute the evaluate-skill skill." > /workspace/results/evaluation-output.md
