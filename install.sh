#!/bin/bash

# Detect OS and architecture
OS=$(uname -s | tr '[:upper:]' '[:lower:]')
ARCH=$(uname -m)

case $OS in
    linux)
        OS="linux"
        ;;
    darwin)
        OS="darwin"
        ;;
    *)
        echo "Unsupported OS: $OS"
        exit 1
        ;;
esac

case $ARCH in
    x86_64)
        ARCH="amd64"
        ;;
    arm64 | aarch64)
        ARCH="arm64"
        ;;
    armv7l)
        ARCH="arm"
        ;;
    *)
        echo "Unsupported architecture: $ARCH"
        exit 1
        ;;
esac

FILENAME="spoofdpi-${OS}-${ARCH}.tar.gz"

# Get release information from GitHub API
API_RESPONSE=$(curl -s "https://api.github.com/repos/renardozt/SpoofDPI-Turkiye/releases")

# Check if the API returned an error (e.g., rate limit)
if echo "$API_RESPONSE" | grep -q '"message":'; then
    echo "Error fetching releases from GitHub API:"
    echo "$API_RESPONSE" | grep '"message":' | sed -E 's/.*"message": "([^"]+)".*/\1/'
    exit 1
fi

# Get the latest release tag
LATEST_TAG=$(echo "$API_RESPONSE" | grep -m 1 '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/')

# Exit if the tag could not be found
if [ -z "$LATEST_TAG" ]; then
    echo "Error: Could not determine the latest release tag. Make sure there is at least one release."
    exit 1
fi

DOWNLOAD_URL="https://github.com/renardozt/SpoofDPI-Turkiye/releases/download/${LATEST_TAG}/${FILENAME}"

# Download the file
curl -fOL "${DOWNLOAD_URL}"

mkdir -p ~/.spoofdpi/bin

tar -xzvf ./"${FILENAME}" && \
    rm -rf ./"${FILENAME}" && \
    mv ./spoofdpi ~/.spoofdpi/bin

if [ $? -ne 0 ]; then
    echo "Error. exiting now"
    exit
fi

export PATH=$PATH:~/.spoofdpi/bin

echo ""
echo "SpoofDPI-Turkiye başarıyla indirildi."
echo "Lütfen rcfile(.bashrc or .zshrc etc..) dosyanızın altına şunu ekleyin:"
echo ""
echo ">>    export PATH=\$PATH:~/.spoofdpi/bin"
