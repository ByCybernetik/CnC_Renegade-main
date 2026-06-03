#!/bin/bash
REAL_CC=i686-w64-mingw32-gcc
filtered=()
for arg in "$@"; do
	case "$arg" in
		*libwinpthread.dll.a*|*libpthread.dll.a*) continue ;;
	esac
	filtered+=("$arg")
done
exec "$REAL_CC" "${filtered[@]}"
