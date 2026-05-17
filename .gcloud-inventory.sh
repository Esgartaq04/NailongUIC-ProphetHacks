#!/bin/bash
export PATH="$HOME/google-cloud-sdk/bin:$PATH"
PROJECT_ID="project-c31af50d-0e9f-45fd-a5c"

echo "================================================"
echo "== Enabled APIs (filtered)"
echo "================================================"
gcloud services list --enabled --project="$PROJECT_ID" \
  --filter='config.name:(cloudbuild OR compute OR artifactregistry OR secretmanager OR iap)' \
  --format='value(config.name)' 2>&1

echo
echo "================================================"
echo "== Artifact Registry repos"
echo "================================================"
gcloud artifacts repositories list --project="$PROJECT_ID" \
  --format='table(name.basename(),format,location)' 2>&1

echo
echo "================================================"
echo "== Compute Engine instances"
echo "================================================"
gcloud compute instances list --project="$PROJECT_ID" \
  --format='table(name,zone.basename(),status,machineType.basename())' 2>&1

echo
echo "================================================"
echo "== Secret Manager secrets"
echo "================================================"
gcloud secrets list --project="$PROJECT_ID" \
  --format='table(name.basename(),createTime.date())' 2>&1

echo
echo "================================================"
echo "== Service accounts (custom only)"
echo "================================================"
gcloud iam service-accounts list --project="$PROJECT_ID" \
  --filter='NOT email:*@developer.gserviceaccount.com AND NOT email:*@cloudbuild.gserviceaccount.com AND NOT email:*@compute-system.iam.gserviceaccount.com' \
  --format='table(email,displayName)' 2>&1

echo
echo "================================================"
echo "== Cloud Build connections / GitHub linkage"
echo "================================================"
gcloud builds connections list --region=us-central1 --project="$PROJECT_ID" --format='table(name.basename(),github_config.appInstallationId,installationState.stage)' 2>&1 || echo "(no v2 connections / region us-central1)"
echo "---"
gcloud alpha builds repositories list --connection=- --region=us-central1 --project="$PROJECT_ID" 2>&1 | head -5 || true
