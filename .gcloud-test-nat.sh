#!/bin/bash
export PATH="$HOME/google-cloud-sdk/bin:$PATH"
PROJECT_ID="project-c31af50d-0e9f-45fd-a5c"

echo "== NAT status =="
gcloud compute routers get-nat-mapping-info nailong-nat-router \
  --region=us-central1 --project="$PROJECT_ID" \
  --format='table(instance,interfaceNatMappings[0].sourceVirtualIp,interfaceNatMappings[0].natIpPortRanges[0])' 2>&1 | head -10

echo
echo "== Curl from VM =="
gcloud compute ssh nailong-agent --zone=us-central1-a --project="$PROJECT_ID" \
  --tunnel-through-iap \
  --command='echo "outbound:"; curl -sS --max-time 15 -o /dev/null -w "  http=%{http_code} time=%{time_total}s url=%{url_effective}\n" https://download.docker.com/linux/debian/dists/bookworm/Release || echo "  TIMEOUT/FAIL"; echo "dns:"; getent hosts download.docker.com || echo "  no DNS"; echo "ip:"; curl -sS --max-time 10 https://ifconfig.me/ || echo "  no egress IP"'
