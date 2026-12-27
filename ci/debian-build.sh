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
dpkg-buildpackage -us -uc -b

version=$(dpkg-parsechangelog --show-field Version)
package_version=${version#*:}
package="../rasdaemon_${package_version}_${arch}.deb"
test -f "$package"
[[ $(dpkg-deb -f "$package" Package) == rasdaemon ]]
[[ $(dpkg-deb -f "$package" Version) == "$version" ]]
[[ $(dpkg-deb -f "$package" Architecture) == "$arch" ]]

install_root=$(mktemp -d)
trap 'rm -rf -- "$install_root"' EXIT
dpkg-deb -x "$package" "$install_root"
daemon_version=$("$install_root/usr/sbin/rasdaemon" --version)
printf 'Package %s (%s): %s\n' "$version" "$arch" "$daemon_version"
[[ "$daemon_version" == "rasdaemon $version" ]]
sha256sum -- "$package"
