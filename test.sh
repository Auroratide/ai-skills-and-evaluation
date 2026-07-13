TEST_DIR=$1

set -euo pipefail

export $(grep -v '^#' .env | xargs) && docker build -t "$TEST_DIR" -f "tests/Dockerfile" --build-arg TEST_DIR="$TEST_DIR" .
docker run --rm --env-file .env -v "$(pwd)/tests/$TEST_DIR/workspace:/workspace" "$TEST_DIR"

GRADE_FILE="tests/$TEST_DIR/workspace/results/GRADE.md"

if [ ! -f "$GRADE_FILE" ]; then
	echo "ERROR: grade did not exist ($GRADE_FILE)"
	exit 1
fi

read -r GRADE < "$GRADE_FILE"

if [ "$GRADE" = "PASS" ]; then
	echo "PASS"
	exit 0
elif [ "$GRADE" = "FAIL" ]; then
	echo "FAIL"
	exit 1
else
	echo "ERROR: grade was invalid (\"$GRADE\")"
	exit 1
fi
