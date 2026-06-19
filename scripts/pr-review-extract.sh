#!/usr/bin/env bash
# PR Review Extract — extracts unresolved review threads as structured JSON
# Usage: ./scripts/pr-review-extract.sh <owner/repo> <pr-number>
set -euo pipefail

REPO="${1:?Usage: $0 <owner/repo> <pr-number>}"
PR_NUMBER="${2:?Usage: $0 <owner/repo> <pr-number>}"

# Split owner/repo
OWNER="${REPO%%/*}"
REPO_NAME="${REPO##*/}"

echo "📋 Extracting unresolved threads from PR #$PR_NUMBER..."

# GraphQL query for review threads
QUERY='
query($owner: String!, $repo: String!, $pr: Int!) {
  repository(owner: $owner, name: $repo) {
    pullRequest(number: $pr) {
      reviewThreads(first: 100) {
        nodes {
          id
          isResolved
          isOutdated
          path
          line
          comments(first: 10) {
            nodes {
              id
              body
              author { login }
              createdAt
            }
          }
        }
      }
    }
  }
}'

RESULT=$(PAGER=cat GH_PAGER=cat gh api graphql \
  -f query="$QUERY" \
  -f owner="$OWNER" \
  -f repo="$REPO_NAME" \
  -F pr="$PR_NUMBER")

# Filter to unresolved, non-outdated threads and format as JSON
echo "$RESULT" | jq '[
  .data.repository.pullRequest.reviewThreads.nodes[]
  | select(.isResolved == false and .isOutdated == false)
  | {
      thread_id: .id,
      file: .path,
      line: .line,
      comments: [.comments.nodes[] | {
        id: .id,
        author: .author.login,
        body: .body,
        created: .createdAt
      }]
    }
]'
