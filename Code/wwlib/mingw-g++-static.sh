#!/bin/bash
# Drop MinGW pthread DLL import libs; link libwinpthread.a via project link_args.
REAL_CPP=i686-w64-mingw32-g++
filtered=()
for arg in "$@"; do
	case "$arg" in
		*libwinpthread.dll.a*|*libpthread.dll.a*) continue ;;
	esac
	filtered+=("$arg")
done
exec "$REAL_CPP" "${filtered[@]}"
