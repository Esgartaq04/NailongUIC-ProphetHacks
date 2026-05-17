#!/bin/bash
set -eu
export PATH="$HOME/google-cloud-sdk/bin:$PATH"
PROJECT_ID="project-c31af50d-0e9f-45fd-a5c"
REGION="us-central1"
ROUTER_NAME="nailong-nat-router"
NAT_NAME="nailong-nat-gw"

echo "==> Creating Cloud Router '${ROUTER_NAME}' in ${REGION}..."
gcloud compute routers create "$ROUTER_NAME" \
  --network=default \
  --region="$REGION" \
  --project="$PROJECT_ID" \
  --quiet 2>&1 | tail -3 || echo "    (router may already exist, continuing)"

echo
echo "==> Creating Cloud NAT gateway '${NAT_NAME}'..."
gcloud compute routers nats create "$NAT_NAME" \
  --router="$ROUTER_NAME" \
  --region="$REGION" \
  --project="$PROJECT_ID" \
  --auto-allocate-nat-external-ips \
  --nat-all-subnet-ip-ranges \
  --enable-logging \
  --quiet 2>&1 | tail -3 || echo "    (NAT may already exist, continuing)"

echo
echo "==> Verifying NAT..."
gcloud compute routers describe "$ROUTER_NAME" \
  --region="$REGION" --project="$PROJECT_ID" \
  --format='value(nats[].name,nats[].sourceSubnetworkIpRangesToNat)'

echo
echo "==> Waiting 20s for NAT to be active..."
sleep 20

echo
echo "==> Testing outbound internet from VM..."
gcloud compute ssh nailong-agent --zone=us-central1-a --project="$PROJECT_ID" \
  --tunnel-through-iap \
  --command='curl -sS --max-time 10 -o /dev/null -w "HTTP %{http_code} from docker.com in %{time_total}s\n" https://download.docker.com/ || echo "still no internet"'
