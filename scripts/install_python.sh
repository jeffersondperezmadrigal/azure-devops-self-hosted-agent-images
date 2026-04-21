#!/bin/bash
set -euo pipefail
echo "Installing Python 3 and Pip..."

apt-get update
apt-get install -y python3 python3-pip python3-venv

update-alternatives --install /usr/bin/python python /usr/bin/python3 1

echo "$(python3 --version)"
echo "Python installed successfully!"
