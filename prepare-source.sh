#!/bin/sh
# Copyright 2026 okajimamas. SPDX-License-Identifier: GPL-2.0-or-later
# Gets the upstream sources, patches them, makes the generated files, and makes the source archive of the package.
# Usage: prepare-source.sh OUTPUT.tar.gz NEW_WORK_DIR
# Run it on Linux. Needs git, GNU tar, gzip, patch, autoconf, automake, libtool, intltool, gtk-doc-tools, valac and the
# development files of glib2.
set -e
O=${1:?output file}; T=${2:?new work dir}; H=$(cd "$(dirname "$0")" && pwd)
[ ! -e "$T" ] || { echo "$T must not exist yet"; exit 1; }
[ -f "$H/rpm/malloc0.c" ] || { echo "rpm/malloc0.c is missing"; exit 1; }
case $O in /*) ;; *) O=$PWD/$O ;; esac
mkdir -p "$T"; T=$(cd "$T" && pwd); X=$T/pcmanfm-src; mkdir -p "$X/src" "$X/patches" "$X/intltool"
grep -v '^#' "$H/sources.txt" > "$T/list"
# Downloads that hang are stopped and tried again.
export GIT_HTTP_LOW_SPEED_LIMIT=1000 GIT_HTTP_LOW_SPEED_TIME=60
try() { for i in 1 2 3 4 5; do "$@" && return; sleep 3; done; return 1; }
while read -r n commit url; do
  echo "== $n $commit"
  git init -q "$T/git-$n"; try git -C "$T/git-$n" fetch -q --depth 1 "$url" "$commit" </dev/null
  mkdir "$X/src/$n"; git -C "$T/git-$n" archive "$commit" | tar xf - -C "$X/src/$n"
  (cd "$X/src/$n" && NOCONFIGURE=1 ./autogen.sh </dev/null >"$T/$n.log" 2>&1) || { tail -20 "$T/$n.log"; exit 1; }
  rm -rf "$X/src/$n/autom4te.cache"
done < "$T/list"
# These files are made here, because AIX has no Vala.
cd "$X/src/libfm/src/actions"
valac -C --vapidir=../vapi --pkg gio-2.0 --pkg posix --pkg libfm --vapi ../vapi/fm-actions.vapi --header fm-actions.h \
  action.vala condition.vala profile.vala parameters.vala utils.vala >"$T/vala.log" 2>&1 || { tail -20 "$T/vala.log"; exit 1; }
: > libfmactions_la_vala.stamp
cd "$X/src"
for n in libfm menu-cache pcmanfm; do (cd $n; patch -s -f -p1 --no-backup-if-mismatch < "$H/patches/$n-aix.patch"); done
for p in "$H"/patches/0*.patch; do patch -s -f -p1 --no-backup-if-mismatch < "$p"; done
cp "$H"/patches/*.patch "$X/patches/"; cp -R "$H/rpm" "$X/"
for f in extract merge update; do cp "$(command -v intltool-$f)" "$X/intltool/"; done
tar --owner=0 --group=0 --numeric-owner --sort=name --format=ustar -C "$T" -cf - pcmanfm-src | gzip -9n > "$O"
echo "$O is ready."
