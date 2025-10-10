#!/bin/bash

GORELEASER_VER="v2.12.5"

if command -v goreleaser &>/dev/null; then
    echo "GoReleaser is already installed"
    exit 0
fi

if command -v go &>/dev/null; then
    echo "Installing GoReleaser with Go"

    go install github.com/goreleaser/goreleaser/v2@latest
else
    if ! command -v curl &>/dev/null; then
        echo "curl is not installed. Please install curl to proceed."
        exit 1
    fi

    echo "Go is not installed. Installing GoReleaser with curl"

    curl -sfL https://goreleaser.com/static/run | bash VERSION=$GORELEASER_VER -s -- check
    if [[ $? -ne 0 ]]; then
        echo "GoReleaser installation failed"
        exit 1
    fi
fi

echo "GoReleaser installed successfully"
