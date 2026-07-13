#!/bin/bash

set -euo pipefail

TEST_DIR=$1
SKILL_NAME=$(dirname "$TEST_DIR")

RED='\033[0;31m'
NC='\033[0m'

export $(grep -v '^#' .env | xargs)
export TEST_DIR

docker compose build
docker compose run --rm sandbox
docker compose down

WORKSPACE="tests/$TEST_DIR/workspace"
TOOLS_FILE="$WORKSPACE/results/tools-used.txt"
GRADE_FILE="$WORKSPACE/results/GRADE.md"

# Distinguish "the skill fired but its guidance was wrong" from "the skill
# never fired at all" — the two failure modes need completely different
# fixes (skill body vs. skill description), and a bare PASS/FAIL from the
# rubric alone can't tell them apart.
if [ -f "$TOOLS_FILE" ] && ! grep -q "Skill: $SKILL_NAME$" "$TOOLS_FILE"; then
	echo -e "${RED}FAIL: skill '$SKILL_NAME' was never invoked${NC}"
	echo
	echo "Tools actually used:"
	cat "$TOOLS_FILE"
	exit 1
fi

if [ ! -f "$GRADE_FILE" ]; then
	echo -e "${RED}ERROR: grade did not exist ($GRADE_FILE)${NC}"
	exit 1
fi

read -r GRADE < "$GRADE_FILE"

if [ "$GRADE" = "PASS" ]; then
	echo "PASS"
	exit 0
elif [ "$GRADE" = "FAIL" ]; then
	echo -e "${RED}FAIL${NC}"
	echo
	cat "$GRADE_FILE"
	exit 1
else
	echo -e "${RED}ERROR: grade was invalid (\"$GRADE\")${NC}"
	exit 1
fi
