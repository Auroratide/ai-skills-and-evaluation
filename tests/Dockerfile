FROM node:24-slim

ARG TEST_DIR
ARG ABLATE_SKILL=""

ENV DISABLE_AUTOUPDATER=1

RUN apt-get update && apt-get install -y git procps curl rsync jq \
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
COPY --chown=claude:claude ./skills /home/claude/.claude/skills

# For ablation runs: strip the skill under test out of the image entirely,
# so the model structurally cannot discover or invoke it. This is a real
# negative control, unlike asking the model not to use a skill it can see.
RUN if [ -n "$ABLATE_SKILL" ]; then rm -rf "/home/claude/.claude/skills/$ABLATE_SKILL"; fi

COPY ./tests/entrypoint.sh /entrypoint.sh
COPY --chown=claude:claude ./tests/${TEST_DIR}/template/ /template

# Install dependencies at build time, while the image still has normal
# internet access. This bakes node_modules into the image so nothing at
# container runtime needs to reach npm's registry, which the egress
# allowlist otherwise blocks.
RUN if [ -f /template/package.json ]; then cd /template && npm install --no-audit --no-fund; fi

COPY ./tests/${TEST_DIR}/PROMPT.md /evaluation/PROMPT.md
COPY ./tests/${TEST_DIR}/RUBRIC.md /evaluation/RUBRIC.md

ENTRYPOINT ["/entrypoint.sh"]
