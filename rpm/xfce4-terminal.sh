#!/bin/sh
# Copyright 2026 okajimamas. SPDX-License-Identifier: GPL-2.0-or-later
# Terminal of PCManFM: Xfce Terminal if it is installed, else xterm.
[ -x /opt/xfce4-terminal/bin/xfce4-terminal ] && exec /opt/xfce4-terminal/bin/xfce4-terminal "$@"
h=; [ "$1" = --hold ] && { h=-hold; shift; }
case $1 in -x) shift; exec /usr/bin/X11/xterm $h -e "$@" ;; esac
exec /usr/bin/X11/xterm
