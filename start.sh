#!/bin/bash
set -e

if [ -z "$AZP_URL" ]; then
  echo 1>&2 "error: missing AZP_URL environment variable"
  exit 1
fi

if [ -z "$AZP_TOKEN" ]; then
  echo 1>&2 "error: missing AZP_TOKEN environment variable"
  exit 1
fi

ARCH=$(uname -m)
if [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then
  TARGETARCH="arm64"
else
  TARGETARCH="x64"
fi

echo "1. Determining the latest version of the agent for linux-${TARGETARCH}..."
AZP_AGENT_PACKAGES=$(curl -LsS \
    -u user:${AZP_TOKEN} \
    -H 'Accept:application/json;' \
    "${AZP_URL}/_apis/distributedtask/packages/agent?platform=linux-${TARGETARCH}&top=1")

if [[ "$AZP_AGENT_PACKAGES" == *"401 "* ]] || [[ "$AZP_AGENT_PACKAGES" == *"404 "* ]] || [[ "$AZP_AGENT_PACKAGES" == *"<html"* ]]; then
    echo 1>&2 "============================================================"
    echo 1>&2 "ERROR: Could not connect to Azure DevOps."
    echo 1>&2 ""
    echo 1>&2 "Possible causes:"
    echo 1>&2 "  - AZP_URL has a typo (current: $AZP_URL)"
    echo 1>&2 "  - AZP_TOKEN (PAT) is invalid or expired"
    echo 1>&2 "  - PAT does not have 'Agent Pools (Read & manage)' scope"
    echo 1>&2 "============================================================"
    exit 1
fi

AZP_AGENT_PACKAGE_LATEST_URL=$(echo "$AZP_AGENT_PACKAGES" | jq -r '.value[0].downloadUrl')

if [ -z "$AZP_AGENT_PACKAGE_LATEST_URL" ] || [ "$AZP_AGENT_PACKAGE_LATEST_URL" == "null" ]; then
  echo 1>&2 "error: could not obtain the agent download URL."
  exit 1
fi

echo "2. Downloading and extracting the Azure DevOps agent..."
curl -LsS "$AZP_AGENT_PACKAGE_LATEST_URL" | tar -xz

echo "3. Configuring the agent..."
export AGENT_ALLOW_RUNASROOT="1"

cleanup() {
  echo "Removing the agent from Azure DevOps..."
  ./config.sh remove --unattended \
    --auth PAT \
    --token "$AZP_TOKEN"
}
trap 'cleanup; exit 0' EXIT

./config.sh --unattended \
  --agent "${AZP_AGENT_NAME:-$(hostname)}" \
  --url "$AZP_URL" \
  --auth PAT \
  --token "$AZP_TOKEN" \
  --pool "${AZP_POOL:-Default}" \
  --work "_work" \
  --replace \
  --acceptTeeEula

echo "4. Starting the agent..."
exec ./run.sh
