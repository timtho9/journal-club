#!/usr/bin/env bash
# Creates (or updates) the journal club labels in a repository.
# Usage: scripts/setup-labels.sh OWNER/REPO
# Needs: GitHub CLI (gh), logged in with access to the repo. Uses only the REST API.
set -euo pipefail
REPO="${1:?Usage: $0 OWNER/REPO}"
DIR="$(cd "$(dirname "$0")" && pwd)"
while IFS=$'\t' read -r name color desc; do
  [ -z "$name" ] && continue
  if gh api "repos/$REPO/labels" -f name="$name" -f color="$color" -f description="$desc" >/dev/null 2>&1; then
    echo "created: $name"
  else
    enc=$(jq -rn --arg s "$name" '$s|@uri')
    gh api -X PATCH "repos/$REPO/labels/$enc" -f color="$color" -f description="$desc" >/dev/null
    echo "updated: $name"
  fi
done < "$DIR/labels.tsv"
echo "Labels set up in $REPO"
