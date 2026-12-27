# Copyright 2026 okajimamas. SPDX-License-Identifier: GPL-2.0-or-later
# Unofficial AIX package of PCManFM. Same layout as btop-unofficial.
# Binary: rpmbuild --define "_topdir <absolute dir>" [--define "gtkroot <dir>" --define "gtkpc <dir>"] -bb pcmanfm-unofficial.spec
# Source: cd <dir>; rpmbuild --define "_topdir ." -bs SPECS/pcmanfm-unofficial.spec
#         (the header of a source package keeps _topdir, so it must not be absolute)
%global app      pcmanfm
%global appdir   /opt/%{app}
%{!?gtkroot: %global gtkroot %{nil}}
%{!?gtkpc:   %global gtkpc   %{nil}}
%{!?jobs:    %global jobs    2}

# Nothing that identifies the build machine or a person goes into the package.
%global _buildhost            aix-build.invalid
%global packager              Unofficial build
%global vendor                Unofficial build (not affiliated with the upstream project)
%global debug_package         %{nil}
%global __os_install_post     %{nil}

Name:           pcmanfm-unofficial
Version:        1.4.0
Release:        1
Summary:        File manager (unofficial AIX port of PCManFM)
License:        GPL-2.0-or-later AND LGPL-2.1-or-later AND LGPL-2.0-or-later AND MIT
URL:            https://github.com/lxde/pcmanfm
Group:          Applications/File
Vendor:         %{vendor}
Packager:       %{packager}
# Made by prepare-source.sh: upstream sources with the patches applied, intltool, rpm/.
Source0:        pcmanfm-src.tar.gz
BuildRoot:      %{_topdir}/BUILDROOT/%{name}-%{version}-%{release}
# The generators of rpm on AIX would offer our private libraries (libfm.a ...) to every
# package and require members that no package names, so the dependencies are written by hand.
AutoReqProv:    no
%if "%{_os}" == "aix"
Requires:       gtk3-common(abi) = 1
Requires:       glib2 >= 2.87.3
Requires:       gdk-pixbuf >= 2.35.1
Requires:       shared-mime-info
Requires:       harfbuzz
Requires:       gettext
%endif

%description
PCManFM is a file manager with tabs, bookmarks and thumbnails.
This is an unofficial AIX port of PCManFM 1.4.0 with libfm 1.4.1 and
menu-cache 1.1.1. It is modified for AIX and is not made or supported by the
LXDE authors. Everything is installed under %{appdir}.
Start it with %{appdir}/bin/pcmanfm.

%prep
%setup -q -n pcmanfm-src

%build
GTKROOT=%{gtkroot} GTKPC=%{gtkpc} sh rpm/build-staged.sh $PWD $PWD/work $PWD/stage %{jobs}

%install
mkdir -p %{buildroot}/opt
cp -Rp stage%{appdir} %{buildroot}/opt/
D=%{buildroot}%{appdir}
# Only for building other programs: not shipped.
for d in include lib/pkgconfig share/gtk-doc share/vala; do
  if [ -d $D/$d ]; then mkdir -p unused/$d; mv $D/$d unused/$d/; fi
done
mkdir -p $D/libexec $D/share/licenses $D/share/doc $D/share/applications
mv $D/bin/pcmanfm $D/libexec/pcmanfm.bin
cp rpm/pcmanfm.sh $D/bin/pcmanfm
cp rpm/apps/* $D/share/applications/
# Terminal for "open in terminal" and for programs such as vi. libfm knows the options of a terminal by its program name.
cp rpm/xfce4-terminal.sh $D/libexec/xfce4-terminal
grep '^terminal=' $D/etc/xdg/libfm/libfm.conf && exit 1
awk '{print} /^.config.$/{print "terminal=%{appdir}/libexec/xfce4-terminal"}' $D/etc/xdg/libfm/libfm.conf > work/d
grep '^terminal=%{appdir}/libexec/xfce4-terminal$' work/d; cp work/d $D/etc/xdg/libfm/libfm.conf
# Menu entries work without our folder in PATH.
for f in $D/share/applications/*.desktop $D/etc/xdg/autostart/*.desktop; do
  [ -f $f ] || continue
  sed -n -e 's/^Exec=//p' -e 's/^TryExec=//p' $f | sed 's/ .*//' | sort -u | while read n; do
    case $n in /*|"") ;; *) if [ -f $D/bin/$n ]; then sed -e "s,^Exec=$n\$,Exec=%{appdir}/bin/$n," -e "s,^Exec=$n ,Exec=%{appdir}/bin/$n ," -e "s,^TryExec=$n\$,TryExec=%{appdir}/bin/$n," $f > work/d; cp work/d $f; fi ;; esac
  done
done
# Marks this folder for the desktop: see bin/pcmanfm.
: > $D/share/applications/.unofficial-rpm
cp rpm/LICENSE.MIT-added $D/share/licenses/
for n in pcmanfm libfm menu-cache; do cp src/$n/COPYING $D/share/licenses/COPYING.$n; done
cp rpm/README.AIX patches/*.patch $D/share/doc/
find $D -type d -exec chmod 755 {} \;
find $D -type f -exec chmod 644 {} \;
find $D/bin $D/libexec $D/lib -type f -exec chmod 755 {} \;
# Debug data of libgcc names folders of the machine that built gcc. strip does not work inside
# archives, so each member is taken out, stripped and put into a new archive.
%if "%{_os}" == "aix"
/usr/bin/strip -X64 $D/libexec/pcmanfm.bin $D/libexec/menu-cache/* $D/bin/lxshortcut $D/bin/libfm-pref-apps $D/lib/libfm/modules/*.so
mkdir work/strip
for a in $(find $D/lib -name '*.a' -type f); do
  ( cd work/strip; m=$(/usr/bin/ar -X64 -t $a); /usr/bin/ar -X64 -x $a
    chmod u+w $m; /usr/bin/strip -X64 $m; /usr/bin/ar -X64 -c -q new.a $m; cat new.a > $a; rm -f $m new.a )
done
%endif

%files
%defattr(-,root,system,-)
%{appdir}

%changelog
* Sat Dec 26 2026 Unofficial build - 1.4.0-1
- First package
