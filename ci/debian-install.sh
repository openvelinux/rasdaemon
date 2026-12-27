#!/usr/bin/env bash
# Run in a fresh disposable Debian container; never start a system service.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
arch=${DEBIAN_ARCH:?DEBIAN_ARCH must be set}
[[ $(dpkg --print-architecture) == "$arch" ]]
version=$(dpkg-deb -f ./rasdaemon.deb Version)
[[ $(dpkg-deb -f ./rasdaemon.deb Architecture) == "$arch" ]]
sha256sum -- ./rasdaemon.deb

# Debian maintainer scripts must not start services in this container.
printf '#!/bin/sh\nexit 101\n' >/usr/sbin/policy-rc.d
chmod 0755 /usr/sbin/policy-rc.d
apt-get update
apt-get install -y --no-install-recommends ./rasdaemon.deb
[[ $(dpkg-query -W -f='${Status}|${Version}|${Architecture}' rasdaemon) == "install ok installed|$version|$arch" ]]
[[ -x /usr/sbin/ras-mc-ctl && -d /var/lib/rasdaemon ]]
for unit in rasdaemon.service ras-mc-ctl.service; do
    [[ -f /usr/lib/systemd/system/$unit || -f /lib/systemd/system/$unit ]]
done
daemon_version=$(/usr/sbin/rasdaemon --version)
[[ "$daemon_version" == "rasdaemon $version" ]]
printf 'Installed and smoke-tested %s (%s)\n' "$daemon_version" "$arch"
