---
name: evaluate-skill
description: Use when judging the execution of a skill against a rubric.
---

Note that when evaluating a skill, the skill being tested has already been executed. Do not re-execute it.

## Instructions

1. Find the `RUBRIC.md` file in the top level of the workspace.
2. For each critereon in the RUBRIC, judge whether the resultant worksplace
3. Create in the `results` directory a file called `GRADE.md`. It must follow the format specified in Grade Format.

## Grade Format

At the top of the file is a single word: `PASS` or `FAIL`. It is `PASS` if every single critera passed, and `FAIL` if any single criterion failed.

Then a heading `## Details`. Under the Details heading, list each criterion tested and whether it passed or failed. Use the following format:

1. [PASS] Details about this criterion.
2. [FAIL] Details about this criterion and how it fails.

