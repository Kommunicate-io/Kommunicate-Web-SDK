#!/usr/bin/env sh
# Fails when a Sentry auth token (sntrys_...) is committed. Tokens must come from
# the SENTRY_AUTH_TOKEN environment variable (Amplify / CI secret), never from the repo.
#   check-sentry-token.sh staged   -> lines being added in the current commit (pre-commit hook)
#   check-sentry-token.sh          -> every tracked file (CI)
PATTERN='sntrys_[A-Za-z0-9+/=_-]{20,}'

if [ "$1" = "staged" ]; then
    found=$(git diff --cached -U0 | grep -E "^\+[^+].*$PATTERN" | wc -l)
else
    found=$(git grep -lE "$PATTERN" | wc -l)
fi

if [ "$found" -gt 0 ]; then
    echo "Sentry auth token (sntrys_...) found in the code. Remove it and set SENTRY_AUTH_TOKEN as a build secret instead."
    exit 1
fi
