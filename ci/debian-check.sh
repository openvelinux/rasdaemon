#!/usr/bin/env bash
# Run from the repository root. The Docker image must match DEBIAN_ARCH.
set -euo pipefail
arch=${DEBIAN_ARCH:?DEBIAN_ARCH must be set to amd64 or arm64}
case "$arch" in amd64|arm64) ;; *) exit 1 ;; esac
image=${1:?Debian image is required}
staging=$(mktemp -d)
builder=''
cleanup() {
    if [[ -n "$builder" ]]; then docker rm -f "$builder" >/dev/null; fi
    rm -rf -- "$staging"
}
trap cleanup EXIT
# Deliberately do not mount the host workspace or Docker socket into either container.
builder=$(docker create -i --platform "linux/$arch" --env DEBIAN_ARCH \
    "$image" bash -euo pipefail -c '
        mkdir -p /build/src
        tar -xf - -C /build/src
        cd /build/src
        bash ci/debian-build.sh
    ')
git archive HEAD | docker start -ai "$builder"
# Check the container exit independently before copying its package.
test "$(docker inspect --format '{{.State.ExitCode}}' "$builder")" = 0
docker cp "$builder:/out/rasdaemon.deb" "$staging/rasdaemon.deb"
cp -- ci/debian-install.sh "$staging/"
tar -C "$staging" -cf - rasdaemon.deb debian-install.sh | \
    docker run --rm -i --platform "linux/$arch" --env DEBIAN_ARCH \
        "$image" bash -euo pipefail -c '
            mkdir -p /smoke
            tar -xf - -C /smoke
            cd /smoke
            bash debian-install.sh
        '
