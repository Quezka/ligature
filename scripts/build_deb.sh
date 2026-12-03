#!/usr/bin/env bash
# Wraps the Rust Ligature binary (suite-rs crates/ligature) into the `ligature` .deb.
#   scripts/build_deb.sh <ligature binary> <version> <out dir>
# Same layout as the Python builds (/opt/ligature/Ligature + /usr/bin/ligature), so upgrades replace them in place and
# anything pointing at /opt/ligature/Ligature keeps working.
set -euo pipefail
bin=$1 version=$2 out=$3
here=$(cd "$(dirname "$0")/.." && pwd)
id=io.github.quezka.Ligature
arch=$(dpkg --print-architecture)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
install -Dm755 "$bin" "$stage/opt/ligature/Ligature"
mkdir -p "$stage/usr/bin"
ln -s /opt/ligature/Ligature "$stage/usr/bin/ligature"
install -Dm644 "$here/packaging/$id.desktop" "$stage/usr/share/applications/$id.desktop"
install -Dm644 "$here/packaging/$id.metainfo.xml" "$stage/usr/share/metainfo/$id.metainfo.xml"
install -Dm644 "$here/packaging/$id.xml" "$stage/usr/share/mime/packages/$id.xml"
install -Dm644 "$here/ligature/assets/icon.svg" "$stage/usr/share/icons/hicolor/scalable/apps/$id.svg"
"$bin" --write-icon "$stage/icon.png"
install -Dm644 "$stage/icon.png" "$stage/usr/share/icons/hicolor/256x256/apps/$id.png"
rm "$stage/icon.png"
mkdir -p "$stage/usr/share/doc/ligature"
cat > "$stage/usr/share/doc/ligature/copyright" <<COPY
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: Ligature
Source: https://github.com/Quezka/ligature

Files: *
Copyright: $(date +%Y) Quezka <arsdom15@gmail.com>
License: GPL-3.0-or-later
 On Debian systems, the full text of the GNU General Public License version 3
 can be found in /usr/share/common-licenses/GPL-3.
COPY
size=$(du -sk "$stage/opt" "$stage/usr" | awk '{s+=$1} END {print s}')
mkdir -p "$stage/DEBIAN"
cat > "$stage/DEBIAN/control" <<CONTROL
Package: ligature
Version: $version
Architecture: $arch
Maintainer: Quezka <arsdom15@gmail.com>
Installed-Size: $size
Depends: libc6, libxkbcommon0, libwayland-client0, libvulkan1 | libegl1, libdbus-1-3
Recommends: wl-clipboard | xclip
Section: graphics
Priority: optional
Homepage: https://github.com/Quezka/ligature
Description: ER and UML class diagrams for school, with SQL
 Ligature draws ER diagrams (Chen or crow's foot) and UML class diagrams,
 turns ER diagrams into tables and CREATE TABLE statements, and saves
 pictures that open again for editing.
CONTROL
mkdir -p "$out"
dpkg-deb --root-owner-group -Zxz --build "$stage" "$out/ligature_${version}_${arch}.deb"
