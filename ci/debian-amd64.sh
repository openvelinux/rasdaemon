#!/usr/bin/env bash
# Run in a disposable Debian bookworm amd64 container, from a clean source tree.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

[[ $(dpkg --print-architecture) == amd64 ]]
apt-get update
apt-get install -y --no-install-recommends build-essential
apt-get build-dep -y --no-install-recommends ./
dpkg-checkbuilddeps

# Use the Debian build path; it applies the quilt series and uses debian/rules.
dpkg-buildpackage -us -uc -b

version=$(dpkg-parsechangelog --show-field Version)
package_version=${version#*:}
package="../rasdaemon_${package_version}_amd64.deb"
test -f "$package"
[[ $(dpkg-deb -f "$package" Package) == rasdaemon ]]
[[ $(dpkg-deb -f "$package" Version) == "$version" ]]
[[ $(dpkg-deb -f "$package" Architecture) == amd64 ]]

install_root=$(mktemp -d)
trap 'rm -rf -- "$install_root"' EXIT
dpkg-deb -x "$package" "$install_root"
[[ $("$install_root/usr/sbin/rasdaemon" --version) == "rasdaemon $version" ]]
sha256sum -- "$package"
