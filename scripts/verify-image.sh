#!/usr/bin/env bash
# Run the published workload as its declared user. Usage: verify-image.sh IMAGE.
set -euo pipefail
image=${1:?usage: verify-image.sh IMAGE}

docker run --rm -i --entrypoint /bin/bash "$image" -se <<'CHECK'
set -euo pipefail
. /etc/os-release
test "$ID" = wolfi
test "$(id -un)" = agent
test "$(id -u)" = 1000
test "$(id -g)" = 1000
test "$HOME" = /home/agent
test "$PWD" = /workspace
test "$BASH_ENV" = /etc/sandbox-persistent.sh
test -x /bin/sh
test -s /etc/ssl/certs/ca-certificates.crt
test -w "$HOME"
test -w "$PWD"
for command in bash git curl jq sudo apk openssl tar gzip xz unzip find; do
    command -v "$command" >/dev/null
done
bash --version
git --version
curl --version
jq --version
openssl version
sudo -n true
test "$(sudo -n id -u)" = 0
sudo -n apk info -e bash ca-certificates coreutils curl findutils git gzip jq openssl sudo gnutar unzip xz
/bin/sh -c 'test "$(printf shell)" = shell'
printf '%s\n' 'export WOLFI_ENV_SMOKE=loaded' >> "$BASH_ENV"
# Clear the inherited value for each mode, so only sourcing can pass.
env -u WOLFI_ENV_SMOKE bash -c 'test "$WOLFI_ENV_SMOKE" = loaded'
env -u WOLFI_ENV_SMOKE bash -lc 'test "$WOLFI_ENV_SMOKE" = loaded'
env -u WOLFI_ENV_SMOKE bash -ic 'test "$WOLFI_ENV_SMOKE" = loaded'
env -u WOLFI_ENV_SMOKE bash -lic 'test "$WOLFI_ENV_SMOKE" = loaded'
env -u WOLFI_ENV_SMOKE HOME=/tmp bash -ic 'test "$WOLFI_ENV_SMOKE" = loaded'
env -u WOLFI_ENV_SMOKE HOME=/tmp bash -lic 'test "$WOLFI_ENV_SMOKE" = loaded'
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
git -C "$work" init -q
git -C "$work" -c user.name=Smoke -c user.email=smoke@example.invalid \
    -c commit.gpgsign=false commit --allow-empty -qm smoke
test "$(git -C "$work" rev-list --count HEAD)" = 1
printf '%s\n' 'Wolfi shell smoke checks passed.'
CHECK
