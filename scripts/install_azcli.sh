#!/bin/bash
set -e

echo "Installing Azure CLI..."

apt-get update
apt-get install -y curl ca-certificates apt-transport-https lsb-release gnupg

curl -sL https://aka.ms/InstallAzureCLIDeb | bash

echo "$(az version)"
echo "Azure CLI installed successfully!"
