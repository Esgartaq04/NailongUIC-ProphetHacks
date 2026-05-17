#!/bin/bash
set -eu
export PATH="$HOME/google-cloud-sdk/bin:$PATH"
PROJECT_ID="project-c31af50d-0e9f-45fd-a5c"

cd /mnt/c/porper_code_projs/NailongUIC-ProphetHacks
gcloud builds submit \
  --config=cloudbuild.yaml \
  --substitutions=COMMIT_SHA=manual-$(git rev-parse --short HEAD) \
  --project="$PROJECT_ID" \
  --timeout=1800s --async 2>&1 | tee /tmp/last-build.log | tail -10

BUILD_ID=$(grep -oE 'builds/[0-9a-f-]+' /tmp/last-build.log | head -1 | sed 's|builds/||')
echo
echo "BUILD_ID=$BUILD_ID"
echo "$BUILD_ID" > /tmp/last-build-id.txt
