#!/bin/bash
# Assemble the sfdk project that builds the Waves RPM:
#   engine/   the cross-built engine, installed and stripped
#   <repo>/   exported frontends with Waves' identity applied
#   rpm/, data/
# Then build it with:  cd $STAGE && sfdk -c target=ffesr-aarch64 -c no-fix-version build
# STAGE=<dir> and SRC_<repo>=<checkout> (dashes as underscores) build topic
# branches side by side.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
top=$(cd "$here/../../.." && pwd)
wt=$top/.claude/worktrees
: "${OBJDIR:=$top/obj-aarch64}"
: "${STAGE:=$top/stage}"

mkdir -p "$STAGE"
# Start from a clean stage; only remove what this script creates.
for d in engine inst build-tree qtmozembed embedlite-components \
         sailfish-components-webview sailfish-browser rpm data RPMS; do
    if [ -e "$STAGE/$d" ]; then
        rm -r -- "${STAGE:?}/$d"
    fi
done

echo "== engine"
PATH=$OBJDIR/bin:$PATH make -s -C "$OBJDIR/mobile/sailfishos/installer" \
    install DESTDIR="$STAGE/engine" >/dev/null
find "$STAGE/engine/usr/lib64" -type f \( -name '*.so' -o -name plugin-container \) \
    -exec llvm-strip --strip-unneeded {} +

echo "== frontends"
# A checkout can be replaced, e.g. SRC_sailfish_browser=<worktree>, to build
# a topic branch.
for repo in qtmozembed embedlite-components sailfish-components-webview sailfish-browser; do
    var=SRC_${repo//-/_}
    src=${!var:-$wt/$repo}
    mkdir -p "$STAGE/$repo"
    git -C "$src" archive HEAD | tar -x -C "$STAGE/$repo"
    git -C "$src" submodule foreach --quiet \
        "mkdir -p \"$STAGE/$repo/\$sm_path\" && git archive HEAD | tar -x -C \"$STAGE/$repo/\$sm_path\""
done
"$here/tools/rename-waves.sh" "$STAGE"/qtmozembed "$STAGE"/embedlite-components \
    "$STAGE"/sailfish-components-webview "$STAGE"/sailfish-browser

cp -r "$here/rpm" "$here/data" "$STAGE/"
# The launcher icon at the sizes Sailfish OS uses for app icons.
for size in 86 108 128 172 256; do
    mkdir -p "$STAGE/data/icons/${size}x$size"
    rsvg-convert -w "$size" -h "$size" "$here/data/icons/waves.svg" \
        -o "$STAGE/data/icons/${size}x$size/waves.png"
done
du -sh "$STAGE/engine"
