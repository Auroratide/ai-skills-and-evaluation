#!/bin/bash

set -euo pipefail

TEST_DIR=$1
SKILL_NAME=$(dirname "$TEST_DIR")

ABLATE=false
if [ "${2:-}" = "--ablate" ]; then
	ABLATE=true
fi

RED='\033[0;31m'
NC='\033[0m'

export $(grep -v '^#' .env | xargs)
export TEST_DIR

if [ "$ABLATE" = true ]; then
	export ABLATE_SKILL="$SKILL_NAME"
	export WORKSPACE_DIR="workspace-ablated"
	SUFFIX=" (ablated — '$SKILL_NAME' not installed)"
	echo "Running without skill '$SKILL_NAME'"
else
	export ABLATE_SKILL=""
	export WORKSPACE_DIR="workspace"
	SUFFIX=""
fi

docker compose build
docker compose run --rm sandbox
docker compose down

WORKSPACE="tests/$TEST_DIR/$WORKSPACE_DIR"
TOOLS_FILE="$WORKSPACE/results/tools-used.txt"
GRADE_FILE="$WORKSPACE/results/GRADE.md"

if [ "$ABLATE" = true ]; then
	# Sanity check that the ablation actually held — if the "excluded"
	# skill still shows up here, the image build didn't strip it and this
	# run isn't a valid negative control.
	if [ -f "$TOOLS_FILE" ] && grep -q "Skill: $SKILL_NAME$" "$TOOLS_FILE"; then
		echo -e "${RED}ERROR: ablation invalid — '$SKILL_NAME' was invoked despite being excluded from the image${NC}"
		exit 1
	fi
else
	# Distinguish "the skill fired but its guidance was wrong" from "the
	# skill never fired at all" — the two failure modes need completely
	# different fixes (skill body vs. skill description), and a bare
	# PASS/FAIL from the rubric alone can't tell them apart.
	if [ -f "$TOOLS_FILE" ] && ! grep -q "Skill: $SKILL_NAME$" "$TOOLS_FILE"; then
		echo -e "${RED}FAIL: skill '$SKILL_NAME' was never invoked${NC}"
		echo
		echo "Tools actually used:"
		cat "$TOOLS_FILE"
		exit 1
	fi
fi

if [ ! -f "$GRADE_FILE" ]; then
	echo -e "${RED}ERROR: grade did not exist ($GRADE_FILE)${NC}"
	exit 1
fi

read -r GRADE < "$GRADE_FILE"

if [ "$GRADE" = "PASS" ]; then
	echo "PASS$SUFFIX"
	exit 0
elif [ "$GRADE" = "FAIL" ]; then
	echo -e "${RED}FAIL$SUFFIX${NC}"
	echo
	cat "$GRADE_FILE"
	exit 1
else
	echo -e "${RED}ERROR: grade was invalid (\"$GRADE\")${NC}"
	exit 1
fi
