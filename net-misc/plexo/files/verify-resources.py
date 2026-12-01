# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

"""Check that the upstream amd64 bundle matches the pinned source revision.

Upstream began publishing native Linux amd64 builds at 1.0.0_rc.7, so the
package no longer repacks foreign-architecture resources onto a separately
downloaded Electron. What still needs guarding is that the shipped bundle is
the one the lockfile describes, and that every native addon the runtime can
load on this architecture is really x86-64.
"""

import json
from pathlib import Path
import struct
import sys

ELF_MAGIC = b"\x7fELF"
EM_X86_64 = 0x3E
LINUX_X64_DIRS = ("linux_x64", "linux-x64")
# napi-rs ships each platform's binary as its own package, such as
# @oxc-parser/binding-linux-x64-gnu (added in 1.0.0). Only the glibc build
# counts; a -musl twin would never satisfy a family.
NAPI_LINUX_X64_SUFFIX = "-linux-x64-gnu"


def elf_machine(path):
    """Return the e_machine of an ELF file, or None if it is not ELF."""
    with path.open("rb") as handle:
        header = handle.read(20)
    if len(header) < 20 or header[:4] != ELF_MAGIC:
        return None
    return struct.unpack_from("<H", header, 18)[0]


def asar_package(archive_path):
    """Return the package.json object embedded in an ASAR archive."""
    archive = archive_path.read_bytes()
    header_size = struct.unpack_from("<I", archive, 4)[0]
    json_size = struct.unpack_from("<I", archive, 12)[0]
    header = json.loads(archive[16:16 + json_size])
    payload_start = 8 + header_size

    entry = header["files"].get("package.json")
    if not entry or "offset" not in entry:
        raise ValueError("ASAR archive has no inline package.json")
    start = payload_start + int(entry["offset"])
    end = start + entry["size"]
    if start < payload_start or end > len(archive):
        raise ValueError("Invalid ASAR extent for package.json")
    return json.loads(archive[start:end])


def main():
    resources, lock_path, app_version, electron_version, runtime = sys.argv[1:]

    lock = json.loads(Path(lock_path).read_text())["packages"]
    if lock[""]["version"] != app_version:
        raise ValueError("Source version does not match the ebuild")
    if lock["node_modules/electron"]["version"] != electron_version:
        raise ValueError("Electron version does not match the upstream lockfile")

    runtime = Path(runtime)
    if elf_machine(runtime) != EM_X86_64:
        raise ValueError(f"Bundled Electron runtime is not x86-64: {runtime}")

    resources = Path(resources)
    package = asar_package(resources / "app.asar")
    if package["name"] != "plexo" or package["version"] != app_version:
        raise ValueError("Packaged application does not match the source version")

    # Upstream ships every architecture's prebuilt addons side by side. Only the
    # Linux x86-64 copies are ever loaded here, so those must all be x86-64; a
    # native addon with no such build at all would fail at runtime. Koffi keeps
    # its builds under build/koffi/linux_x64, the node-gyp-build addons added
    # by the torrent engine under prebuilds/linux-x64. Since rc.15 bufferutil
    # and utf-8-validate also ship a build/Release copy, which node-gyp-build
    # loads in preference to the prebuilds, so that copy must be x86-64 too.
    addons = sorted(resources.rglob("*.node"))
    for addon in addons:
        if addon.is_symlink():
            raise ValueError(f"Native addon link requires review: {addon}")
        if addon.parent.name in LINUX_X64_DIRS and elf_machine(addon) != EM_X86_64:
            raise ValueError(f"Native addon is not x86-64: {addon}")
        if addon.parent.name == "Release" and elf_machine(addon) != EM_X86_64:
            raise ValueError(f"Native addon is not x86-64: {addon}")
        if (addon.parent.name.endswith(NAPI_LINUX_X64_SUFFIX)
                and elf_machine(addon) != EM_X86_64):
            raise ValueError(f"Native addon is not x86-64: {addon}")

    families = {addon.parent.parent for addon in addons}
    for family in sorted(families):
        if any(
            build
            for name in LINUX_X64_DIRS
            for build in (family / name).glob("*.node")
            if not build.name.endswith(".musl.node")
        ):
            continue
        # A build/Release family is satisfied by its x86-64 Release copy,
        # which was checked above and is what node-gyp-build loads first.
        if family.name == "build" and any(
            elf_machine(build) == EM_X86_64
            for build in (family / "Release").glob("*.node")
        ):
            continue
        # A napi-rs family is satisfied by its glibc linux-x64 package, whose
        # binary was checked above to be x86-64.
        if any(
            elf_machine(build) == EM_X86_64
            for package in family.iterdir()
            if package.is_dir() and package.name.endswith(NAPI_LINUX_X64_SUFFIX)
            for build in package.glob("*.node")
        ):
            continue
        raise ValueError(f"Native addon has no Linux x86-64 build: {family}")

    print(
        f"Verified Plexo {app_version}: upstream amd64 bundle, "
        f"Electron {electron_version}, {len(addons)} native addon(s)"
    )


if __name__ == "__main__":
    main()
