#!/usr/bin/env bash
# Creates a GitHub Projects v2 board for the given org/repo and sets repository
# variables with the board and field IDs needed by project-board-sync.yml.
#
# Usage: setup-board.sh <org> <repo>
# Requires: gh CLI authenticated with org:write and project scopes.

set -euo pipefail

ORG="${1:?Usage: setup-board.sh <org> <repo>}"
REPO="${2:?Usage: setup-board.sh <org> <repo>}"
BOARD_TITLE="${REPO} Board"

echo "→ Provisioning GitHub Projects v2 board for ${ORG}/${REPO}..."

# ── 1. Resolve org node ID ────────────────────────────────────────────────────
ORG_ID=$(gh api graphql \
  -f query='query($login:String!){organization(login:$login){id}}' \
  -f login="$ORG" \
  --jq '.data.organization.id')

# ── 2. Create project ─────────────────────────────────────────────────────────
CREATE_RESULT=$(gh api graphql -f query='
  mutation($ownerId:ID!, $title:String!) {
    createProjectV2(input:{ownerId:$ownerId, title:$title}) {
      projectV2 { id url }
    }
  }' \
  -f ownerId="$ORG_ID" \
  -f title="$BOARD_TITLE")

PROJECT_ID=$(echo "$CREATE_RESULT" | jq -r '.data.createProjectV2.projectV2.id')
PROJECT_URL=$(echo "$CREATE_RESULT" | jq -r '.data.createProjectV2.projectV2.url')
echo "  ✓ Board created: $PROJECT_URL"

# ── 3. Find the auto-created Status field ────────────────────────────────────
STATUS_FIELD_ID=$(gh api graphql \
  -f query='query($id:ID!){
    node(id:$id){...on ProjectV2{
      fields(first:20){nodes{...on ProjectV2SingleSelectField{id name}}}
    }}
  }' \
  -f id="$PROJECT_ID" \
  --jq '.data.node.fields.nodes[] | select(.name=="Status") | .id')

# ── 4. Set exactly the 5 status columns we need ──────────────────────────────
FIELD_RESULT=$(gh api graphql -f query='
  mutation($projectId:ID!, $fieldId:ID!) {
    updateProjectV2Field(input:{
      projectId: $projectId,
      fieldId:   $fieldId,
      singleSelectOptions: [
        {name:"Backlog",     color:GRAY,   description:""},
        {name:"Ready",       color:BLUE,   description:""},
        {name:"In Progress", color:YELLOW, description:""},
        {name:"In Review",   color:PURPLE, description:""},
        {name:"Done",        color:GREEN,  description:""}
      ]
    }) {
      projectV2Field {
        ...on ProjectV2SingleSelectField { options { id name } }
      }
    }
  }' \
  -f projectId="$PROJECT_ID" \
  -f fieldId="$STATUS_FIELD_ID")

extract_option_id() {
  echo "$FIELD_RESULT" \
    | jq -r ".data.updateProjectV2Field.projectV2Field.options[] | select(.name==\"$1\") | .id"
}

ID_BACKLOG=$(extract_option_id "Backlog")
ID_READY=$(extract_option_id "Ready")
ID_IN_PROGRESS=$(extract_option_id "In Progress")
ID_IN_REVIEW=$(extract_option_id "In Review")
ID_DONE=$(extract_option_id "Done")
echo "  ✓ Status columns configured"

# ── 5. Link the repo to the board ────────────────────────────────────────────
REPO_NODE_ID=$(gh api "repos/${ORG}/${REPO}" --jq '.node_id')
gh api graphql -f query='
  mutation($pid:ID!, $rid:ID!) {
    linkProjectV2ToRepository(input:{projectId:$pid, repositoryId:$rid}) {
      repository { name }
    }
  }' \
  -f pid="$PROJECT_ID" \
  -f rid="$REPO_NODE_ID" > /dev/null
echo "  ✓ Repo linked to board"

# ── 6. Store IDs as GitHub repository variables ───────────────────────────────
echo "  → Setting repository variables..."
declare -A VARS=(
  [PROJECT_BOARD_ID]="$PROJECT_ID"
  [PROJECT_STATUS_FIELD_ID]="$STATUS_FIELD_ID"
  [STATUS_BACKLOG_ID]="$ID_BACKLOG"
  [STATUS_READY_ID]="$ID_READY"
  [STATUS_IN_PROGRESS_ID]="$ID_IN_PROGRESS"
  [STATUS_IN_REVIEW_ID]="$ID_IN_REVIEW"
  [STATUS_DONE_ID]="$ID_DONE"
)

for name in "${!VARS[@]}"; do
  gh variable set "$name" --repo "${ORG}/${REPO}" --body "${VARS[$name]}"
  echo "    $name = ${VARS[$name]}"
done

echo ""
echo "✓ Board setup complete"
echo "  URL: $PROJECT_URL"
echo ""
echo "  project-board-sync.yml will use the repo vars automatically."
echo "  Run 'gh variable list --repo ${ORG}/${REPO}' to verify."
