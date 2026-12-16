#!/usr/bin/env bash
# Generate the vesper-cc compiler wrapper (always links statically): the host's gcc, but with every header
# and library path redirected to Vesper's own musl in $SYSROOT (like musl-gcc).
set -euo pipefail
. "$(dirname "$0")/common.sh"

[[ -f $SYSROOT/usr/lib/libc.a ]] || die "musl is not in the sysroot yet"
tc=$WORK/toolchain
mkdir -p "$tc/bin"

cat > "$tc/vesper-musl.specs" <<SPECS
%rename cpp_options old_cpp_options

*cpp_options:
-nostdinc -isystem $SYSROOT/usr/include -isystem include%s %(old_cpp_options)

*cc1:
%(cc1_cpu) -nostdinc -isystem $SYSROOT/usr/include -isystem include%s

*link_libgcc:
-L$SYSROOT/usr/lib -L .%s

*libgcc:
libgcc.a%s %:if-exists(libgcc_eh.a%s)

*startfile:
%{!shared: $SYSROOT/usr/lib/Scrt1.o} $SYSROOT/usr/lib/crti.o crtbeginS.o%s

*endfile:
crtendS.o%s $SYSROOT/usr/lib/crtn.o

*link:
-nostdlib -static %{rdynamic:-export-dynamic}

SPECS

cat > "$tc/bin/vesper-cc" <<WRAP
#!/bin/sh
exec gcc "\$@" -static -specs "$tc/vesper-musl.specs"
WRAP
chmod +x "$tc/bin/vesper-cc"

# pkg-config that only ever looks inside the sysroot
cat > "$tc/bin/vesper-pkg-config" <<WRAP
#!/bin/sh
export PKG_CONFIG_LIBDIR="$SYSROOT/usr/lib/pkgconfig:$SYSROOT/usr/share/pkgconfig"
export PKG_CONFIG_SYSROOT_DIR="$SYSROOT"
unset PKG_CONFIG_PATH
exec pkg-config --static "\$@"
WRAP
chmod +x "$tc/bin/vesper-pkg-config"
msg2 "toolchain wrapper ready: $tc/bin/vesper-cc"
