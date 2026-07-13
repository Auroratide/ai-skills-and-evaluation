FROM node:24-slim

ARG TEST_DIR

ENV DISABLE_AUTOUPDATER=1

RUN apt-get update && apt-get install -y git procps curl rsync \
	&& npm install -g @anthropic-ai/claude-code

RUN useradd -m -u 1001 claude
RUN mkdir -p /work && chown claude:claude /work
USER claude

ARG ACCOUNT_UUID=""
ARG ORG_UUID=""
ARG EMAIL=""

RUN mkdir -p /home/claude/.claude && \
	printf '{\n  "hasCompletedOnboarding": true,\n  "lastOnboardingVersion": "2.1.29",\n  "oauthAccount": {\n    "accountUuid": "%s",\n    "emailAddress": "%s",\n    "organizationUuid": "%s"\n  }\n}\n' \
	"${ACCOUNT_UUID}" "${EMAIL}" "${ORG_UUID}" \
	> /home/claude/.claude.json && \
	chmod 600 /home/claude/.claude.json

WORKDIR /work
COPY ./skills /home/claude/.claude/skills
COPY ./tests/entrypoint.sh /entrypoint.sh
COPY ./tests/${TEST_DIR}/template/ /template
COPY ./tests/${TEST_DIR}/PROMPT.md /evaluation/PROMPT.md
COPY ./tests/${TEST_DIR}/RUBRIC.md /evaluation/RUBRIC.md

ENV CLAUDE_CODE_OAUTH_TOKEN=""

ENTRYPOINT ["/entrypoint.sh"]
