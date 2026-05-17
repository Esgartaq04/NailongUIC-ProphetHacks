#!/bin/bash
export PATH="$HOME/google-cloud-sdk/bin:$PATH"
BUILD_ID="${1:-5964fdd4-d97a-4f30-b276-0db7c5c6caeb}"

echo "== Step 4 tail =="
gcloud logging read \
  "resource.type=\"build\" AND resource.labels.build_id=\"$BUILD_ID\" AND textPayload:\"Step #4\"" \
  --project=project-c31af50d-0e9f-45fd-a5c \
  --limit=200 --order=asc \
  --format='value(textPayload)' 2>&1 | tail -20

echo
echo "== Step 5 tail =="
gcloud logging read \
  "resource.type=\"build\" AND resource.labels.build_id=\"$BUILD_ID\" AND textPayload:\"Step #5\"" \
  --project=project-c31af50d-0e9f-45fd-a5c \
  --limit=200 --order=asc \
  --format='value(textPayload)' 2>&1 | tail -40

echo
echo "== Final status =="
gcloud builds describe "$BUILD_ID" --project=project-c31af50d-0e9f-45fd-a5c \
  --format='table(status,finishTime,steps[].id,steps[].status)'
