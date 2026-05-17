#!/bin/bash
set -eu
export PATH="$HOME/google-cloud-sdk/bin:$PATH"
PROJECT_ID="project-c31af50d-0e9f-45fd-a5c"
ZONE="us-central1-a"
VM_NAME="nailong-agent"

echo "==> Enabling OS Login on instance ${VM_NAME}..."
gcloud compute instances add-metadata "$VM_NAME" \
  --zone="$ZONE" \
  --project="$PROJECT_ID" \
  --metadata=enable-oslogin=TRUE \
  --quiet | tail -5

echo
echo "==> Verifying metadata..."
gcloud compute instances describe "$VM_NAME" \
  --zone="$ZONE" --project="$PROJECT_ID" \
  --format='value(metadata.items.filter("key:enable-oslogin").extract(value))'

echo
echo "==> Re-submitting Cloud Build..."
cd /mnt/c/porper_code_projs/NailongUIC-ProphetHacks
gcloud builds submit \
  --config=cloudbuild.yaml \
  --substitutions=COMMIT_SHA=manual-$(git rev-parse --short HEAD) \
  --project="$PROJECT_ID" \
  --timeout=1800s --async 2>&1 | tail -20
