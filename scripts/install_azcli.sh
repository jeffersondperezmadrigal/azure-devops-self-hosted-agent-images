#!/bin/bash
set -euo pipefail

echo "Installing Azure CLI..."

apt-get update
apt-get install -y curl ca-certificates apt-transport-https lsb-release gnupg

curl --retry 3 --retry-delay 2 --retry-connrefused -sL https://aka.ms/InstallAzureCLIDeb | bash

echo "$(az version)"
echo "Azure CLI installed successfully!"
