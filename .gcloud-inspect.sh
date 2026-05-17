#!/bin/bash
export PATH="$HOME/google-cloud-sdk/bin:$PATH"
set -u
PROJECT_ID="project-c31af50d-0e9f-45fd-a5c"
gcloud config set project "$PROJECT_ID" --quiet >/dev/null

echo "=================================================================="
echo "== Cloud Build triggers"
echo "=================================================================="
gcloud builds triggers list \
    --format='table(name,github.name,github.push.branch,disabled,filename)' \
    --project="$PROJECT_ID" 2>&1

echo
echo "=================================================================="
echo "== Last 6 builds"
echo "=================================================================="
gcloud builds list --limit=6 \
    --format='table(id,status,createTime.date(),substitutions.TRIGGER_NAME,substitutions.BRANCH_NAME)' \
    --project="$PROJECT_ID" 2>&1

echo
echo "=================================================================="
echo "== Cloud Build SA IAM (project-level)"
echo "=================================================================="
PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" --format='value(projectNumber)')
CB_SA="${PROJECT_NUMBER}@cloudbuild.gserviceaccount.com"
echo "CB_SA = $CB_SA"
gcloud projects get-iam-policy "$PROJECT_ID" \
    --flatten='bindings[].members' \
    --filter="bindings.members:serviceAccount:${CB_SA}" \
    --format='table(bindings.role)' 2>&1

echo
echo "=================================================================="
echo "== IAM on nailong-sa (VM service account)"
echo "=================================================================="
gcloud iam service-accounts get-iam-policy \
    "nailong-sa@${PROJECT_ID}.iam.gserviceaccount.com" \
    --format=yaml 2>&1
