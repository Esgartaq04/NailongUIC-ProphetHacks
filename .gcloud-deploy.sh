#!/bin/bash
# One-off: patch missing IAM bindings, then submit a Cloud Build deploy from
# the current local source tree.  Intentionally does NOT create a GitHub
# trigger — that requires manual GitHub App authorisation in the Console.
set -eu
export PATH="$HOME/google-cloud-sdk/bin:$PATH"

PROJECT_ID="project-c31af50d-0e9f-45fd-a5c"
REPO_ROOT="/mnt/c/porper_code_projs/NailongUIC-ProphetHacks"
PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" --format='value(projectNumber)')
SA_EMAIL="nailong-sa@${PROJECT_ID}.iam.gserviceaccount.com"

# Grant the Compute Engine default SA (Cloud Build's post-Jun-2024 default
# build SA) every role it needs.  This is idempotent.
COMPUTE_CB_SA="serviceAccount:${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"
for role in \
    roles/compute.osAdminLogin \
    roles/iap.tunnelResourceAccessor \
    roles/artifactregistry.writer \
    roles/compute.viewer \
    roles/logging.logWriter \
    roles/storage.objectViewer; do
  echo "==> +${role} on ${COMPUTE_CB_SA}"
  gcloud projects add-iam-policy-binding "$PROJECT_ID" \
    --member="$COMPUTE_CB_SA" --role="$role" --quiet >/dev/null
done

echo "==> +roles/iam.serviceAccountUser on ${SA_EMAIL}"
gcloud iam service-accounts add-iam-policy-binding "$SA_EMAIL" \
  --member="$COMPUTE_CB_SA" \
  --role="roles/iam.serviceAccountUser" \
  --project="$PROJECT_ID" --quiet >/dev/null

echo
echo "=================================================================="
echo "== Submitting one-off Cloud Build (this runs lint/test/build/deploy)"
echo "=================================================================="
cd "$REPO_ROOT"
# Don't use --ignore-file=.dockerignore — that file excludes deploy/, but the
# cloudbuild upload-deploy-script step needs deploy/vm-deploy.sh in the tarball.
# Default behaviour uses .gcloudignore or falls back to .gitignore (which we
# just updated to exclude the 90 MB gcloud-cli tarball + vendored SDK).
gcloud builds submit \
  --config=cloudbuild.yaml \
  --substitutions=COMMIT_SHA=manual-$(git rev-parse --short HEAD) \
  --project="$PROJECT_ID" \
  --timeout=1800s 2>&1
