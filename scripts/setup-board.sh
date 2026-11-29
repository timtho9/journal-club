#!/usr/bin/env bash
# Creates the journal club Project board and links it to the repository.
# Usage: scripts/setup-board.sh OWNER REPO [TITLE]
#   OWNER  GitHub user or organization that will own the board (e.g. timtho9, or the lab org)
#   REPO   repository name under OWNER (e.g. journal-club)
# Needs: GitHub CLI (gh) with the "project" scope:  gh auth refresh -s project
# A few things GitHub only allows in the web UI are printed at the end.
set -euo pipefail
OWNER="${1:?Usage: $0 OWNER REPO [TITLE]}"
REPO="${2:?Usage: $0 OWNER REPO [TITLE]}"
TITLE="${3:-Journal Club}"

echo "Creating project \"$TITLE\" for $OWNER ..."
NUMBER=$(gh project create --owner "$OWNER" --title "$TITLE" --format json --jq .number)
PROJECT_ID=$(gh project view "$NUMBER" --owner "$OWNER" --format json --jq .id)
URL=$(gh project view "$NUMBER" --owner "$OWNER" --format json --jq .url)

gh project edit "$NUMBER" --owner "$OWNER" \
  --description "Papers for the AG Kreiter journal club. One issue per paper, created by the weekly scan." >/dev/null

# Replace the default Status options (Todo / In Progress / Done) with our columns.
STATUS_ID=$(gh project field-list "$NUMBER" --owner "$OWNER" --format json \
  --jq '.fields[] | select(.name=="Status") | .id')
gh api graphql -f query='
mutation($field: ID!) {
  updateProjectV2Field(input: {
    fieldId: $field,
    singleSelectOptions: [
      {name: "To evaluate", color: GRAY,   description: "New from the weekly scan, nobody has looked yet"},
      {name: "To present",  color: BLUE,   description: "Picked for a journal club session"},
      {name: "Presented",   color: GREEN,  description: "Discussed in journal club"},
      {name: "Rejected",    color: RED,    description: "Not relevant enough"}
    ]
  }) { projectV2Field { ... on ProjectV2SingleSelectField { name options { name } } } }
}' -f field="$STATUS_ID" >/dev/null

# Extra fields for the board
gh project field-create "$NUMBER" --owner "$OWNER" --name "Presenter" --data-type TEXT >/dev/null
gh project field-create "$NUMBER" --owner "$OWNER" --name "Session date" --data-type DATE >/dev/null

# Link the repo so its issues show up under the project
gh project link "$NUMBER" --owner "$OWNER" --repo "$OWNER/$REPO" >/dev/null

cat <<MSG

Board created: $URL

Finish these three steps in the browser (GitHub has no API for them):
 1. Views: open the board, click the view tab's menu > Layout > Board, and rename the view to "Board".
    Columns come from the Status field, so they show up as To evaluate / To present / Presented / Rejected.
 2. Workflows (menu ... > Workflows):
    - "Auto-add to project": turn on, repository $REPO, filter:  is:issue label:paper
    - "Item added to project": set Status to "To evaluate"
    - "Item closed": set Status to "Presented"  (optional)
 3. Settings > Manage access: add lab members (Write), or set visibility as you like.
MSG
