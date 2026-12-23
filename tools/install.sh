#!/bin/sh

# CAREFUL: This overwrites existing files and symlinks!
# Installs packaged contents into system root following their current directory structure.
# This will install everything in the same directory that this script is located in.

if [ "$(id -u)" -ne 0 ]; then
    printf '%s\n' "This script must be run as root." >&2
    exit 1
fi

src_root="$(CDPATH= cd -P "$(dirname "$0")" && pwd -P)" || exit 1
script_path="${src_root}"/$(basename "$0")

find "${src_root}" -exec sh -c '
path="$1"
script_path="$2"
src_root="$3"
sys_path="${path#"${src_root}"}"
if [ "$path" != "${script_path}" ] && [ "$path" != "${src_root}" ]; then
    if [ -L "${path}" ]; then
        mkdir -p "$(dirname "${sys_path}")" &&
            rm -f "${sys_path}" &&
            cp -P "${path}" "${sys_path}"
    elif [ -f "${path}" ]; then
        mkdir -p "$(dirname "${sys_path}")" &&
            rm -f "${sys_path}" &&
            cp -f "${path}" "${sys_path}"
    elif [ -d "${path}" ]; then
        mkdir -p "${sys_path}"
    else
        printf '"'"'%s\n'"'"' "${path} is not valid. Skipping..."
    fi
fi
' sh {} "${script_path}" "${src_root}" \;
