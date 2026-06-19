#!/usr/bin/env bash
# PR Review Monitor — polls GitHub until Copilot review is complete
# Usage: ./scripts/pr-review-monitor.sh <owner/repo> <pr-number> [timeout_seconds]
set -euo pipefail

REPO="${1:?Usage: $0 <owner/repo> <pr-number> [timeout]}"
PR_NUMBER="${2:?Usage: $0 <owner/repo> <pr-number> [timeout]}"
TIMEOUT="${3:-600}"
INTERVAL=30

echo "⏳ Monitoring PR #$PR_NUMBER for Copilot review completion..."
echo "   Repo: $REPO | Timeout: ${TIMEOUT}s | Poll interval: ${INTERVAL}s"

START=$(date +%s)

while true; do
  ELAPSED=$(( $(date +%s) - START ))
  if (( ELAPSED > TIMEOUT )); then
    echo "⏰ Timeout reached (${TIMEOUT}s). Review may still be pending."
    exit 1
  fi

  # Check reviews via gh CLI
  REVIEW_STATE=$(PAGER=cat GH_PAGER=cat gh api \
    "repos/$REPO/pulls/$PR_NUMBER/reviews" \
    --jq '[.[] | select(.user.login == "copilot-pull-request-reviewer")] | last | .state // "PENDING"' \
    2>/dev/null || echo "PENDING")

  if [[ "$REVIEW_STATE" == "CHANGES_REQUESTED" || "$REVIEW_STATE" == "APPROVED" || "$REVIEW_STATE" == "COMMENTED" ]]; then
    echo "✅ Copilot review complete! State: $REVIEW_STATE"
    exit 0
  fi

  echo "   [${ELAPSED}s] Review state: $REVIEW_STATE — waiting..."
  sleep "$INTERVAL"
done
