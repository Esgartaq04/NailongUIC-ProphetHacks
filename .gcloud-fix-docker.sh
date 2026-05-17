#!/bin/bash
set -eu
export PATH="$HOME/google-cloud-sdk/bin:$PATH"
PROJECT_ID="project-c31af50d-0e9f-45fd-a5c"
ZONE="us-central1-a"
VM_NAME="nailong-agent"
BUILD_ID="${1:-efd96fcf-6a52-4384-9baa-9bad48673593}"

echo "==> Cancelling stuck build $BUILD_ID..."
gcloud builds cancel "$BUILD_ID" --project="$PROJECT_ID" --quiet >/dev/null 2>&1 || true

echo
echo "==> Installing Docker on the VM..."
gcloud compute ssh "$VM_NAME" --zone="$ZONE" --project="$PROJECT_ID" \
  --tunnel-through-iap \
  --command='
set -eu
if ! command -v docker >/dev/null 2>&1; then
  echo "Docker not present, installing..."
  sudo apt-get update -q
  sudo apt-get install -y -q ca-certificates curl gnupg
  sudo install -m 0755 -d /etc/apt/keyrings
  # Download the key first, then dearmor with --batch/--no-tty to avoid the
  # "cannot open /dev/tty" error when running over a non-interactive SSH.
  curl -fsSL https://download.docker.com/linux/debian/gpg | sudo tee /tmp/docker.gpg.asc >/dev/null
  sudo gpg --batch --yes --no-tty --dearmor --output /etc/apt/keyrings/docker.gpg /tmp/docker.gpg.asc
  sudo rm -f /tmp/docker.gpg.asc
  sudo chmod a+r /etc/apt/keyrings/docker.gpg
  . /etc/os-release
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian ${VERSION_CODENAME} stable" | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt-get update -q
  sudo apt-get install -y -q docker-ce docker-ce-cli containerd.io
  echo "Docker installed."
else
  echo "Docker already installed."
fi
sudo mkdir -p /opt/nailong/data
sudo docker version
' 2>&1 | tail -30
