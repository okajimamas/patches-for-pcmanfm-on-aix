#!/bin/sh
# Copyright 2026 okajimamas. SPDX-License-Identifier: GPL-2.0-or-later
# Builds libfm-extra, menu-cache, libfm and pcmanfm for /opt/pcmanfm without writing to /opt.
# Usage: build-staged.sh SOURCE_DIR NEW_WORK_DIR NEW_STAGING_ROOT [JOBS]
# Everything is installed below NEW_STAGING_ROOT/opt/pcmanfm.
# GTKROOT: root of an unpacked gtk3-common-unofficial-devel (empty: installed in /).
# GTKPC: folder with .pc files that point there.
set -e
S=${1:?source dir}; W=${2:?work dir}; R=${3:?staging root}; J=${4:-2}
[ ! -e "$W" ] && [ ! -e "$R" ] || { echo "$W and $R must not exist yet"; exit 1; }
GTK=/opt/gtk3-common; D=${GTKROOT:-}$GTK
P=/opt/pcmanfm
export APPLIB=$P/lib STAGELIB=$R$P/lib GTKLIB=$GTK/lib GTKDEV=$D/lib
export MALLOC0=
export MAPS="-ffile-prefix-map=$W=pcmanfm -ffile-prefix-map=$S=pcmanfm -ffile-prefix-map=$D=$GTK"
PCS=$W/pc
mkdir -p "$W/logs" "$PCS" "$STAGELIB"
export CC=$S/rpm/gcc-staged CFLAGS="-O2 -pthread" INTLTOOL_PERL=/usr/bin/perl ac_cv_ld_z_defs=no
case $(uname) in AIX)
  export PATH=$S/intltool:$D/bin:/opt/freeware/bin:/usr/bin:/usr/sbin OBJECT_MODE=64
  export CPPFLAGS="-I$D/include -I/opt/freeware/include" LDFLAGS="-L/opt/freeware/lib64 -L/opt/freeware/lib"
  export PKG_CONFIG=/opt/freeware/bin/pkg-config
  unset LIBPATH PKG_CONFIG_PATH
  export PKG_CONFIG_LIBDIR=$PCS:${GTKPC:-$D/lib/pkgconfig}:/opt/freeware/lib64/pkgconfig:/opt/freeware/lib/pkgconfig:/opt/freeware/share/pkgconfig
  export CONFIG_SHELL=/opt/freeware/bin/bash; [ -x $CONFIG_SHELL ] || CONFIG_SHELL=/bin/sh
  /opt/freeware/bin/gcc -maix64 -mcpu=power9 -O2 $MAPS -c "$S/rpm/malloc0.c" -o "$W/malloc0.o"; MALLOC0=$W/malloc0.o
  MAKE=gmake; NICE="nice -n 20" ;;
*) export PATH=$S/intltool:$PATH PKG_CONFIG_PATH=$PCS LD_LIBRARY_PATH=$STAGELIB; CONFIG_SHELL=/bin/sh; MAKE=make; NICE= ;;
esac
NOREGEN="ACLOCAL=: AUTOCONF=: AUTOMAKE=: AUTOHEADER=: VALAC=:"
fail() { echo "FAILED: $1"; tail -30 "$W/logs/$1.log"; exit 1; }
bld() { n=$1; s=$2; shift 2
  mkdir "$W/$n"; cp -Rp "$S/src/$s/." "$W/$n/"; cd "$W/$n"
  echo "== $n configure"; $NICE $CONFIG_SHELL ./configure --prefix=$P --disable-static --enable-shared "$@" >"$W/logs/$n-configure.log" 2>&1 || fail $n-configure
  echo "== $n make"; $NICE $MAKE -j$J $NOREGEN >"$W/logs/$n-make.log" 2>&1 || fail $n-make
  echo "== $n install"; $NICE $MAKE $NOREGEN DESTDIR="$R" install >"$W/logs/$n-install.log" 2>&1 || fail $n-install
  # The next part must find this one in the staging root: no .la files (they name /opt), and .pc files that point there.
  mkdir -p "$W/la"
  for f in "$STAGELIB"/*.la "$STAGELIB"/libfm/modules/*.la; do [ -f "$f" ] && mv "$f" "$W/la/"; done
  for f in "$STAGELIB"/pkgconfig/*.pc; do [ -f "$f" ] && sed "s,$P,$R$P,g" "$f" > "$PCS/$(basename "$f")"; done; }
bld extra libfm --with-extra-only --without-gtk
bld menu-cache menu-cache
bld libfm libfm --with-gtk=3 --disable-udisks --disable-exif
# AIX libtool installs modules as name.a(name.so); libfm loads only *.so files.
case $(uname) in AIX)
  ( cd "$STAGELIB/libfm/modules"
    for a in *.a; do
      [ -f "$a" ] || continue
      /usr/bin/ar -X64 -x "$a" "${a%.a}.so"; chmod 755 "${a%.a}.so"; mv "$a" "$W/la/"
    done; ls *.so ) ;;
esac
bld pcmanfm pcmanfm --with-gtk=3
echo ALLOK
