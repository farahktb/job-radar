#!/bin/sh
# Installs the workflows. Runs before n8n, and does nothing when this version is already installed.
# Change VERSION after editing a file in workflows/ to install it again.
set -e
VERSION=1
DIR="${WORKFLOWS_DIR:-/workflows}"
DONE="${N8N_USER_FOLDER:-/home/node}/.n8n/.job_radar_installed"
if [ -f "$DONE" ] && [ "$(cat "$DONE")" = "$VERSION" ]; then echo "Already up to date"; exit 0; fi
FILES="radarScore1 radarBoards2 radarPage4 radarTelegram5 radarTestAI6"
# The email workflow is installed only once, so an update never removes your mailbox login from it.
# It is not published here: it needs that login first.
[ -f "$DONE" ] || n8n import:workflow --input="$DIR/radarEmails3.json"
for id in $FILES; do n8n import:workflow --input="$DIR/$id.json"; done
for id in $FILES; do n8n publish:workflow --id="$id"; done
echo "$VERSION" > "$DONE"
echo "Installed version $VERSION"
