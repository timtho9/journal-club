#!/usr/bin/env bash
# Creates (or updates) the journal club labels in a repository.
# Usage: scripts/setup-labels.sh OWNER/REPO
# Needs: GitHub CLI (gh), logged in with access to the repo.
set -euo pipefail
REPO="${1:?Usage: $0 OWNER/REPO}"
DIR="$(cd "$(dirname "$0")" && pwd)"
while IFS=$'\t' read -r name color desc; do
  [ -z "$name" ] && continue
  gh label create "$name" --repo "$REPO" --color "$color" --description "$desc" --force
done < "$DIR/labels.tsv"
echo "Labels set up in $REPO"
