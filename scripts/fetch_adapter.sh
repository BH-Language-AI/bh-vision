#!/bin/bash
# Skidanje adaptera sa LUMI scratcha: jump-host -> LUMI, katran kroz stdout.
# Pristupni podaci su lokalni (env/SSH config) — NIKAD u gitu.
# Upotreba: fetch_adapter.sh <remote-adapter-dir> <lokalni-tar.gz>
# Primjer: fetch_adapter.sh /scratch/$LUMI_PROJECT/bh-vision/smo2b-v1/out/adapter-smo2b-v1 /tmp/opencode/adapter-smo2b-v1.tar.gz
set -euo pipefail
: "${JUMP_HOST:?postavi JUMP_HOST=<ssh-alias-sococnog-cvora>}"
: "${LUMI_WRAPPER:?postavi LUMI_WRAPPER=<wrapper-skripta-na-skocnom-cvoru>}"
REMOTE_DIR="${1:?upotreba: fetch_adapter.sh <remote-adapter-dir> <lokalni-tar.gz>}"
LOCAL_TGZ="${2:?upotreba: fetch_adapter.sh <remote-adapter-dir> <lokalni-tar.gz>}"
ssh "$JUMP_HOST" "$LUMI_WRAPPER 'tar czf - -C $(dirname "$REMOTE_DIR") $(basename "$REMOTE_DIR")'" > "$LOCAL_TGZ"
echo "skinuto: $LOCAL_TGZ ($(du -h "$LOCAL_TGZ" | cut -f1))"
tar tzf "$LOCAL_TGZ" | head -8
