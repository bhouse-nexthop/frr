#!/bin/bash
# Build deb.frrouting.org's noble frr source package with the patches in patches/.
# Runs inside an ubuntu:24.04 container; the repository is mounted at /work
# and the .debs land in /work/out.
set -euo pipefail

cd /work
FRR_VERSION=$(cat FRR_VERSION)
VERSION="${FRR_VERSION}$(cat LOCAL_SUFFIX)"
COMPONENT="frr-$(echo "$FRR_VERSION" | cut -d. -f1,2)"
SRC_URL="https://deb.frrouting.org/frr/pool/${COMPONENT}/f/frr/frr_${FRR_VERSION}.dsc"

export DEBIAN_FRONTEND=noninteractive
export DEB_BUILD_OPTIONS="nocheck parallel=$(nproc)"
export DEB_BUILD_PROFILES="nocheck noudeb"
export DEBFULLNAME="Brad House" DEBEMAIL="bhouse@nexthop.ai"

apt-get update -qq
apt-get install -y -qq --no-install-recommends \
    build-essential devscripts equivs ca-certificates curl >/dev/null

# libyang comes from the same repository
curl -fsS https://deb.frrouting.org/frr/keys.gpg -o /usr/share/keyrings/frrouting.gpg
echo "deb [signed-by=/usr/share/keyrings/frrouting.gpg] https://deb.frrouting.org/frr noble ${COMPONENT}" \
    > /etc/apt/sources.list.d/frr.list
apt-get update -qq

rm -rf build out && mkdir -p build out
cd build
dget -q -u -d "$SRC_URL"
dpkg-source -x "frr_${FRR_VERSION}.dsc" src
cd src

mkdir -p debian/patches
for p in $(cat /work/patches/series); do
    cp "/work/patches/$p" debian/patches/
    echo "$p" >> debian/patches/series
done

dch -v "$VERSION" -D noble "Add $(paste -sd' ' /work/patches/series) (see https://github.com/bhouse-nexthop/frr/tree/noble-nexthop)."

mk-build-deps -i -r -t "apt-get -y -qq --no-install-recommends" debian/control >/dev/null
rm -f frr-build-deps_*

dpkg-buildpackage -b -uc -us
cd ..
cp ./*.deb ./*.buildinfo ./*.changes /work/out/
ls -l /work/out
