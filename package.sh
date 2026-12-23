#!/bin/bash

# Script to package ffmpeg into a compressed archive.
# This does not package into any specific package format.
# An install script is packaged with into the compressed archive root.
# The install script can be used to install the files in their respective locations 
# on a linux system.

extra_ver="$1"
script_path="$(realpath "${BASH_SOURCE[0]}")"
src_root="$(dirname "${script_path}")"
pkg_dir="${src_root}/package"
rel_file="${src_root}/RELEASE"
tar_name="ffmpeg"
if [ -f "${rel_file}" ]; then
    rel_ver="$(head -n 1 "${rel_file}")"
    if [ "${rel_ver}" != '' ]; then
        tar_name+="-${rel_ver}"
    fi
fi

if [ "$extra_ver" != '' ]; then
    tar_name+="-${extra_ver}"
fi
tar_name+='.tar.gz'

if [ -d "${pkg_dir}" ]; then
    rm -rf "${pkg_dir}"
fi

mkdir "${pkg_dir}"
DESTDIR="${pkg_dir}" make install &&
    cp "${src_root}/tools/install.sh" "${pkg_dir}/" &&
    tar -czvf "${src_root}/${tar_name}" --directory "${pkg_dir}" . &&
    mv "${src_root}/${tar_name}" "${pkg_dir}/"
