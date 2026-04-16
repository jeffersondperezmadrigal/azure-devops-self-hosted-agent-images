#!/bin/bash
set -e

# https://learn.microsoft.com/en-us/powershell/scripting/install/powershell-on-arm
echo "Installing PowerShell..."

apt-get update
apt-get install -y wget curl tar

source /etc/os-release
if [ "$VERSION_ID" = "24.04" ]; then
    apt-get install -y libicu74
elif [ "$VERSION_ID" = "22.04" ]; then
    apt-get install -y libicu70
else
    apt-get install -y libicu-dev || true
fi

ARCH=$(uname -m)
if [ "$ARCH" = "x86_64" ]; then
    PS_ARCH="linux-x64"
elif [ "$ARCH" = "aarch64" ] || [ "$ARCH" = "arm64" ]; then
    PS_ARCH="linux-arm64"
else
    echo "Unsupported architecture: $ARCH"
    exit 1
fi

PS_VERSION=$(curl -sL https://api.github.com/repos/PowerShell/PowerShell/releases/latest | grep '"tag_name"' | sed -E 's/.*"v([^"]+)".*/\1/')

if [ -z "$PS_VERSION" ]; then
    PS_VERSION="7.4.1"
    echo "WARNING: Could not fetch latest version, falling back to v${PS_VERSION}"
fi

PS_URL="https://github.com/PowerShell/PowerShell/releases/download/v${PS_VERSION}/powershell-${PS_VERSION}-${PS_ARCH}.tar.gz"
echo "Downloading PowerShell v${PS_VERSION}..."

mkdir -p /opt/microsoft/powershell/7
curl -L -o /tmp/powershell.tar.gz "$PS_URL"
tar zxf /tmp/powershell.tar.gz -C /opt/microsoft/powershell/7
rm /tmp/powershell.tar.gz

chmod +x /opt/microsoft/powershell/7/pwsh
ln -sf /opt/microsoft/powershell/7/pwsh /usr/bin/pwsh

echo "PowerShell v${PS_VERSION} installed successfully!"
