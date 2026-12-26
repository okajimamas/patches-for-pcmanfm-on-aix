#!/bin/sh
# Copyright 2026 okajimamas. SPDX-License-Identifier: GPL-2.0-or-later
# Starts PCManFM. The settings apply only to PCManFM and the programs that it starts.
P=/opt/pcmanfm; G=/opt/gtk3-common
unset LD_LIBRARY_PATH LIBPATH
# Programs of other packages of this kind appear in "Open with". The file .unofficial-rpm marks their folders:
# entries of other products in /opt are not picked up. They come before our own folder, so that a text file
# opens in an installed editor and not in vi.
[ -f $G/share/gtk3-common/gtk3-common-env.sh ] && . $G/share/gtk3-common/gtk3-common-env.sh
D=
for m in /opt/*/share/applications/.unofficial-rpm; do
  case $m in $P/*) ;; *) [ -f "$m" ] && D=$D${m%/applications/*}: ;; esac
done
export XDG_DATA_DIRS=$D$P/share:${XDG_DATA_DIRS:-$G/share:/opt/freeware/share}
export XDG_CONFIG_DIRS=$P/etc/xdg:$G/etc/xdg
export PATH=$P/bin:/usr/bin:/usr/bin/X11:/opt/freeware/bin
export G_FILENAME_ENCODING=${G_FILENAME_ENCODING:-UTF-8}
exec $P/libexec/pcmanfm.bin "$@"
