# PCManFM for AIX

An unofficial port of the file manager [PCManFM](https://github.com/lxde/pcmanfm) (GTK 3) to IBM AIX 7.3 on Power, 64-bit.
It is not made, endorsed or supported by the PCManFM/LXDE authors or by IBM.

This is part of a personal project to port modern software to AIX, using AI. The full list is at [porting-to-aix-with-ai](https://github.com/okajimamas/porting-to-aix-with-ai).

## Why this exists

I like AIX, and it made me sad that there is not a single supported web browser for it. So I decided to see modern software
running on AIX, using AI.

This is an experimental project, not a polished or production-ready port, and it has only been tested lightly. If you use
AIX, I hope it saves you some time.

## Credits

Thank you to the people who wrote this software. As their own files name them:

- **PCManFM and libfm:** Hong Jen Yee (PCMan), Andriy Grytsenko (LStranger), Jürgen Hötzel, Ingo Brückl and many others.
  Their icon view comes from Xfce: Benedikt Meurer, Anders Carlsson, Jannis Pohlmann, Nick Schermer.
- **menu-cache:** Hong Jen Yee (PCMan), Jürgen Hötzel, Andriy Grytsenko (LStranger).

The credit for the software belongs to them. This repository only holds the differences that AIX needs. Mistakes in
these changes are ours: please report problems on AIX here, not to the original projects.

## How this was made

The upstream sources are written by the people above. The patches, the scripts, the recipe, `rpm/malloc0.c` and this text
were written by [Claude Code](https://claude.com/claude-code), the AI coding tool of Anthropic. okajimamas directed the work.

Only source is published here: patches and build recipes. There are no built packages. There is no warranty of any kind.

The upstream sources are downloaded from GitHub.

## Contents

| Path | What it is |
|---|---|
| `patches/pcmanfm-aix.patch`, `libfm-aix.patch`, `menu-cache-aix.patch` | what the build and the start on AIX need |
| `patches/0001-rename-and-icon.patch` | shows the new name after renaming without a file monitor |
| `patches/0002-delete-folders.patch` | deletes and trashes folders that are not empty |
| `sources.txt`, `prepare-source.sh` | upstream commits; makes the source archive of the package |
| `rpm/` | spec file, build script, start script, menu entries for vi and xterm; "open in terminal" uses Xfce Terminal or xterm |

The versions are PCManFM 1.4.0, libfm 1.4.1 and menu-cache 1.1.1, at the commits in `sources.txt`.

Some changes are not only for AIX: the length of the socket address (`sun_len`) also matters on BSD, and `g_file_trash()` of
GLib 2.87.3 fails for folders that are not empty (a bug of that GLib version, fixed upstream since).

## Limits

- No automatic refresh when other programs change files: GLib has no file monitor on AIX. Press F5.
- No mounting of drives, no thumbnails with EXIF data, no SVG icons.
- The terminal from which it starts may show GLib warnings about GFileInfo.

CJK text needs a CJK font, for example Noto Sans CJK.

## Build

1. On Linux: `./prepare-source.sh pcmanfm-src.tar.gz work`.
2. On AIX, with the archive in `SOURCES`: `rpmbuild --define "_topdir $PWD" -bb rpm/pcmanfm-unofficial.spec`.

You need AIX 7.3 TL4 on POWER9 or later, and from the AIX Toolbox gcc, gmake, pkg-config, bash, gettext, glib2, gdk-pixbuf and
shared-mime-info. The package installs to `/opt/pcmanfm`.

The recipe uses a shared GTK 3 package, `gtk3-common-unofficial` in `/opt/gtk3-common`, from
[patches-for-gtk3-on-aix](https://github.com/okajimamas/patches-for-gtk3-on-aix). If it is unpacked elsewhere, add `--define
"gtkroot DIR" --define "gtkpc DIR"` to `rpmbuild`: `DIR/opt/gtk3-common` for the first, and the folder with its `.pc` files
for the second. The scripts expect the same layout.

Start: `/opt/pcmanfm/bin/pcmanfm [folder]` with an X display. See `rpm/README.AIX`.

## Tested

Built from the same patched sources on POWER11 and used on POWER10, both with AIX 7.3 TL4: starting, also from the menu, and
opening a terminal. Opening, copying, moving, searching, renaming, trash and deleting, and as root also cut and paste, were
tested with an earlier build.
The recipe in this repository was then built on POWER11 as well, and PCManFM started.

## License

Each patch keeps the license of the files it changes. The origin and license of every part are listed below. Corrections
are welcome: please open an issue.

| Part | Origin | Author | License |
|---|---|---|---|
| PCManFM (not included) | [lxde/pcmanfm](https://github.com/lxde/pcmanfm) | Hong Jen Yee and others | GPL-2.0-or-later; `src/gseal-gtk-compat.h` LGPL-2.1-or-later |
| libfm (not included) | [lxde/libfm](https://github.com/lxde/libfm) | Hong Jen Yee, Andriy Grytsenko and others | file by file: GPL-2.0-or-later, LGPL-2.1-or-later or LGPL-2.0-or-later |
| menu-cache (not included) | [lxde/menu-cache](https://github.com/lxde/menu-cache) | Hong Jen Yee, Jürgen Hötzel, Andriy Grytsenko | LGPL-2.1-or-later; the test program `test.c` GPL-2.0-or-later |
| `patches/pcmanfm-aix.patch`, `patches/libfm-aix.patch` | this project | okajimamas, written with Claude Code | GPL-2.0-or-later |
| `patches/menu-cache-aix.patch`, `patches/0002-*` | this project | okajimamas, written with Claude Code | LGPL-2.1-or-later |
| `patches/0001-*` | this project | okajimamas, written with Claude Code | as each changed file: GPL-2.0-or-later or LGPL-2.1-or-later |
| `rpm/malloc0.c` | this project | Copyright 2026 okajimamas, written with Claude Code | MIT |
| the rest of `rpm/`, `prepare-source.sh` | this project | Copyright 2026 okajimamas, written with Claude Code | GPL-2.0-or-later |

The license texts are in `LICENSES/`.
