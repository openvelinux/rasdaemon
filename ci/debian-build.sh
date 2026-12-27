#!/usr/bin/env bash
# Run in a disposable native Debian bookworm container, from a clean source tree.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

arch=${DEBIAN_ARCH:?DEBIAN_ARCH must be set to amd64 or arm64}
case "$arch" in
  amd64|arm64) ;;
  *) printf 'Unsupported Debian architecture: %s\n' "$arch" >&2; exit 1 ;;
esac
container_arch=$(dpkg --print-architecture)
printf 'Debian container architecture: %s\n' "$container_arch"
[[ "$container_arch" == "$arch" ]]
apt-get update
apt-get install -y --no-install-recommends build-essential
apt-get build-dep -y --no-install-recommends ./
dpkg-checkbuilddeps

# Use the Debian build path; it applies the quilt series and uses debian/rules.
dpkg-buildpackage -us -uc -b --changed-by="Debian CI <ci@example.invalid>"

version=$(dpkg-parsechangelog --show-field Version)
package_version=${version#*:}
package="../rasdaemon_${package_version}_${arch}.deb"
test -f "$package"
[[ $(dpkg-deb -f "$package" Package) == rasdaemon ]]
[[ $(dpkg-deb -f "$package" Version) == "$version" ]]
[[ $(dpkg-deb -f "$package" Architecture) == "$arch" ]]

# Export only the verified runtime package, never the source or build metadata.
mkdir -p /out
cp -- "$package" /out/rasdaemon.deb
sha256sum -- /out/rasdaemon.deb
