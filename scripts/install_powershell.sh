#!/bin/bash
set -euo pipefail

echo "Installing PowerShell..."

apt-get update
apt-get install -y curl tar

source /etc/os-release
if [ "$VERSION_ID" = "24.04" ]; then
    apt-get install -y libicu74
else
    apt-get install -y libicu-dev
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

PS_VERSION="7.5.1"
PS_INSTALL_DIR="/opt/microsoft/powershell/7"
PS_TARBALL="powershell-${PS_VERSION}-${PS_ARCH}.tar.gz"
PS_URL="https://github.com/PowerShell/PowerShell/releases/download/v${PS_VERSION}/${PS_TARBALL}"

echo "Downloading PowerShell ${PS_VERSION}..."

mkdir -p "$PS_INSTALL_DIR"
curl --retry 3 --retry-delay 2 --retry-connrefused -sL "$PS_URL" -o /tmp/powershell.tar.gz
tar zxf /tmp/powershell.tar.gz -C "$PS_INSTALL_DIR"
rm /tmp/powershell.tar.gz

chmod +x "$PS_INSTALL_DIR"/pwsh
ln -sf "$PS_INSTALL_DIR"/pwsh /usr/bin/pwsh
echo "PowerShell ${PS_VERSION} installed successfully!"
