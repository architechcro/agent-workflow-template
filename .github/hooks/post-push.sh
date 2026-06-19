#!/usr/bin/env bash
# Post-push hook — automatically request Copilot review on open PRs
# Install: cp .github/hooks/post-push.sh .git/hooks/post-push && chmod +x .git/hooks/post-push
set -euo pipefail

BRANCH=$(git rev-parse --abbrev-ref HEAD)

# Skip main/develop branches
if [[ "$BRANCH" == "main" || "$BRANCH" == "develop" || "$BRANCH" == "master" ]]; then
  exit 0
fi

# Check if there's an open PR for this branch
PR_NUMBER=$(PAGER=cat GH_PAGER=cat gh pr list --head "$BRANCH" --state open --json number --jq '.[0].number' 2>/dev/null || echo "")

if [[ -n "$PR_NUMBER" ]]; then
  echo "🔍 Open PR #$PR_NUMBER found for branch $BRANCH"
  echo "📋 Copilot review will be auto-requested via GitHub Action"
fi
