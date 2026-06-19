#!/usr/bin/env bash
# PR Review Resolve — resolves a review thread by ID via GraphQL
# Usage: ./scripts/pr-review-resolve.sh <thread-id>
set -euo pipefail

THREAD_ID="${1:?Usage: $0 <thread-id>}"

echo "✅ Resolving thread: $THREAD_ID"

MUTATION='
mutation($threadId: ID!) {
  resolveReviewThread(input: { threadId: $threadId }) {
    thread {
      id
      isResolved
    }
  }
}'

RESULT=$(PAGER=cat GH_PAGER=cat gh api graphql \
  -f query="$MUTATION" \
  -f threadId="$THREAD_ID")

RESOLVED=$(echo "$RESULT" | jq -r '.data.resolveReviewThread.thread.isResolved')

if [[ "$RESOLVED" == "true" ]]; then
  echo "✅ Thread resolved successfully"
else
  echo "❌ Failed to resolve thread"
  echo "$RESULT" | jq .
  exit 1
fi
