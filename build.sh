#!/usr/bin/env bash
# Build Vesper Linux from source: fetch -> host tools -> packages -> ISO.
#   sudo ./build.sh              full build (resumable; finished packages are skipped)
#   sudo ./build.sh packages     only (re)build packages
#   sudo ./build.sh iso          only rebuild the ISO from the existing repo
set -euo pipefail
here=$(dirname "$0")
case ${1:-all} in
    fetch)    "$here/scripts/fetch.sh" ;;
    packages) "$here/scripts/build-packages.sh" "${@:2}" ;;
    iso)      "$here/scripts/build-iso.sh" ;;
    all)      "$here/scripts/fetch.sh"
              "$here/scripts/host-tools.sh"
              "$here/scripts/build-packages.sh"
              "$here/scripts/build-iso.sh" ;;
    *) echo "usage: $0 [all|fetch|packages [pkg...]|iso]" >&2; exit 1 ;;
esac
