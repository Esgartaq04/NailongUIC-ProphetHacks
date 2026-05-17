#!/bin/bash
export PATH="$HOME/google-cloud-sdk/bin:$PATH"
PROJECT_ID="project-c31af50d-0e9f-45fd-a5c"
BUILD_ID="${1:-5964fdd4-d97a-4f30-b276-0db7c5c6caeb}"

echo "== Build $BUILD_ID =="
gcloud builds describe "$BUILD_ID" --project="$PROJECT_ID" \
  --format='value(status,startTime,finishTime)'

echo
echo "== Steps =="
gcloud builds describe "$BUILD_ID" --project="$PROJECT_ID" \
  --format='table(steps[].id,steps[].status,steps[].timing.endTime.date(),steps[].name)'

echo
echo "== Only Step #4 'upload-deploy-script' logs =="
gcloud logging read \
  "resource.type=\"build\" AND resource.labels.build_id=\"$BUILD_ID\" AND textPayload:\"Step #4\"" \
  --project="$PROJECT_ID" \
  --limit=120 \
  --order=asc \
  --format='value(textPayload)' 2>&1 | tail -60

echo
echo "== Final ERROR records =="
gcloud logging read \
  "resource.type=\"build\" AND resource.labels.build_id=\"$BUILD_ID\" AND (textPayload:\"ERROR\" OR textPayload:\"Permission denied\" OR textPayload:\"actAs\" OR textPayload:\"unauthorized\")" \
  --project="$PROJECT_ID" \
  --limit=30 \
  --order=asc \
  --format='value(textPayload)' 2>&1
