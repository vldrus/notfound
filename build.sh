#!/usr/bin/env bash

NOTFOUND_COMMIT_ID=$(git rev-parse --short HEAD)

GO_VERSION=1.27.5
GO_SHA256_SUM=174b28eaedab04ef98bf14ee72d24122d14f66fcde618c76028b61d9f88fff91

GOROOT="$PWD/go"
GOPATH="$PWD/gopath"

umask 022

rm -rf "$GOROOT"
rm -rf "$GOPATH"

rm -f notfound
rm -f notfound.exe

rm -f notfound-linux-amd64.tar.xz
rm -f notfound-windows-amd64.tar.xz

wget -q -O go$GO_VERSION.linux-amd64.tar.gz https://go.dev/dl/go$GO_VERSION.linux-amd64.tar.gz
echo "$GO_SHA256_SUM *go$GO_VERSION.linux-amd64.tar.gz" | sha256sum -c || exit $?
tar -x --no-same-owner -f go$GO_VERSION.linux-amd64.tar.gz
rm go$GO_VERSION.linux-amd64.tar.gz

CGO_ENABLED=0 GOOS=linux   GOARCH=amd64 "$GOROOT/bin/go" build -ldflags="-s -w -X 'main.build=$NOTFOUND_COMMIT_ID'"
CGO_ENABLED=0 GOOS=windows GOARCH=amd64 "$GOROOT/bin/go" build -ldflags="-s -w -X 'main.build=$NOTFOUND_COMMIT_ID'"

tar -c -J -f notfound-linux-amd64.tar.xz notfound
tar -c -J -f notfound-windows-amd64.tar.xz notfound.exe

sha256sum -b notfound-linux-amd64.tar.xz
sha256sum -b notfound-windows-amd64.tar.xz
