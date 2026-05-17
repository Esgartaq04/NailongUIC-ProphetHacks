#!/bin/bash
export PATH="$HOME/google-cloud-sdk/bin:$PATH"
PROJECT_ID="project-c31af50d-0e9f-45fd-a5c"
ZONE="us-central1-a"
VM_NAME="nailong-agent"

echo "== ps on VM =="
gcloud compute ssh "$VM_NAME" --zone="$ZONE" --project="$PROJECT_ID" \
  --tunnel-through-iap \
  --command='ps auxf | head -40' 2>&1 | tail -50

echo
echo "== docker images =="
gcloud compute ssh "$VM_NAME" --zone="$ZONE" --project="$PROJECT_ID" \
  --tunnel-through-iap \
  --command='sudo docker images 2>&1 || echo no-docker; ls -la /opt/nailong/ 2>&1' 2>&1 | tail -25

echo
echo "== running containers =="
gcloud compute ssh "$VM_NAME" --zone="$ZONE" --project="$PROJECT_ID" \
  --tunnel-through-iap \
  --command='sudo docker ps -a 2>&1 || echo no-docker' 2>&1 | tail -15
