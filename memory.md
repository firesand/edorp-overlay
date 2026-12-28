# EDORP Memory

This file is the durable working memory for this workspace. Read it at the
start of future sessions before making assumptions.

## User Preferences

- Challenge ideas before agreeing. Look for weak assumptions, hidden risks,
  vague logic, and likely failure points early.
- Be direct and concise. Avoid empty praise, filler validation, and vague
  encouragement.
- Agreement should be earned: agree only after testing the idea and add useful
  reasoning.
- Prefer practical implementation over long theory when the direction is clear.
- Use `sudo` in commands and docs. These systems do not have `doas`; the
  README and these notes used it until 2026-11-03.

## Current Goal

Create a personal Gentoo overlay that can be synced and updated across machines.
The overlay is intended for personal packages and experiments, starting with:

- Fluxcast, currently associated with SSH PC GenX.
- MAME-related work under `/home/edo/mame`, including MAME, HBMAME, and
  LinuxMAMEUI.
- Future applications can be added later.

Status as of 2026-07-19:

- `/home/edo/EDORP` has been initialized as the EDORP overlay root.
- Git has been initialized locally on branch `main`.
- Local Git identity is configured as `firesand <firesand@gmail.com>`.
- Initial commit exists: `51f128b Initial EDORP Gentoo overlay`.
- Remote `origin` is configured as `git@github.com:firesand/edorp-overlay.git`.
- Push to GitHub is complete. `main` tracks `origin/main`, and GitHub remote
  head is `5c88785aaba1fa2a6cd0078900754348233dfa54`.
- `/home/edo/mame` does not exist. Existing related paths found:
  `/home/edo/MAME` is a symlink to `/home/edo/ArcadeDev/LinuxMAMEUI`, and
  `/home/edo/ArcadeDev/MAME` is empty.
- Fluxcast overlay content was imported from
  `/home/edo/Fluxcast/fluxcast-overlay-bundle.tar.gz`.
- LinuxMAMEUI/MAME/HBMAME ebuilds were imported from
  `/home/edo/ArcadeDev/LinuxMAMEUI/packaging/gentoo`.
- ASUS laptop ebuilds (`asusctl`, `supergfxctl`, `unigine-superposition`) were
  imported from `/home/edo/Downloads/Asus-Gentoo/asus-gentoo-overlay` on the
  Intel Gentoo laptop (`192.168.0.10`). Only the overlay packages were imported;
  local setup scripts from that directory were excluded.
- `equery-gui` source lives at `https://github.com/firesand/equery-gui`. The
  overlay ebuild is `app-portage/equery-gui/equery-gui-0.1.0.ebuild`.
- `sys-firmware/ds5dongle` packages upstream DualSense Pico 2 W bridge
  firmware from https://github.com/awalol/DS5Dongle (PV `0.7.2` → tag
  `v0.7.2-hotfix`).
- `app-emulation/winboat` packages the upstream WinBoat 0.9.2 amd64
  prebuilt from https://github.com/winboat-org/winboat (site:
  https://www.winboat.app/). Runtime needs FreeRDP 3.x with sound plus
  Docker Compose v2 or Podman Compose; KVM required.

## Overlay Direction

The overlay should be a real Gentoo ebuild repository, not a raw dump of source
trees or local working directories.

Recommended repository name:

```text
edorp-overlay
```

Minimal structure:

```text
edorp-overlay/
  metadata/
    layout.conf
  profiles/
    repo_name
  games-emulation/
    fluxcast/
      fluxcast-9999.ebuild
      metadata.xml
    linuxmameui/
      linuxmameui-9999.ebuild
      metadata.xml
```

Minimal metadata:

```text
metadata/layout.conf: masters = gentoo guru
profiles/repo_name: edorp
```

Actual `metadata/layout.conf` now uses:

```text
masters = gentoo guru
thin-manifests = true
sign-manifests = false
```

Actual categories currently listed:

```text
app-benchmarks
app-emulation
app-misc
app-portage
app-text
dev-python
games-emulation
gui-apps
net-analyzer
net-misc
net-wireless
sys-firmware
sys-power
```

## Sync Model

The overlay should be hosted on GitHub and registered through
`/etc/portage/repos.conf/edorp.conf`, for example:

```ini
[edorp]
location = /var/db/repos/edorp
sync-type = git
sync-uri = https://github.com/firesand/edorp-overlay.git
auto-sync = yes
masters = gentoo guru
priority = 70
```

Sync command:

```bash
emerge --sync edorp
```

The repo is public, so use HTTPS for Portage sync. Do not use SSH for
`sync-uri` unless the repo becomes private and root has GitHub SSH access.

`metadata/edorp.conf` contains the ready-to-copy Portage config. Installing it
requires root:

```bash
sudo eselect repository enable guru
sudo emerge --sync guru
sudo cp metadata/edorp.conf /etc/portage/repos.conf/edorp.conf
```

## Repository Hygiene

Do not commit:

- ROMs, CHDs, samples, BIOS dumps, or other copyrighted emulator content.
- Build outputs, cache directories, binaries, large archives, or generated logs.
- Local machine configuration that is not portable.
- Secrets, SSH keys, tokens, private URLs, or credentials.

Commit only:

- Ebuilds.
- `metadata.xml`.
- Small patches required by ebuilds.
- Small helper files under package `files/` directories.
- Documentation that explains package choices and local policy.

## Package Placement

- Use `-9999` live ebuilds for Git-based packages while they are still moving.
  Add versioned ebuilds later when the source release model is stable.

Actual imported package placement:

- `net-misc/fluxcast`
- `dev-python/pystray`
- `dev-python/upnpclient`
- `app-emulation/linuxmameui`
- `app-emulation/mame`
- `app-emulation/hbmame`
- `app-emulation/mameuix`
- `app-portage/equery-gui`
- `app-text/markitdown` (document-to-Markdown CLI and Python library)
- `dev-python/magika` (mandatory MarkItDown content-type detector)
- `sys-power/asusctl` (ASUS ROG laptop, systemd only)
- `sys-power/supergfxctl` (ASUS hybrid-GPU laptop, systemd only)
- `app-benchmarks/unigine-superposition` (general benchmark, not ASUS-specific)
- `net-wireless/wiflux` (wireless security auditor; versioned upstream release)
- `net-wireless/hcxtools` (capture conversion and hash-analysis tools)
- `net-wireless/hcxdumptool` (monitor-mode capture and PMKID collection)
- `net-wireless/pixiewps` (offline Pixie-Dust analysis)
- `net-wireless/mdk4` (additional IEEE 802.11/deauthentication backend)
- `net-wireless/bully` (alternative WPS backend)
- `net-analyzer/bettercap` (modular network and wireless auditing framework)
- `sys-firmware/ds5dongle` (DualSense Pico 2 W bridge firmware + config helper)
- `sys-kernel/kernelsmith` (guided custom kernel builder GUI; live ebuild only)
- `net-misc/misterdownloadmanager` (Mister Download Manager plus Plexo's
  network combining and Usenet, from the firesand fork; live ebuild only)

## DS5Dongle (Jul 2026)

- Upstream: https://github.com/awalol/DS5Dongle
- Overlay package: `sys-firmware/ds5dongle/ds5dongle-0.7.2.ebuild`, keyword
  `~amd64`.
- Gentoo PV `0.7.2` maps to upstream tag/release asset `v0.7.2-hotfix` via
  `MY_PV`. When bumping, keep `MY_PV`, the UF2 filename, and any
  `other-boards` zip name aligned with the published tag.
- Packaging model: install the upstream prebuilt Pico 2 W UF2 under
  `/usr/share/ds5dongle/`, optionally the Pico W and Waveshare UF2s from
  `other.board.zip` when `USE=other-boards`, and install
  `tools/config_tool.py` as `/usr/bin/ds5dongle-config` with
  `dev-python/hidapi`. Do not attempt an in-tree Pico SDK / arm-none-eabi
  cross build unless that toolchain story is deliberately added later.
- Runtime configuration also exists as the upstream web UI at
  https://ds5.awalol.eu.org; the ebuild only packages the local HID helper.
- Watcher entry uses a regex that strips an optional `-hotfix` suffix so the
  dashboard compares against Gentoo PV `0.7.2`.

Install:

```bash
echo "sys-firmware/ds5dongle ~amd64" | sudo tee /etc/portage/package.accept_keywords/edorp-ds5dongle
sudo emerge -av sys-firmware/ds5dongle
```

Validation completed on 2026-07-19:

- Manifest generation fetched the `v0.7.2-hotfix` source archive, Pico 2 W UF2,
  and `other.board.zip`.
- `pkgcheck scan` reported only the informational `PythonCompatUpdate` for
  `python3_15` (kept at 3.12–3.14 to match current overlay Python practice).
- Image install passed with and without `USE=other-boards`. Default install
  stages `/usr/share/ds5dongle/ds5-bridge-pico2w.uf2` and
  `/usr/bin/ds5dongle-config`; `other-boards` also stages the Pico W and
  Waveshare UF2s under `/usr/share/ds5dongle/other-boards/`.

## MarkItDown (Jul 2026)

- Source repo: `/home/edo/markitdown` → https://github.com/microsoft/markitdown
- Overlay packages: `app-text/markitdown-0.1.6`, its mandatory
  `dev-python/magika-0.6.3` dependency, and the optional-format dependencies
  `dev-python/cobble-0.1.4`, `dev-python/mammoth-1.11.0`,
  `dev-python/pdfplumber-0.11.10`, and `dev-python/python-pptx-1.0.2`.
- MarkItDown builds from GitHub tag `v0.1.6`; Magika builds from its PyPI sdist.
  Both use Hatchling through `distutils-r1` and support Python 3.12–3.14.
- MarkItDown is licensed under MIT plus Apache-2.0 for bundled dwml-derived
  DOCX math code. `ThirdPartyNotices.md` is installed with the documentation.
- Supported optional USE flags are `docx`, `outlook`, `pdf`, `pptx`, `xls`,
  and `xlsx`. Do not claim parity with upstream's `[all]` extra: audio,
  YouTube, and Azure support is intentionally not packaged.
- PDF support uses an extraction-only `dev-python/pdfplumber-0.11.10` package.
  Text, words, forms, and tables work, but `Page.to_image()` rasterization is
  disabled because pypdfium2 depends on a bundled PDFium stack that MarkItDown
  does not use.
- DOCX support uses `dev-python/mammoth-1.11.0` and
  `dev-python/cobble-0.1.4`; PPTX support uses
  `dev-python/python-pptx-1.0.2`.
- GURU must be enabled because `dev-python/markdownify` and
  `sci-libs/onnxruntime` come from GURU. EDORP therefore declares
  `masters = gentoo guru`; `metadata/edorp.conf` must not override that with
  Gentoo alone.
- ONNX Runtime must use `python`, and its current dependency requires
  `sci-ml/onnx[disableStaticReg]`. The base package dependency stack is about
  453 MiB of source downloads on the current amd64 system; enabling
  `docx pdf pptx` raises the preview to about 517 MiB.
- Ebuild compile/install passed for Python 3.13 and 3.14. End-to-end MarkItDown
  conversion passed for DOCX, PPTX, ordinary PDF text, and PDF tables on both
  interpreters. Sixteen targeted MarkItDown tests passed per interpreter,
  including HTML, CSV, JSON, and RSS/XML fixtures. Plain text, generic XML,
  nested ZIP, and a mixed ZIP containing HTML, CSV, JSON, XML, DOCX, PPTX, and
  PDF were also smoke-tested on both interpreters. ZIP entries are read into
  memory without an upstream size or recursion limit, so untrusted archives
  remain a resource-exhaustion risk;
  pdfplumber passed 33 tests per interpreter, and python-pptx passed its full
  2,700-test suite per interpreter.

ASUS laptop scope:

- `sys-power/asusctl` and `sys-power/supergfxctl` require `sys-apps/systemd` and
  are intended for ASUS laptops running Gentoo with systemd.
- `app-benchmarks/unigine-superposition` has no ASUS or systemd requirement.

Do not move LinuxMAMEUI/MAME/HBMAME categories casually. The existing local
packaging uses `app-emulation`, and that category exists in the local Gentoo
tree.

Known portability issue:

- `app-emulation/linuxmameui` currently uses `SRC_URI="${P}.tar.gz"` with
  `RESTRICT=fetch`, so every machine needs the same local distfile unless the
  project gets a real release tarball or Git-based live ebuild.

## MAMEUIx (Jul 2026)

- Source repo: `/home/edo/MAMEUIx` → https://github.com/firesand/MAMEUIx
- Overlay ebuilds: `app-emulation/mameuix/mameuix-0.1.7.ebuild` (GitHub tag
  `v0.1.7`, with `CRATES` + `CARGO_CRATE_URIS`) and `mameuix-9999.ebuild`
  (live: `git-r3` + `cargo_live_src_unpack`).
- RDEPEND on `>=app-emulation/mame-0.200` from this overlay. Rust 1.88.0 is
  the minimum because the application uses stabilized `let` chains; edition
  2024 alone would misleadingly suggest Rust 1.85.
- Tag `v0.1.7` exists on GitHub. Manifest for `0.1.7` adds the new app
  tarball while reusing the same crate set as `0.1.6`. Regenerating Manifest is
  slow (~593 crate fetches);
  use a writable `DISTDIR` if system `/var/cache/distfiles` is not writable:
  `DISTDIR="$PWD/.distfiles" PORTAGE_TMPDIR="$PWD/.portage-tmp" ebuild ... manifest`
- Prefer versioned `=app-emulation/mameuix-0.1.7` for the Classic-menu fix
  release when keywords allow. The previous `0.1.6` ebuild was removed from the
  overlay update because `pkgcheck` reported it as a redundant same-slot,
  same-keyword version once `0.1.7` existed.

Validation completed on 2026-07-12:

- All 593 registry crates match `Cargo.lock`; size, BLAKE2B, and SHA512 match
  every corresponding Manifest entry. The v0.1.6 source digest also matches.
- Release compile and image install passed. The ebuild uses system xz and zstd
  libraries where supported instead of the crates' bundled copies.
- The ebuild test phase passed all 44 tests. A separate run with the official
  Rust 1.88.0 toolchain also passed 44/44, confirming the declared minimum.
- `desktop-file-validate` passed; all six PNG icon sizes and the scalable SVG
  were installed.
- `cargo.eclass` warns because the package lists 593 crates. A release-provided
  crate tarball would be preferable in the future, but none currently exists.

Classic-menu hotfix and overlay audit completed on 2026-07-17:

- MAMEUIx release `v0.1.7` fixes the duplicate legacy toolbar that made File,
  Game, Options, Tools, and Help menus unresponsive in Classic mode. The
  application smoke test passed with an old Classic config, Dock ↔ Classic
  switching, AppImage artifact smoke, and restart without deleting the config.
- `mameuix-9999.ebuild` has no branch or commit pin and uses `git-r3` plus
  `cargo_live_src_unpack`, so it already follows the fixed upstream `main`.
- Never repoint a versioned MAMEUIx ebuild to `main`; that would misrepresent
  package provenance and invalidate the distfile/Manifest relationship.
- GitHub Release `v0.1.7` is published at
  https://github.com/firesand/MAMEUIx/releases/tag/v0.1.7 with
  `MAMEUIx-0.1.7-x86_64.AppImage` and checksum assets.
- The upstream watcher baseline is now `0.1.7`, so the dashboard should not keep
  reporting the already-packaged Classic-menu hotfix as pending.
- `metadata.xml` and the `9999` ebuild did not need changes for this bump.
- Overlay validation for `0.1.7` completed on 2026-07-17: `pkgdev manifest -d
  /home/edo/EDORP/.distfiles app-emulation/mameuix`, `pkgcheck scan
  app-emulation/mameuix`, `python -m unittest discover .github/tests`, and
  `DISTDIR=/home/edo/EDORP/.distfiles
  PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp PORTAGE_USERNAME=edo
  PORTAGE_GRPNAME=edo ebuild app-emulation/mameuix/mameuix-0.1.7.ebuild clean
  test install` all passed. The ebuild test phase ran 45 tests.

Install (versioned):

```bash
emerge --sync edorp
echo "=app-emulation/mameuix-0.1.7 ~amd64" | sudo tee /etc/portage/package.accept_keywords/edorp-mameuix
sudo emerge -av app-emulation/mameuix
```

Install (live):

```bash
echo "=app-emulation/mameuix-9999 **" | sudo tee /etc/portage/package.accept_keywords/edorp-mameuix
sudo emerge -av =app-emulation/mameuix-9999
```

Portable AppImage (non-Gentoo / no emerge):

- Built from `/home/edo/MAMEUIx` via **CI** `appimage.yml` (ubuntu-22.04, glibc 2.35) — **jangan** build release di Gentoo langsung
- Lokal: `./build-appimage-docker.sh` (butuh docker/podman) atau
  `gh workflow run appimage.yml -f build_tag=v0.1.7 -f upload_to_release=true`
- Asset: `MAMEUIx-<ver>-x86_64.AppImage` di https://github.com/firesand/MAMEUIx/releases
- Bundles MAMEUIx + GUI libs only; **MAME tetap eksternal** (sama model ebuild `RDEPEND`)
- Debian/Ubuntu: MAME biasanya di `/usr/games/mame` — AppImage v0.1.6+
  auto-detect (commit `f7ea45d`).

## Wiflux (Jul 2026)

- Upstream: https://github.com/Leadrogue/Wiflux
- Overlay package: `net-wireless/wiflux/wiflux-1.0.5-r3.ebuild`, keyword
  `~amd64`, based on upstream release `v1.0.5` (2026-07-10).
- Fetch the official sdist `wiflux-1.0.5.tar.gz`, not the wheel or Linux
  installer. Upstream SHA256 is
  `062dcd5ef1caf93890c7e7f055dee117432d6e7d58de2ca40ffdc59185091d7a`.
- Build model: `distutils-r1` + PEP 517/setuptools. `dev-python/pip` is not an
  ebuild dependency. Python runtime dependency is only `dev-python/rich`;
  Python itself must provide `sqlite` and `ssl`.
- Required external tools are `net-wireless/aircrack-ng`,
  `net-wireless/hcxtools`, `net-wireless/iw`, and `sys-apps/iproute2`.
  `hcxtools` became a hard dependency in `-r1` because Wiflux's primary
  handshake detection path has no effective fallback without
  `hcxpcapngtool`.
- Available optional integrations are advertised after install:
  `app-crypt/hashcat`, `net-wireless/reaver`, and
  `net-analyzer/wireshark[tshark]`, plus EDORP packages
  `net-wireless/hcxdumptool`, `net-wireless/pixiewps`,
  `net-wireless/mdk4`, `net-wireless/bully`, and
  `net-analyzer/bettercap`. Do not turn these optional executable backends
  into USE-controlled dependencies merely to remove startup warnings.
- Downstream patch `wiflux-1.0.5-no-apt-prompt-on-non-debian.patch` prevents
  Wiflux from offering its Debian `apt-get` auto-installer on Gentoo. Keep this
  patch until upstream provides distribution-neutral package handling.
- Downstream patch `wiflux-1.0.5-no-runtime-write-to-usr.patch` prevents the
  privileged process from auto-unpacking `rockyou.txt.gz` into package-manager-
  owned `/usr`. Decompress a dictionary to a writable location and pass it via
  `--dict FILE`.
- Downstream test-only patch
  `wiflux-1.0.5-fix-environment-dependent-tests.patch` skips inaccessible
  developer captures under `/root` and mocks the external `airodump-ng`
  process. It does not alter installed runtime behavior.
- Revision `-r2` adds `wiflux-1.0.5-runtime-recovery.patch`. The Python
  runtime identifies itself as `1.0.5.post1+edorp` and includes stable-device
  interface recovery after driver reprobes, Airodump output diagnostics and
  renamed-interface synchronization, newest-CAP selection, Reaver/Bully/Wash
  fatal-signal circuit breakers, Bully PIN flag/routing fixes, a shared WPS
  deadline, and terminal-output sanitization. Its added regression tests bring
  the suite to 143 tests (130 pass, 13 environment-dependent skips).
- The installed `/usr/bin/wiflux` is Portage-owned and intentionally has no
  pip `RECORD`. Never run the upstream `install.sh`, `pip --ignore-installed`,
  or create a fake RECORD against `/usr`; update it with `emerge`. The patched
  standalone installer now detects package-manager ownership and exits safely.
- Revision `-r3` adds `wiflux-1.0.5-restore-network-services.patch`; the
  runtime reports `1.0.5.post2+edorp`. Before `airmon-ng check kill`, Wiflux
  snapshots only active systemd/OpenRC network services, runs conflict cleanup
  once, and restarts that exact set after interface cleanup when `--restore` is
  requested. It refuses destructive cleanup when a required snapshot fails,
  restores on SIGTERM/SIGHUP and setup failures, and uses the current
  post-reprobe interface name. Managed-mode restoration is verified with a
  direct `iw` fallback. Explicit `--dict` paths now fail fast when missing,
  empty, directories, or unreadable instead of silently falling back.
- Wiflux is a privileged wireless auditing tool. Use it only on owned or
  explicitly authorized networks.
- Current Gentoo `net-wireless/aircrack-ng` defaults enable `airdrop-ng` and
  `airgraph-ng`, whose ebuild supports Python 3.11/3.12 but not 3.13/3.14. On
  systems with only Python 3.13/3.14 targets, set
  `net-wireless/aircrack-ng -airdrop-ng -airgraph-ng` in package.use.

Install:

```bash
echo "net-wireless/aircrack-ng -airdrop-ng -airgraph-ng" | sudo tee /etc/portage/package.use/edorp-wiflux
echo "=net-wireless/wiflux-1.0.5-r3 ~amd64" | sudo tee /etc/portage/package.accept_keywords/edorp-wiflux
echo "=net-wireless/hcxtools-7.1.2 ~amd64" | sudo tee -a /etc/portage/package.accept_keywords/edorp-wiflux
sudo emerge -av net-wireless/wiflux
```

Validation completed on 2026-07-12:

- Manifest generation and upstream SHA256 comparison passed.
- PEP 517 compile and image install passed for Python 3.13 and 3.14.
- All 116 upstream tests ran on both Python versions; 103 passed and 13 were
  skipped per version because they require local captures or a rockyou
  installation.
- The staged image's `wiflux --help` returned status 0 on both Python versions.
- Dependency resolution passed with the documented `aircrack-ng` USE flags.
- Direct unprivileged `ebuild` runs on this machine need
  `PORTAGE_USERNAME=edo PORTAGE_GRPNAME=edo` because user `edo` is not in the
  `portage` group. The `/etc/gitconfig` permission warning comes from the local
  Portage environment and does not fail the ebuild.

Revision `-r2` validation completed on 2026-07-13:

- The complete `-r1` patch stack plus the runtime-recovery patch applied cleanly
  to the official 1.0.5 sdist.
- The real Portage `test` phase passed for Python 3.13 and 3.14. Each ran all
  143 tests: 130 passed and 13 were skipped for unavailable local captures or
  wordlists.
- The Portage image-install phase passed for both Python implementations. Both
  staged imports, distribution metadata, and `wiflux --help` report
  `1.0.5.post1+edorp` successfully.
- Manifest regeneration and `git diff --check` passed. `pkgcheck`/`repoman`
  were not installed in the active environment for this validation run.
- The failed wheel attempt did not modify the installed package: Portage still
  owned and verified all 396 files of `net-wireless/wiflux-1.0.5`.

Revision `-r3` validation completed on 2026-07-13:

- Unit tests mock all systemd, OpenRC, NetworkManager, `airmon-ng`, and radio
  mutations. The host service state is never changed by the test suite.
- A clean Portage test passed under both Python 3.13 and 3.14: 166 tests per
  implementation, with 153 passing and 13 intentionally skipped.
- The staged Portage image imports successfully and displays CLI help under
  Python 3.13 and 3.14. Package code and installed metadata both report
  `1.0.5.post2+edorp`.
- The standalone post2 wheel passed ZIP/RECORD, isolated import, entry-point,
  CLI-help, and compile checks. SHA256 is
  `578baedd44bc00fec0f07f37c74316eee91c5e05e20a7f9d53d2fb1be90e0d89`.
  The matching installer archive SHA256 is
  `be428e5e8c9061b9b9a5a6d709d2ff9b3493c43ab22dbd7cd1eabdd6756ebb3d`;
  its preflight refuses to overwrite the Portage-owned installation and points
  to `>=net-wireless/wiflux-1.0.5-r3`.
- Active-service snapshot on the affected host identifies both
  `wpa_supplicant.service` and `NetworkManager.service`, in that restore order.
- Thin Manifest regeneration and the final staged diff check passed;
  `pkgcheck`/`repoman` were not installed in the active environment.

## Wiflux support packages (Jul 2026)

- `net-wireless/hcxtools-7.1.2` uses the official release asset and provides
  `hcxpcapngtool`; it is a Wiflux hard dependency.
- `net-wireless/hcxdumptool-7.1.2` uses the matching official release and
  advertises the same-version hcxtools package for capture conversion.
- `net-wireless/pixiewps-1.4.2` uses the official `.tar.xz` release asset and
  exposes an enabled-by-default `openssl` USE flag. Its bundled crypto fallback
  remains buildable with `USE=-openssl`.
- `net-wireless/mdk4-4.2_p20260529` is pinned to upstream commit
  `3e214fc90710c9185f3783783b3b3c6c4e3098c2`. The old 4.2 tag lacks modern
  compiler fixes and has build/data-path defects, so do not replace the
  snapshot with that tag merely because it is labeled a release.
- `net-wireless/bully-2.0_p20260622` is pinned to upstream commit
  `a9ab51b2d66dfd318db9448f25f93b0397e10cf6`. The source snapshot contains a
  tracked prebuilt `src/bully`; the ebuild must remove it before compilation.
  Bully is only used by Wiflux when the operator selects `--bully`.
- `net-analyzer/bettercap-2.41.7` is built from source using `go-module` with
  module distfiles declared in the Manifest so compilation remains offline.
  Bettercap is an alternative deauthentication backend, not a Wiflux hard
  dependency. Its embedded web UI includes Font Awesome assets, so package
  license metadata must include their CC-BY-4.0, OFL-1.1, and MIT terms in
  addition to Bettercap's GPL-3 code.
- Bettercap caplets are pinned to commit
  `eb626871ad99ea8c4f9771f216caa2290e06a058` and installed under
  `/usr/share/bettercap/caplets`. A downstream patch disables
  `caplets.update` and corrects its help text because Portage owns those files;
  keep the patch unless upstream gains a package-manager-safe update mode.
- The Bettercap ebuild temporarily uses deprecated `EGO_SUM`/
  `go-module_set_globals` because EDORP has no immutable location for a
  generated dependency tarball. This is known packaging debt, not a clean
  long-term design. Migrate to a pinned dependency tarball before the eclass
  turns the deprecation into a fatal error.
- Bettercap's `iptables`, `net-tools`, `iproute2`, `iw`, `wireless-tools`, and
  `wpa_supplicant` integrations are runtime capabilities and remain
  `optfeature` suggestions. Do not add stale `libnetfilter_queue` or
  `libnfnetlink` dependencies: the built ELF does not link either library.
- Keep these tools optional by capability. Installing every backend does not
  improve every Wiflux run, and several operations still require a compatible
  monitor-mode adapter, full-frame injection support, and root privileges.

Validation completed on 2026-07-12:

- Bully built and installed through Portage with both `USE=-lua` and
  `USE=lua`. Both staged binaries reported `v2.0-00`; linkage matched the USE
  selection and neither image had an RPATH/RUNPATH. Upstream provides no test
  suite, so validation was limited to build, install, smoke, and ELF checks.
- Bettercap completed a fresh offline Portage build, all `go test ./...`
  tests, and image installation with the downstream caplets patch applied.
  The staged binary reported `v2.41.7`, installed 182 caplet files, linked only
  `libpcap`, `libusb-1.0`, and libc, and had no RPATH/RUNPATH.
- The Bettercap patch passed both `gpatch --dry-run` and `git apply --check`.
  Dependency resolution for Wiflux, hcxtools, Bully, and Bettercap completed
  without backtracking.
- Targeted `pkgcheck scan` found no package-specific issues outside the known
  Bettercap Go-eclass deprecations and Wiflux's informational Python 3.15
  compatibility suggestion.
- No live WPS, PMKID, deauthentication, injection, Bluetooth, or HID operation
  was attempted. Those checks require compatible hardware and an explicitly
  authorized test network.

## Upstream audit and bumps (Aug 2026)

Full upstream version audit on 2026-08-14 (working copy at
`/home/edo/backup-omgently/EDORP`, branch `app-text/md2hd`):

- Bumped: `app-emulation/mame` 0.289, `app-emulation/hbmame` 0.289.1
  (`_COMMIT=9d31435a4182d0aa6d1cb0891dee5a8022ba2f74`, tag `tag289`; both
  downstream patches still apply, cps2 patch with 1-line offset),
  `app-misc/chatgpt-desktop` 26.810.41047, `app-text/markitdown` 0.1.7
  (dep pins unchanged upstream), `dev-python/pystray` 0.19.4 (0.19.5 has no
  PyPI sdist — stay on pypi eclass with 0.19.4),
  `net-misc/fluxcast` 0.2.2 (portable-fixes patch fully rebased onto the new
  `src/wfd/` package layout; old 0.1.2-r*/0.1.4/0.1.5 ebuilds dropped as
  `RedundantVersion`; upstream forgot to bump its own pyproject version),
  `media-gfx/opencadstudio` 0.9.5 (vendored unpack verified; no Manifest
  needed under thin-manifests).
- Deliberately NOT bumped: `dev-python/magika` (markitdown 0.1.7 still pins
  `magika~=0.6.1`, i.e. `<0.7`; PyPI 1.0.3 is incompatible) and
  `dev-python/mammoth` (markitdown 0.1.7 pins `mammoth~=1.11.0`; shipping
  1.12.1 would make `markitdown[docx]` unsatisfiable — revisit when
  markitdown relaxes the pin).
- Held: `app-misc/unsloth-desktop` 0.1.702_beta (GitHub release published
  2026-08-13 but has zero assets; .deb URL 404s — recheck later),
  `gui-apps/elephant` 2.22.0 (walker 2.17.0 pins `~gui-apps/elephant-2.21.0`
  and a bump needs a new vendor tarball uploaded to the overlay's GitHub
  releases; bump only together with a walker release that supports it).
- `app-emulation/linuxmameui` upstream repo (github.com/linuxmameui) returns
  404; the ebuild is `RESTRICT=fetch` from a local archive, so no public
  version check is possible.
- Everything else was up-to-date at audit time.
- `media-gfx/opencadstudio` and `app-emulation/winboat` were missing from the
  upstream watcher; both were added to `.github/upstream.toml` and
  `upstream-old.json` during this audit (the winboat gap had been failing
  `test_real_config_and_baseline_cover_the_same_entries`).

## Upstream audit and bumps (Sep 2026)

Full audit and reconciliation on 2026-09-03 and 2026-09-04 (working copy at
`/home/edo/backup-omgently/EDORP`, branch `app-text/md2hd`):

- Merged `claude/update-all-packages-3fb25a` (which introduced `pystray` 0.19.5,
  `opencadstudio` 0.9.8, `winboat` 0.9.2, and the `upnpclient` thin manifest).
- Bumped: `app-emulation/hbmame` 0.289.2 (`_COMMIT=a97bb8bb78b07e114cda57c5e44c08fb5b00ec40`;
  both cps1 and cps2 downstream patches still apply cleanly; added tools flag to metadata.xml
  and wrapped excessive line length), `media-video/wolfcut` 0.2.0_alpha21 (GitHub release
  tag `v0.2.0-alpha.21` with deb and notices), `app-misc/chatgpt-desktop` 26.901.20858
  (official APT pool has both amd64 and arm64 debs), `app-misc/unsloth-desktop` 0.1.806_beta
  (new GitHub release with `Unsloth-Desktop-Ubuntu.deb`).
- Added: `app-misc/claude-desktop` 1.40609.1 (Anthropic's official Linux Electron
  deb repackaged to `/opt/claude-desktop`, with `Anthropic` license and
  `edorp-claude-desktop` accept keywords). Duplicate `gui-apps/claude-desktop`
  cleaned up.
- QA fixes: removed `~x86` from `net-misc/fluxcast-0.2.2-r1` keywords (pychromecast lacks x86
  support, avoiding `NonsolvableDepsInStable`), removed redundant `fluxcast-0.2.2.ebuild`, and
  pruned redundant `wiflux` 1.0.5-r1/r2 ebuilds leaving 1.0.5-r3.
- Still not bumped for the same reasons as the August audit:
  `dev-python/magika` 1.0.3 and `dev-python/mammoth` 1.12.1 (markitdown 0.1.7
  pins), `gui-apps/elephant` 2.22.0 (walker 2.17.0 pins 2.21.0).
- `net-misc/fluxcast` 0.2.4 is available on PyPI but left for a separate pass:
  downstream `portable-fixes.patch` fails against 0.2.4 and requires rebase plus
  a UPnP runtime test.
- Upstream baselines in `.github/upstream.toml` and `.github/upstream-old.json`
  synchronized; `.github/tests` passes 4/4.

## Upstream audit and bumps (2026-09-05)

Daily audit on 2026-09-05 (branch `app-text/md2hd`, PR #15):

- QA CI fix: Updated `.github/workflows/overlay-qa.yml` scan_args to
  `--exit GentooCI,-VisibleVcsPkg`. `media-gfx/opencadstudio` intentionally
  pins `EGIT_COMMIT="v${PV}"` as an overlay-specific pattern noted in
  `.github/upstream.toml`. Excluding `VisibleVcsPkg` from fatal exit allows
  overlay-qa to exit 0 while enforcing all standard GentooCI checks.
- Bumped `app-misc/chatgpt-desktop` to `26.901.41600` (updated upstream APT pool;
  refreshed both amd64 and arm64 distfiles in Manifest).
- Bumped `app-misc/claude-desktop` to `1.46388.2` (updated upstream APT pool;
  refreshed both amd64 and arm64 distfiles in Manifest).
- Synced baselines in `.github/upstream-old.json`; `.github/tests` passes 4/4.

## Upstream audit and bumps (2026-09-09)

Daily audit on 2026-09-09 (worktree branched from `app-text/md2hd`):

- Bumped: `app-misc/chatgpt-desktop` 26.901.51231 (both amd64 and arm64 in the
  APT pool), `app-misc/unsloth-desktop` 0.1.807_beta,
  `media-gfx/opencadstudio` 2026.36, `net-misc/fluxcast` 0.2.4.
- OpenCADStudio switched from semver to CalVer at `v2026.36` (Cargo.toml says
  `2026.36.0`, the tag is `v2026.36`, so `EGIT_COMMIT="v${PV}"` still resolves).
  `vercmp` puts 2026.36 above 0.9.8 and below 9999, so the SLOT ordering is
  safe. Re-vendoring 706 crates with `cargo vendor --locked` succeeded, MSRV is
  still 1.92, and the crate license set is byte-identical to 0.9.8's, so the
  `LICENSE+=` block did not change. New deps this cycle are base64, getrandom
  and an `iced_runtime` git pin; `acadrust`/`cadkernel` moved to new revisions.
- FluxCast 0.2.4: the downstream `portable-fixes` patch was finally rebased.
  Only 2 of ~30 hunks failed against 0.2.4 and both were context drift, not
  semantic conflicts: upstream inserted `--wfd-p2p-backend` after
  `--wfd-monitor` (moving the anchor for the downstream `--wfd-latency`
  option), and it wrapped every tray menu label in `_l()` for the new
  `src/i18n` module (moving the anchor for the downstream "Start on login"
  item, which now uses `_l("Start on login")` to match). The regenerated patch
  applies at `--fuzz=0` to both v0.2.4 and current master. Verified: all 11
  patched files byte-compile, `ebuild ... clean install` succeeds, and the
  installed `main.py --help` lists `--wfd-latency {low,balanced,smooth}`.
  NOT verified: any real cast — no UPnP/Miracast runtime test was possible.
- `net-misc/fluxcast-9999` had been left pointing at
  `fluxcast-0.1.5-portable-fixes.patch`, which fails 6 hunks against master
  since the 0.2.x `src/wfd/` restructure; it now uses the 0.2.4 patch, which
  was checked against master. The dead 0.1.5 and superseded 0.2.2 patches were
  removed, which also shrinks the `files/` directory pkgcheck was flagging.
- CI: refreshed the pinned pkgcheck image to 0.10.43,
  `sha256:49910215ab2157ebd84fa0dad593572875f63fd5d278b1ff0d921105e4c11c89`.
  The digest for the previously pinned 0.10.40 resolves to exactly the old pin,
  which confirms the GHCR lookup method.
- NOT bumped: `app-emulation/mameuix` 0.1.8. It moved `tantivy` from the
  crates.io `"0.22"` release to a git revision
  (`quickwit-oss/tantivy` rev `5ca3933`), and the `CRATES` mechanism cannot
  express git dependencies. Bumping needs the ebuild converted to the
  fetch-and-vendor-in-`src_unpack` pattern that `media-gfx/opencadstudio` uses,
  plus a full Rust build test. The 0.1.8 crates.io set is otherwise ready:
  589 registry crates, MSRV still 1.88, and every install path
  (`mameuix.desktop`, `debian/mameuix.1`, `assets/icons/...`) still exists.
- Still not bumped for unchanged reasons: `dev-python/magika` 1.0.3 and
  `dev-python/mammoth` 1.12.1 (markitdown 0.1.7 pins `magika~=0.6.1` and
  `mammoth~=1.11.0`), `gui-apps/elephant` 2.22.0 (walker 2.17.0 still pins
  `~gui-apps/elephant-2.21.0` and walker cut no new release).
- Everything else was up to date; `.github/tests` passes 4/4.

## Upstream audit and bumps (2026-09-16)

Weekly audit on 2026-09-16. PR #16 from the 2026-09-09 audit was still open and
`app-text/md2hd` had not moved, so this branch stacks on
`claude/update-packages-2026-09-09` rather than on md2hd.

- Bumped: `app-misc/chatgpt-desktop` 26.908.70816, `app-misc/claude-desktop`
  1.52386.6, `app-misc/unsloth-desktop` 0.1.808_beta,
  `media-gfx/opencadstudio` 2026.37, `net-misc/fluxcast` 0.2.6, and the pinned
  pkgcheck CI image to 0.10.44
  (`sha256:fa872ad5ae1b549552d6b593fd68e50ff5cbc6ecf1425dc72706b60ab3403b5a`).
- OpenCADStudio 2026.37 adds `src/bin/ocs_launcher.rs`, a macOS document-open
  helper that compiles to an empty `main()` off macOS. `cargo install` installs
  every bin target, so both ebuilds now pass `--bin OpenCADStudio` to
  `cargo_src_install` to keep a do-nothing binary out of /usr/bin. Re-vendoring
  gives 716 crates (up from 706), MSRV is still 1.92, and the implied Gentoo
  license set is unchanged. New deps: a `cadkernel-constraints` git dependency,
  `unicode-bidi`, `fluent-syntax`, and clap's `string` feature.
- FluxCast 0.2.6 needed a real merge rather than a re-anchor. Upstream rewrote
  `_open_portal_session` in `src/wfd/media/portal.py`: `allow_window=True`, a
  widened `source_type` set that now accepts windows, and
  `session.on_closed = _end_session_on_portal_revoke`. The downstream change in
  the same method reuses an already-authorized portal session, so upstream's
  new body was kept verbatim and wrapped in the
  `if self.portal_session is None` guard; `_WFD_LATENCY_PROFILES` moved above
  upstream's new module-level helper. The patch applies at `--fuzz=0` to both
  v0.2.6 and master. Still no cast/UPnP runtime test possible here.
- Unsloth Desktop's Ubuntu deb roughly halved in size at 0.1.808_beta
  (47 MB -> 24 MB) but the unpacked layout is unchanged, so the ebuild needed
  no edits beyond the version.
- `app-emulation/mameuix` bumped to 0.1.8. 0.1.8 moved `tantivy` to a git
  revision (`quickwit-oss/tantivy` rev `5ca3933`), which plain `CRATES` cannot
  express. The answer was cargo.eclass's `GIT_CRATES`, NOT the vendor-tarball
  pattern `gui-apps/elephant` uses: `GIT_CRATES` fetches the repo as an
  ordinary GitHub archive, so all nine tantivy workspace crates share one
  4.2 MB distfile and nothing has to be hosted. A 64 MB vendor tarball had
  been prepared before `GIT_CRATES` was found; it was not needed and not
  uploaded.
- Two things that only a real `ebuild ... install` caught, worth remembering
  for the next `GIT_CRATES` conversion:
  - `--locked` is incompatible with `GIT_CRATES`. The eclass wires the git
    crates in through a `[patch.'<repo uri>']` section, which is a resolution
    change, so cargo must rewrite `Cargo.lock` and `cargo build --locked`
    dies. Drop `--locked` from `cargo_src_configure`; the generated config
    sets `net.offline`, so the rewrite is still hermetic, and
    `cargo_src_install` adds `--frozen` once src_compile has settled the
    lockfile. `app-editors/zed` is the only ::gentoo `GIT_CRATES` consumer and
    it defines no `src_configure` at all, which is the same convention.
  - The ebuild never declared `QA_PRESTRIPPED` even though upstream's release
    profile has set `strip = true` since 0.1.7, so every build emitted a
    pre-stripped QA notice. Added.
- Still blocked for unchanged reasons: `dev-python/magika` 1.0.3 and
  `dev-python/mammoth` 1.12.2 (markitdown 0.1.7 still pins `magika~=0.6.1` and
  `mammoth~=1.11.0`), `gui-apps/elephant` 2.22.0 (walker 2.17.0 still pins
  `~gui-apps/elephant-2.21.0` and cut no new release).
- pkgcheck exits 0 on both this branch and its baseline with the CI's own
  `--exit GentooCI,-VisibleVcsPkg`; the only finding differences are the
  fluxcast patch filename and the opencadstudio version string.
  `.github/tests` passes 4/4.

## Upstream audit and bumps (2026-09-19)

Audit on 2026-09-19. `app-text/md2hd` (PR #15) and
`claude/update-packages-2026-09-16` had diverged: md2hd carried the plexo
addition, the 09-16 line carried the 09-09 and 09-16 audits. This branch
merges the 09-16 line into md2hd first so the audit runs against the union;
the only conflict was `net-misc/fluxcast` in `.github/upstream-old.json`
(0.2.2 vs 0.2.6), resolved to the packaged 0.2.6 while keeping plexo.

- Bumped: `app-misc/chatgpt-desktop` 26.915.31945, `app-misc/claude-desktop`
  2.2553.1, `app-misc/unsloth-desktop` 0.1.811_beta, and `net-misc/plexo`
  1.0.0_rc7.
- Claude Desktop moved to a 2.x series. Both APT indexes report 2.2553.1 and
  the bundle layout is unchanged; every NEEDED entry of the Electron binary
  is still covered by RDEPEND. Note that `dpkg-deb` is absent on this host,
  so the `.deb` Depends field cannot be read here -- use `scanelf -qn` on the
  staged binary instead, which is what the dependency check was based on.
- Plexo rc.7 is the interesting one. The existing `verify-resources.py`
  refused the bump because rc.7 added the `koffi` native addon and the ARM64
  `.deb` ships only `build/koffi/linux_arm64/koffi.node`, which cannot run on
  amd64 Electron. Upstream also started publishing native Linux amd64 builds
  at rc.7, so the ebuild now installs the upstream `amd64` `.deb` as shipped
  (it bundles the same Electron 39.8.10 the lockfile pins and carries
  `linux_x64/koffi.node`). The separate 113 MB Electron distfile is gone.
  `verify-resources.py` now checks the lockfile versions, the ASAR package
  identity, that the runtime is x86-64, that every `linux_x64` addon is
  x86-64, and that no addon family lacks a `linux_x64` build. Upstream names
  its notices `LICENSE.electron.txt`, not `LICENSE`.
- `dev-python/magika` 1.0.3 and `dev-python/mammoth` 1.12.2 are no longer
  deferred. MarkItDown 0.1.7 still pins `magika~=0.6.1` and `mammoth~=1.11.0`,
  so both were ADDED ALONGSIDE the old ebuilds rather than replacing them,
  which is what the watcher notes ("retain the old ebuild if needed") call
  for. markitdown's `<magika-0.7` and `<mammoth-1.12` bounds keep resolving to
  0.6.3 and 1.11.0. magika 1.0 drops NumPy and python-dotenv and needs
  onnxruntime >=1.24.1 for python3_14; GURU has 1.28.0/1.29.0, so the whole
  PYTHON_COMPAT range stays satisfiable.
- `sys-firmware/ds5dongle` was a phantom detection, not a real update. Its
  watcher entry set both `prefix = "v"` and a `from_pattern` that expects the
  leading `v`; the prefix strip ran first, so the `-hotfix` suffix survived
  and the dashboard reported `0.7.2-hotfix` against a packaged `0.7.2`
  forever. The ebuild already packages that exact tag via
  `MY_PV="${PV}-hotfix"`. Dropping `prefix` lets `from_pattern` remove both.
- STILL BLOCKED: `gui-apps/elephant` 2.22.0. This is not a Walker-pairing
  problem as previously recorded -- elephant v2.22.0 was published one minute
  before walker v2.17.0 and their changelogs pair up feature for feature
  (aptpackages provider, Proton Pass actions, pinned-clipboard handling), so
  2.22.0 IS walker 2.17.0's backend and the overlay's `~elephant-2.21.0` pin
  is stale. The real blocker is distribution: elephant's SRC_URI pulls a Go
  vendor tarball from a release on `firesand/edorp-overlay`, and only
  `elephant-vendor-2.21.0` exists. A deterministic
  `elephant-2.22.0-vendor.tar.xz` was generated but NOT uploaded, since
  publishing a release asset is the user's call. Bumping elephant also needs a
  walker revbump to move the pin to `~gui-apps/elephant-2.22.0`.
- Elephant was UNBLOCKED later the same session: the user uploaded the
  generated tarball as `elephant-vendor-2.22.0`, and its Manifest hashes match
  the locally generated file byte for byte. `gui-apps/elephant` 2.22.0 is a
  straight version copy of the 2.21.0 ebuild -- 2.22.0 adds the `aptpackages`
  and `protonpass` providers, but neither gets a USE flag: `aptpackages` is
  Debian-specific (like the already-omitted `archlinuxpkgs`/`dnfpackages`) and
  `protonpass` needs `pass-cli`, which is packaged in neither Gentoo nor GURU.
  `assets/elephant.service` is unchanged between the two versions (the
  changelog's "systemd user service" change was in upstream's Nix packaging).
  `gui-apps/walker` is revbumped to `-r1` to move its pin to
  `~gui-apps/elephant-2.22.0`; `${P}` carries no revision, so the FILESDIR
  patch path still resolves.
- Tests: `.github/tests` passes 4/4; `pkgcheck scan --exit
  GentooCI,-VisibleVcsPkg` exits 0 and reports no finding against any version
  changed here (the repo-wide findings, including walker's
  `MissingUseDepDefault` on `protobuf[protoc]`, are pre-existing). Each bumped
  package was staged through a real `ebuild` install phase.
- NOTE for this host: `dobin` fails as non-root with "cannot change ownership
  ... Operation not permitted", so elephant's install phase cannot complete
  here at ANY version (2.21.0 fails identically). Compile is the meaningful
  local check for it; the install phase needs a root/portage-sandboxed run.

## Comfy Desktop and upstream audit (2026-10-03)

Branch `claude/comfy-desktop-and-updates-2026-10-03`, based on `main` after
PRs #15 and #17 merged. Work is uncommitted on purpose; nothing is pushed.

- Added `app-misc/comfy-desktop` 1.1.5, Comfy Org's official ComfyUI desktop
  app (comfy.org/download). Linux is distributed only through ToDesktop, not
  GitHub release assets: `download.comfy.org/linux/deb/x64` redirects to the
  newest build and changes in place, so the ebuild pins ToDesktop's immutable
  `comfyui-desktop-2-<ver>-build-<id>-amd64.deb`. The build id changes every
  release (`BUILD_ID` in the ebuild); `latest-linux.yml` next to the files lists
  the current id plus a sha512 per artifact, which matched the downloaded deb.
  The watcher reads that same feed.
  - The old `Comfy-Org/desktop` repo is archived (GPL-3.0, "superseded by
    Comfy-Org/Comfy-Desktop"); the new one is dual AGPL-3.0-or-later /
    commercial, so `LICENSE` starts with `AGPL-3+` and needs no
    `package.license` entry. Its README still says "Windows / macOS" in a badge
    but ships `.deb` and `.AppImage` for Linux.
  - Installed to `/opt/comfy-desktop` instead of upstream's `/opt/Comfy Desktop`
    (the space is awkward and no runtime code refers to it: the only hits in
    app.asar are a unit-test fixture, upstream's after-install script and the
    AppArmor profile). Launcher stays `comfyui-desktop-2`.
  - Dropped from the deb: the arm/arm64/ia32/mac `7za` helpers, the AppArmor
    profile, and the postinst's apt-repository setup. The desktop file's
    `unshare` shell wrapper is replaced by a plain `Exec` because chrome-sandbox
    is installed setuid like plexo and claude-desktop.
  - The app disables its own updater outside an AppImage ("skipping autoUpdater
    initialization because application is not in AppImage" on stderr), so
    updates come from bumping the ebuild. The ComfyUI environments it creates
    (about 5 GB) live in `~/ComfyUI-Installs` and are not tracked by Portage.
  - Smoke-tested from the staged image with an isolated `HOME`: the window
    renders on Wayland (onboarding screen), the bundled Python 3.13 imports
    ssl/sqlite3/pygit2 from the relocated path. One benign QA notice remains:
    `libpython3.so` has a NEEDED of `$ORIGIN/../lib/libpython3.13.so.1.0` that
    Portage's soname resolver cannot follow (it resolves at runtime).
- Bumped: `app-misc/chatgpt-desktop` 26.930.31428, `app-misc/claude-desktop`
  2.9939.4 (both vendors publish amd64 and arm64 debs; the amd64 and arm64
  sha256 values matched their APT indexes), `app-misc/unsloth-desktop` 0.1.902_beta (numbering jumped
  0.1.815 -> 0.1.900 -> 0.1.902, still sorts newer), `net-misc/plexo` 1.0.0_rc11,
  `dev-python/mammoth` 1.13.0, `net-misc/fluxcast` 0.2.8,
  `media-video/wolfcut` 0.2.5, `media-gfx/opencadstudio` 2026.39 and
  `app-emulation/hbmame` 0.289.3. Layouts of the three prebuilt desktop apps
  are unchanged and every NEEDED soname is still covered by RDEPEND.
  - ChatGPT republished DURING the session: the first fetch was 26.930.21537,
    and 26.930.31428 (new build number, same date) appeared in the pool for
    both architectures a few hours later. Re-run the version check just before
    finishing an audit, not only at the start. The ebuild strips non-matching
    `prebuilds` (musl/Android .so files), so scanning a raw unpacked deb shows
    extra NEEDED entries that the installed tree does not have.
  - Plexo rc.11 moved from Electron 39.8.10 to 44.4.4. `ELECTRON_PV` has to
    follow the upstream `package-lock.json`; `verify-resources.py` refuses the
    install otherwise, which is how a stale pin shows up.
  - Mammoth: 1.12.2 was REPLACED by 1.13.0 (nothing pinned 1.12.x); 1.11.0
    stays for MarkItDown's `<1.12` pin. 1.13.0 fixes markdown-writer HTML
    escaping. The ebuild's smoke assertion passes in a venv.
  - FluxCast 0.2.7 and 0.2.8 carry security fixes (RTSP session hijack and
    unbounded-message DoS, DLNA stream server bound to every interface). The
    portable-fixes patch was regenerated against 0.2.8 (same 33 hunks, no
    offsets, now `fluxcast-0.2.8-portable-fixes.patch`) and still applies to
    upstream `main`, so `fluxcast-9999` points at it too. Upstream's suite
    passes 266/266 unpatched; with the patch `AspectRatioTest.
    test_generated_pipelines_never_stretch` fails IDENTICALLY at 0.2.6 and
    0.2.8: the test pins `tx_interface = "lo"` while the patch's TX-traffic
    probe reads real counters with `sleep` mocked. A test artifact, not a
    regression. About-window Tk needs `dev-lang/python[tk]`, undeclared since
    before this bump.
  - Concat 0.2.5 keeps the identical file list; the bundled FFmpeg went from
    .102 to .103 with unchanged sonames, so the `0/60.62.62` subslot pin holds.
    It launches and picks the RTX 4090 via Vulkan.
  - OpenCADStudio 2026.39 moved its codec/kernel dependencies to new git repos
    (`opencadcodec`, `opencadkernel`, `opencadgraph`). A full build and install
    works (about 6 minutes) and every crate licence is already in `LICENSE`.
  - HBMAME 0.289.3 pins `Files for 289.3` (`e7d66f9f...`); all three downstream
    patches still apply. Full build, install and `-validate` pass, 9732
    machines. Note HBMAME has no `pacman` (only hacks such as `puckman` clones).
- Elephant 2.22.1 and Walker 2.17.1 are ADDED ALONGSIDE 2.22.0 and 2.17.0-r1,
  not replacing them, because two things needed the user:
  1. `elephant-2.22.1` fetches `elephant-vendor-2.22.1/elephant-2.22.1-vendor.tar.xz`
     from a `firesand/edorp-overlay` release. The file was generated here
     (sha256 `702ce871...bb3`, hashes in the Manifest) and the USER published it
     as release `elephant-vendor-2.22.1` later the same day, since publishing a
     release asset is their call. Verified end to end afterwards: a portage
     `fetch` of the ebuild downloaded it from the release URL and passed the
     Manifest check, and the sha256 is identical to the generated file.
  2. Elephant 2.22.1's `go.mod` says `go 1.27.1`; Gentoo's `dev-lang/go-1.27.1`
     is `~amd64`, and the host has 1.26.7. The first version of the ebuild
     required `>=dev-lang/go-1.27.1`; the user accepted that keyword and their
     next `emerge -uDN @world` wanted to upgrade Go AND rebuild ten Go packages
     (docker, docker-cli, containerd, runc, go-md2man, kitty, tailscale,
     github-cli, fzf, gocryptfs). A dry run of `emerge -pv gui-apps/walker` had
     not shown that fan-out. So the ebuild now relaxes the directive instead
     (`src_prepare` seds `go 1.27.1` to `go 1.26.0`, behind a `grep` guard that
     dies if go.mod ever says something else) and requires `>=dev-lang/go-1.26.0`.
     vendor/modules.txt tops out at `go 1.26.0`, so that is the true floor.
     Verified by a full `ebuild` run against the system Go 1.26.7 (unpack,
     prepare, compile, test, install: no failures, no QA notices); a hand build
     of the main binary and all 25 plugins plus `go test` agreed. This is a
     deviation from upstream's toolchain, so re-check it on every bump.
  Elephant 2.22.1 was also built and tested with Go 1.27.1 using a checksum-
  verified toolchain fetched into scratch (main binary, eight provider
  plugins, `go test ./...`). Walker 2.17.1 adds one crate, `niri-ipc`
  26.4.0 (GPL-3.0-or-later, so `GPL-3+` joins `LICENSE`), and compiles and runs
  (`walker --version` -> 2.17.1). Its compile needs `gui-libs/gtk4-layer-shell`,
  which this host does not have installed, so the compile was finished by
  staging that library into `.portage-tmp` and pointing pkg-config at it.
  Provider directories and `assets/elephant.service` are unchanged in Elephant.
  Vendor tarball recipe (reproduces the uploaded 2.22.0 asset byte for byte):
  `go mod vendor` in the extracted source, then
  `tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -cf - elephant-$PV/vendor | xz -9e`.
  Both the vendor asset and the Go requirement are now sorted, so
  `elephant-2.21.0`, `elephant-2.22.0` and `walker-2.17.0-r1` can be dropped.
- NOT bumped: `ci/pkgcheck-image` (0.10.44 -> 0.10.46). It is the digest pinned in
  `.github/workflows/overlay-qa.yml`, not a package, and the watcher marks it
  `manual`: a new digest has to be resolved and verified against GHCR first.
- Also still outside main: `codex/grok-bot-ebuild` carries three unmerged Codex
  packages (`games-util/dlss-updater` 5.0.3, `media-gfx/photon-studio` 0.1.21,
  `app-misc/grok-bot` 0.59.1). They were not audited here.
- Checks: `pkgcheck scan --exit GentooCI,-VisibleVcsPkg` exits 0 over every
  touched package (the only findings are pre-existing musl/glibc and
  `PythonCompatUpdate` hits, the expected `RedundantVersion` for the versions
  deliberately kept side by side, and the fluxcast patch being over 20 KiB as it
  already was); `.github/tests` passes 6/6.
- Host tricks that made this possible are recorded in the memory notes and in
  one line here: `PORTAGE_INST_UID=$(id -u) PORTAGE_INST_GID=$(id -g)` lets
  `dobin` ebuilds finish their install phase as a normal user, which retires
  the old "dobin cannot be tested here" caveat.

## Codex package bumps (2026-10-03)

`games-util/dlss-updater`, `media-gfx/photon-studio` and `app-misc/grok-bot` came
from the unmerged `codex/*` branches (PR #21, stacked on PR #20 because both
touch README, upstream.toml and upstream-old.json). All three were behind
upstream and are bumped on that branch: dlss-updater 5.0.3 -> 5.1.0,
photon-studio 0.1.21 -> 0.1.38, grok-bot 0.59.1 -> 0.66.0. The packaging
checks that mattered, and how to repeat them:

- Flatpak commit pins (dlss-updater, photon-studio): import the bundle into a
  private OSTree repo (`ostree --repo=R init --mode=archive-z2`, then
  `static-delta apply-offline <bundle>`); the commit id is the file name of the
  single `R/objects/xx/*.commit`. Prove the method first by re-deriving the
  CURRENT pin from the previous bundle in distfiles; it reproduced both.
- dlss-updater: the V5.1.0 TAG LAGS THE RELEASE BINARY. Its pyproject.toml still
  pins Flet 1.0.0 and says 5.0.3, but the shipped PyInstaller binary bundles
  Flet and flet_desktop 1.0.2 (the release notes say so too) and reports 5.1.0.
  The Flet desktop client archive has to match the binary exactly, so FLET_PV is
  1.0.2. To read it from the binary: take the PyInstaller CArchive (cookie
  `MEI\x0c\x0b\x0a\x0b\x0e`, an 88-byte record at the end of the file that points
  at the TOC), find the
  `z` entry (PYZ), `marshal.loads` its table of contents and the module
  `flet.version`, and read the version constants. Use the same Python minor as
  the binary (3.14 here). `strings` finds nothing because the names are in the
  PYZ.
- photon-studio: the Flatpak grew from 268 MB to 727 MB because `app.asar` now
  bundles SAM 2.1 Hiera-Tiny, DETR ResNet-50 panoptic (sky selection) and Depth
  Anything V2 Small beside the withoutBG weights. All three are Apache-2.0 with
  LICENSE and NOTICE files under `/dist/models`, so they need no new `LICENSE`
  entry. New native code is what changed `LICENSE`: libheif 1.20.2 and libde265
  1.0.16 (LGPL-3, sources shipped in `app.asar.unpacked/build/native/linux-x64/
  heif-licenses`) and an IJG JPEG README in the RAW decoder, so `LGPL-3+` and
  `IJG` were added (both are in @FREE). libjxl, brotli, highway and skcms are
  BSD/MIT/Apache. The DINOv3 text shipped by the ebuild is byte-identical to the
  bundle's. On every bump list `/dist/models` and the `*-licenses` directories.
  `app.asar` also carries an arm64 `@napi-rs/canvas` module that cannot be
  stripped without unpacking the archive.
- glibc floors: `photon_raw` already needed glibc 2.38 in 0.1.21 (and 0.1.38 adds
  `photon_jxl` at 2.38), so the ebuild's `>=glibc-2.34` was understated; it is
  corrected to 2.38. dlss-updater's Flet client needs 2.34 (matches) and
  grok-bot's `cursor_proclist.node` needs 2.38 (matches).
- grok-bot: the release feed (`api2.cursor.sh/updates/api/download/stable/
  linux-<arch>/sand`) gives the immutable build id but no checksums. The deb's
  postinst registers an APT repo at `https://downloads.cursor.com/aptrepo`
  (suite `grok-bot`), whose `Packages` index carries SHA256 for both
  architectures; both 0.66.0 debs matched it.
- Layouts of all three are unchanged, every NEEDED soname is still covered by
  RDEPEND, `pkgcheck` is clean, each install phase completes without QA notices
  and each app starts under an isolated HOME.

## Upstream audit (2026-10-07)

Branch `claude/upstream-updates-2026-10-07`, based on `main` at 5856df5 (PR #22).
The dashboard issue (#10) listed eight updates on 2026-10-06; a fresh local
`nvchecker` run (the locked `nvchecker[pypi]==2.20` in a scratch venv, same
`upstream.toml` and a `[keys]` file holding `gh auth token`) found ten, so the
issue lags by a day: rerun it locally before starting.

- Bumped: `app-misc/chatgpt-desktop` 26.930.61225, `app-misc/claude-desktop`
  2.19675.1, `app-misc/comfy-desktop` 1.1.6 (build id `261003uci82pdkd`),
  `app-misc/grok-bot` 0.68.1 (build `33103062f950...`), `app-misc/unsloth-desktop`
  0.1.903_beta, `media-gfx/opencadstudio` 2026.40.1, `media-gfx/photon-studio`
  0.1.43 (OSTree commit `b60ad641adae...`), `media-video/wolfcut` 0.2.6,
  `net-misc/plexo` 1.0.0_rc13, and the CI pkgcheck image to 0.10.47
  (`sha256:8e5dd79caae64ad0914650e20326592930fbb1d2b91e656597ff59a8c42ee901`,
  resolved from GHCR with an anonymous pull token; the 0.10.44 tag resolved to
  the digest the workflow already pinned, which proves the method, and the
  config blob's `org.opencontainers.image.version` label says 0.10.47).
- Every distfile was downloaded into scratch first and checked against upstream
  before `DISTDIR=<scratch> ebuild ... manifest`: APT `Packages` SHA256 for
  ChatGPT and Claude (both architectures), the sha512 in ToDesktop's
  `latest-linux.yml` for Comfy, GitHub release asset digests for Unsloth, Plexo
  and Concat (plus Concat's `SHA256SUMS`). Grok Bot's APT index STILL LISTED
  0.66.0, so its 0.68.1 debs rest on the immutable build URL alone; recheck the
  index on the next bump.
- Claude Desktop 2.19675.1: `@ant/claude-native/claude-native-binding.node`
  now links `libpipewire-0.3.so.0` (ashpd + pipewire crates: Wayland
  screen-sharing/remote-desktop portal for computer use) and calls
  `pidfd_spawnp`/`pidfd_getpid`, so its floor moved from glibc 2.34 to 2.39.
  The deb's Depends gained `libpipewire-0.3-0` accordingly. RDEPEND adds
  `media-video/pipewire` and `elibc_glibc? ( >=sys-libs/glibc-2.39 )`;
  `media-libs/libpulse` (dlopen'ed `libpulse-simple`) is an optfeature. The
  file list otherwise only changed in hashed `ion-dist` assets and locales.
- Plexo rc.13 added a torrent engine (webtorrent) whose node-gyp-build addons
  (`bufferutil`, `utf-8-validate`, `utp-native`, `fs-native-extensions`) ship
  `prebuilds/<platform>-<arch>` for every target plus musl and Bare-runtime
  `.bare` files. The old `verify-resources.py` refused the bundle ("no
  linux_x64 build") because it only knew Koffi's `linux_x64` naming; it now
  accepts `linux-x64` too and ignores musl variants. `src_prepare` prunes the
  foreign prebuilds. Electron stays 44.4.4. All new addons are MIT/Apache-2.0,
  already in LICENSE.
- Photon 0.1.43 (828 MB) adds the LaMa big-lama inpainting model (Apache-2.0,
  LICENSE/NOTICE under `/dist/models`, used by Remove and Content-Aware Fill)
  and an OpenEXR decoder (BSD-3) with libjxl/brotli/highway/skcms notices now
  also under `raw-licenses`; no new LICENSE entry. `photon_raw` moved to glibc
  2.39 (the `build/cli/linux-x64/photon` CLI already needed 2.39 in 0.1.38), so
  the floor is 2.39. The DINOv3 text is still byte-identical. The desktop file
  gained a deprecated `X-KDE-RunOnDiscreteGpu` key that failed
  `desktop-file-validate`; the ebuild's sed now drops it. Electron 44.5.1 as
  before.
- Concat: the GitHub repo was RENAMED `jub0t/Concat` -> `jub0t/concat`, so the
  tag archive unpacks to `concat-0.2.6/` and the old `dodoc Concat-${PV}/...`
  would die. HOMEPAGE, SRC_URI, metadata.xml, README and `upstream.toml` follow
  the new name (old URLs still redirect). The deb's file list is identical,
  FFmpeg stays at .103 with unchanged sonames (`0/60.62.62` pin holds), glibc
  2.35, THIRD_PARTY_NOTICES unchanged.
- OpenCADStudio 2026.40.1 is a fix release on 2026.40 (new `build.rs` version
  scheme `YYYY.WW.N`). Git deps moved (codec fe69506, kernel ae28f66, graph
  892f942); the crates.io set is unchanged, MSRV 1.92. Full build and install
  (3.5 min) works, `--version` reports 2026.40.1 at the tag's commit 7d5ee916.
- ChatGPT, Comfy, Grok Bot and Unsloth: file lists identical to the previous
  versions, NEEDED sets unchanged, glibc floors unchanged (Grok's
  `cursor_proclist.node` still 2.38). Electron 40.4.1 (Comfy), 42.1.0 (Grok).
- Checks: `.github/tests` 6/6; `pkgcheck scan --exit GentooCI,-VisibleVcsPkg`
  with the CI repos.conf layout exits 0 with no finding on any bumped version;
  every bumped package passed a real `ebuild ... install` (only the known
  benign Comfy `$ORIGIN` soname notice remains); every staged ELF resolves its
  sonames on this host (remaining "unresolved" entries are rpath siblings:
  pygit2.libs, sharp-libvips, Tcl, and the Qt shims that only load with Qt5).
  Each staged app was launched from its image directory under an isolated
  HOME (Electron ones with `--no-sandbox`, since the staged chrome-sandbox is
  not setuid root): all nine come up with their normal process trees. Concat
  0.2.6 aborted ONCE with a wgpu "Parent device is lost" panic while three
  Electron apps were starting their GPU processes at the same time; alone it
  starts fine on the RTX 4090, as does 0.2.5, so it is a test-concurrency
  artifact, not a regression. Launch GPU apps one at a time when smoke-testing.
  A piped `pkgcheck ... | grep` reported exit 139 although the scan was
  complete; the unpiped run exits 0 with identical findings, so judge the CI
  gate from an unpiped run.

## Upstream audit (2026-10-10)

Ten packages pending, all ten bumped. Branch
`claude/upstream-updates-2026-10-10` off main at bbe80ef (PR #24 / shadPS4
had landed after the 2026-10-07 audit). The watcher was reproduced locally
with the nvchecker venv recipe; `nvcmp --newer` is empty afterwards.

HOST PROBLEM FOUND FIRST, unrelated to any bump: `/etc/portage/make.conf`
(modified 2026-10-10 17:54) has a line-continuation backslash followed by
TRAILING WHITESPACE on lines 9, 10, 12 and 13 of the COMMON_FLAGS block. A
backslash is only a continuation when it ends the line, so a literal `\`
ends up inside COMMON_FLAGS, and line 29 feeds COMMON_FLAGS into LDFLAGS.
Every link then fails with `ld: cannot find \: No such file or directory`.
Proved with a two-line C file: linking with the host LDFLAGS verbatim fails,
and succeeds with the backslashes stripped. Build-info from the 2026-10-07
opencadstudio build (same -march=alderlake) has clean flags, so this is new.
Local verification in this session used
`CFLAGS=$(portageq envvar CFLAGS | tr -d '\\' | tr -s ' ')` and the same for
LDFLAGS. The real fix is the user's: delete the trailing spaces after those
four backslashes.

- Mechanical: `app-misc/chatgpt-desktop` 26.1007.21434 (both arch indexes
  agree), `app-misc/unsloth-desktop` 0.1.905_beta (portage vercmp confirms it
  sorts above 0.1.903_beta).
- `app-misc/claude-desktop` 2.31226.1 LOWERED its glibc floor. The addon
  still references pidfd_spawnp but as an UNTAGGED weak symbol
  (`w D *UND*`) where 2.19675.1 had `w DF *UND* (GLIBC_2.39)`. Only a
  version-tagged reference lands in DT_VERNEED, so the bundle maximum is now
  GLIBC_2.34 and the ebuild floor moved 2.39 -> 2.34. Always compare the OLD
  binary's symbol line, not just the new one's max version.
- `gui-apps/walker` 2.17.2 updated its GTK4 bindings (gdk4 0.9.6 -> 0.11.5,
  CRATES 265 -> 274). The CRATES method was validated by regenerating
  2.17.1's list and diffing against the committed one (exact match) BEFORE
  trusting the new list. Dependency floors were re-derived from the crates'
  own `[package.metadata.system-deps]`: walker still enables gtk4 v4_12 and
  gtk4-layer-shell-sys 0.6.1 still wants only `>= 1`, so no ebuild dep
  change. Elephant was deliberately NOT bumped: no elephant release pairs
  with 2.17.2 (2.22.1 is still newest and predates 2.17.1 by 11 minutes).
  `gui-libs/gtk4-layer-shell` is NOT installed here, so the build stops in
  that crate's pkg-config probe at ~240/342 units; everything before it
  builds. Note the walker/elephant build-info dirs under `.portage-tmp` are
  from ANOTHER machine (-march=znver4), so walker was never built on this
  host.
- `net-misc/fluxcast` 0.2.9 needed a real three-way merge, not a re-anchor.
  Upstream ADOPTED the downstream `always-copy=true` fix (its issue #147),
  so that hunk was dropped as redundant; upstream added a
  `not config.bitrate_explicit` guard around the LG cap, which was kept with
  the downstream resolution-aware body; and upstream rewrote the wants_720
  line next to wants_1200, so upstream's version was kept and only the
  downstream 16:10 aspect test reapplied.
- `net-misc/plexo` 1.0.0_rc14 keeps Electron 44.4.4, but rc.14 DROPPED
  koffi's linux_arm64 and ADDED win32_x64 + win32_arm64 DLLs with .lib/.exp
  import libraries. The old prune only removed linux_arm64, so ~3 MB of
  Windows artefacts would have shipped. The prune is now
  `find ... -mindepth 1 -maxdepth 1 -type d ! -name linux_x64 -exec rm -r`,
  matching the prebuilds prune. Note objdump reports NO architecture for PE
  files, so an arch check that greps for "i386:x86-64" flags them as empty,
  not as foreign.
- `games-util/dlss-updater` 5.1.1: new Flatpak OSTree commit cbf4dd74...;
  FLET_PV stays 1.0.2 (read from flet.version in the PYZ, which also carries
  Flutter 3.44.8). The CArchive TOC is PACKED BINARY entries
  (`!IIII` + cflag + typcd + name, structlen-prefixed), NOT marshalled - only
  the PYZ's own TOC is marshalled. Working parser saved as the recipe below.
- `games-emulation/shadps4-qtlauncher-bin` 0_p20261010091252 is a FIX, not
  just a bump: upstream DELETED the 2026-10-05 release, so the packaged
  asset 404s. PV comes from the commit timestamp (09:12:52Z), while the
  watcher baseline is the publication time (09:19:57Z) - they differ, and
  upstream-old.json takes the publication time. The deleted asset was not in
  DISTDIR either, so no old-vs-new library comparison was possible.
- `media-gfx/photon-studio` 0.1.47: new OSTree commit 1e6eb562...; models,
  the 28 native licence files and the glibc floors (raw 2.39, jxl 2.38, cli
  2.39) are all unchanged, the X-KDE-RunOnDiscreteGpu strip is still needed,
  and the only real change is MimeType gaining image/x-exr.
- `ci/pkgcheck-image` 0.10.48 (sha256:732a539c...), verified by resolving the
  currently pinned 0.10.47 tag to the digest already in the workflow. The
  locally installed pkgcheck is also 0.10.48, so local gate runs match CI.
- Gates: `.github/tests` 4/4, `pkgcheck scan --exit GentooCI,-VisibleVcsPkg`
  exit 0, `nvcmp --newer` empty.

### PyInstaller PYZ reader (works, 2026-10-10)

Cookie magic `MEI\014\013\012\013\016`, last 88 bytes of the package:
`!8sIIII64s` gives pkglen/tocpos/toclen/pyvers; package start is
`cookie + 88 - pkglen`. CArchive TOC entries are packed: `!I` structlen, then
`!III` pos/len/ulen, 1 byte cflag, 1 byte typecode, then the NUL-padded name
up to structlen. The `z` entry is the PYZ; inside it, magic `PYZ\0`, then the
TOC offset as `!I` at offset 8, and `marshal.loads` at that offset gives
`{module: (type, pos, len)}` with zlib-compressed marshalled code objects.

## Goverlay + PasCube addition (2026-10-20)

- `games-util/goverlay` 1.9.4: built from source (`lazbuild` Qt6 + `fpc`),
  replacing GURU's 1.2 (which predates the integrated `pascube` Vulkan/CPU
  benchmark and `bgmod` wrapper).
- Prebuilt `pascube_src/pasvulkan/src/lzma_c/*.o` objects are deleted in
  `src_prepare` and `lzmadec_linux_x86_64.o` is rebuilt from `LzmaDec.c` with
  `filter-lto` (`fpc` links via `ld` directly without the GCC LTO plugin).
- `1.9.4`'s `Makefile` omitted `data/*.png` from `install` (fixed upstream on
  `main` right after tagging `1.9.4`); backported in `src_prepare`.
- `lazbuild` runs with `-j1` and an isolated `--primary-config-path` plus an
  FPC wrapper (`-gw2 -Xs-` + `raw-ldflags`) so concurrent LCL builds do not
  race and Portage strips/splits debug info cleanly. `src_test` runs the 50
  offline unit tests in `test-logic`.

## Upstream audit (2026-10-23)

Twelve packages pending. Split into two stacked PRs; this entry covers the
first nine. Branch `claude/upstream-updates-2026-10-23` is based on
`add-goverlay-1.9.4` (PR #27, the user's own green goverlay PR) rather than
main, so goverlay is inherited instead of duplicated.

FOUND FIRST: an uncommitted 2026-10-13 audit sitting in the live checkout on
branch `upstream-updates-2026-10-13` (0 unique commits, but 20 dirty files).
It was WIP-committed as 0ded40e before anything else, per the standing lesson
that "0 unique commits" never means disposable. Its memory.md entry documents
real verification (builds, old-vs-new comparisons), and
/var/log/portage confirms build phases ran on 10-13 — so it was verified, just
uncommitted. BUT by 10-23 five of its six bumps were already superseded
upstream (grok-bot 0.70.2->0.75.2, unsloth 0.1.906->0.1.909,
shadps4-qtlauncher 20261012->20261018, opencadstudio 2026.41->2026.42,
photon-studio 0.1.52->0.1.59). Only two things were carried forward: plexo
rc.15 (still newest) and the plexo watcher note. Every stale package was
re-bumped from MAIN's version instead of from the WIP, so the WIP's deletions
did not leak in.

- `app-text/markitdown` 0.1.9 RESOLVED a long-standing carry-over. It widened
  `magika~=0.6.1` to `<2,>=0.6.1` and RAISED `mammoth~=1.11.0` to
  `<2,>=1.12.2`. So mammoth 1.11.0 can no longer satisfy any consumer and was
  dropped (markitdown is its only consumer here and neither master packages
  it); magika 0.6.3 was KEPT because <2 accepts it and it is the installed
  version. Both watcher notes were rewritten.
- `media-video/wolfcut` 0.2.8 hit the documented rename trap for real.
  Upstream has now renamed TWICE (Concat -> concat -> Concat), so the tag
  archive unpacks to `Concat-0.2.8/` again and the 0.2.6 ebuild's
  `dodoc concat-${PV}/...` would have died. Fixed by pinning the canonical
  name and holding the unpacked dir in MY_S. Also: LICENSE-EXCEPTIONS.md is
  gone, and the bundled font set grew from 1 to 37 faces (35 OFL-1.1, 2
  Apache-2.0 — both already in LICENSE=), now all installed under fonts/.
  Bundled libs went 8 -> 25 families, adding whisper.cpp and GGML (MIT), with
  nothing removed; compare deb-to-deb, since comparing a deb against an
  INSTALLED image falsely shows the libav* as removed when system-ffmpeg
  stripped them. The FFmpeg subslot pin 0/60.62.62 still matches exactly.
- Checksum cross-checks that worked and are worth repeating: wolfcut's deb
  against upstream's own SHA256SUMS asset; comfy-desktop's deb against the
  sha512+size in todesktop's latest-linux.yml (its BUILD_ID also comes from
  that feed's .deb entry: 26102263fz4azlz); grok-bot's two debs against the
  SHA256s in the cursor apt index, which had caught up this time.
- `games-util/dlss-updater` 5.1.2: OSTree commit f53dd274..., Flet still
  1.0.2/Flutter 3.44.8 read from the PYZ. `media-gfx/opencadstudio` 2026.42:
  EGIT_COMMIT is "v${PV}" so the rename is the whole pin change, and it has
  NO Manifest (pure git-r3 with build-time vendoring); full build 884 units
  in 3m31s, src/bin still only ocs_launcher.rs so the --bin filter stays.
- DEFERRED to the second PR: `app-misc/claude-desktop` 3.6556.1 (major),
  `media-gfx/photon-studio` 0.1.59 (1.25 GB flatpak) and the
  `games-emulation/shadps4-bin` 0.20.0 + `shadps4-qtlauncher-bin` pair, which
  have to land together.

## Upstream audit (2026-10-23, part 2: the heavy three)

Second stacked PR, branched off `claude/upstream-updates-2026-10-23`.

- `games-emulation/shadps4-qtlauncher-bin` is a FIX AGAIN: upstream deleted
  the 2026-10-10 release just as it deleted 2026-10-05, so the packaged asset
  404s. Only ONE launcher release exists at a time — assume the packaged one
  is gone at every audit. The hardcoded unsquashfs offset 944632 was
  RE-VALIDATED, not assumed: walk every "hsqs" hit and check the candidate
  superblock (v4.0, block_log matching block size, bytes_used fitting the
  file). The hit at 194183 is a false positive inside the ELF runtime; 944632
  is the real one and still correct. Core pin raised to shadps4-bin-0.20.0,
  with the comment noting upstream declares no minimum (the launcher is an
  auto-generated release of main) so it tracks what the overlay tests.
- `app-misc/claude-desktop` 3.6556.1 is a major, but the contract held: every
  path src_install hardcodes still exists, pidfd_spawnp is still an UNTAGGED
  weak symbol, and the bundle max is still GLIBC_2.34.
- `media-gfx/photon-studio` 0.1.59: dist/models is now 1134 MB / 46 files,
  adding SAM 2.1 hiera-base-plus, ViTMatte, MediaPipe Face Mesh, MoGe-2,
  YuNet and Swin2SR — Apache-2.0 except MoGe-2/YuNet (MIT), all already in
  LICENSE=. NOTE the glibc inversion: photon_raw and photon_jxl DROPPED to
  2.35, but build/cli/linux-x64/photon is still 2.39 and remains the bundle
  max, so always take the max over the WHOLE bundle, not the three binaries
  the note names. MimeType gained image/x-tga and image/x-targa.
- CI GOTCHA: `.github/workflows/overlay-qa.yml` filters `pull_request` to
  `branches: [main]`, so a stacked PR whose base is another branch gets NO
  checks at all and still reports mergeStateStatus CLEAN. That CLEAN is
  meaningless. Checks only run once the PR is retargeted to main, and per the
  existing note changing the base does not fire `pull_request` either, so
  `gh pr update-branch <n>` is what actually starts CI.
- An ASAR content reader (header at offset 16, payload at 8+header_size,
  entry offsets relative to payload) is needed to read dist/models licence
  files, since the models live INSIDE app.asar and never hit disk.

## Kernelsmith (2026-10-27)

- Source repo: `/home/edo/Downloads/kernel_custom_gentoo` (Rust workspace:
  `crates/core` + `crates/app`, binary `kernelsmith`), published 2026-10-27
  at https://github.com/firesand/kernelsmith (public, branch `main`, no tags
  yet). The live ebuild's GitHub fetch plus crate vendoring was verified with
  `ebuild ... clean unpack` the same day.
- Overlay ebuild: `sys-kernel/kernelsmith/kernelsmith-9999.ebuild` (live:
  `git-r3` + `cargo_live_src_unpack`, `cargo_src_configure --locked`,
  `cargo_src_install --path crates/app`). `sys-kernel` was added to
  `profiles/categories`. Watcher entry is `policy = "live"` with baseline
  `9999`, like asusctl/supergfxctl.
- `RUST_MIN_VER` 1.85.0 comes from eframe/egui 0.32; the code itself needs
  1.82 (`Option::is_none_or`).
- Installs the binary, desktop entry, scalable icon, and a polkit action
  (`/usr/share/polkit-1/actions/org.kernelsmith.policy`, exec path
  `${EPREFIX}/usr/bin/kernelsmith`) so pkexec shows a clear prompt.
- The project's release profile no longer sets `strip = true` (Gentoo should
  do the stripping); the project Makefile strips at `make install` instead.
  The "Pre-stripped files" QA notice still appears on this machine because
  `/etc/portage/make.conf` sets `RUSTFLAGS="... -C strip=symbols ..."`, which
  rustc applies after cargo.eclass's `-C strip=none`. That affects every Rust
  package here, not just this ebuild.
- Validation without the GitHub repo: point git-r3 at a local snapshot with
  `EGIT_OVERRIDE_REPO_FIRESAND_KERNELSMITH=file:///path/to/git/repo`, then
  `PORTAGE_TMPDIR="$PWD/.portage-tmp" DISTDIR="$PWD/.distfiles" ebuild
  sys-kernel/kernelsmith/kernelsmith-9999.ebuild clean test install`.
  Passed on 2026-10-27: pkgcheck clean, watcher tests OK, ebuild test phase
  19/19, image contains bin + desktop + icon + polkit action + README.
- Next: once a tag exists, add a versioned ebuild with `CRATES` (about 263
  registry crates per `Cargo.lock`) and switch the watcher to the GitHub source.

## Upstream audit (2026-10-31)

Branch `upstream-updates-2026-10-31`, based on `sys-kernel/kernelsmith-9999`
(`b486b6b`, open PR #32 on top of `origin/main` `4f4aa9f`). Of the 14 newer
entries detected by `nvchecker==2.20`, 13 packages were verified and bumped,
1 CI container pin (`ci/pkgcheck-image`) was deliberately kept at `0.10.48`,
and `sys-kernel/kernelsmith-9999` was smoke-built at HEAD (`71d2703`).

- `app-misc/chatgpt-desktop` `26.1027.30824`: both `amd64` and `arm64` APT
  indexes agree and match SHA256s. After `src_prepare` `prebuilds` pruning, the
  bundle max glibc floor remains `GLIBC_2.30` (`sky_linux_{x64,arm64}`), now
  explicitly declared in `RDEPEND`. Two real upstream additions required ebuild
  updates:
  1. New bundled native addon `resources/native/remote-control-device-key.node`
     links `libcrypto.so.3` (`>=dev-libs/openssl-3.0.0:0`) and
     `libtss2-{esys,mu,tcti-device}.so.0` (`app-crypt/tpm2-tss`); upstream's
     `.deb` `Depends` also added `xz-utils` (`app-arch/xz-utils`).
  2. New bundled `resources/cua_node/lib/node_modules/@img/sharp-libvips-linux-{x64,arm64}`
     (`libvips-cpp.so.8.18.7`) is licensed under `LGPL-3.0-or-later`, so
     `LGPL-3+` was added to `LICENSE`.
- `app-misc/claude-desktop` `4.4212.0`: both `amd64` and `arm64` APT indexes
  agree and match SHA256s. Layout, 14 ELFs, `DT_NEEDED` (`libpipewire-0.3.so.0`,
  `libcap-ng.so.0`, `libseccomp.so.2`), untagged weak `pidfd_spawnp` /
  `pidfd_getpid` symbols, and bundle max `GLIBC_2.34` are unchanged.
- `app-misc/grok-bot` `0.78.1` (`GROK_BOT_BUILD="72e130b4e6be3fdc47b97e809b6b420908ce2dd8"`):
  both `amd64` and `arm64` `.deb`s match the SHA256s in Cursor's APT `Packages`
  index; layout, 17 ELFs, `DT_NEEDED`, and `GLIBC_2.38` floor
  (`cursor_proclist.node`) are unchanged.
- `app-misc/unsloth-desktop` `0.1.913_beta`: sorts above `0.1.909_beta`; matches
  upstream GitHub asset SHA256; single Tauri ELF (`GLIBC_2.34`) and desktop
  `Categories=` fix unchanged.
- `games-emulation/shadps4-bin` `0.21.0` (`SOURCE_COMMIT="11557f2eb60b3b00712c8887c30852de7615d6df"`)
  and `games-emulation/shadps4-qtlauncher-bin` `0_p20261026135048`
  (`MY_COMMIT="811fb0319cea2e76f1fb8f89d22d67efdf45761a"`, `MY_DATE="2026-10-26"`,
  watcher publication baseline `20261026.140909`): SquashFS v4.0 superblocks in
  both AppImages re-verified at byte offset `944632` (after the false-positive
  `"hsqs"` hit at `194183`); bundle max `GLIBC_2.38` and external `DT_NEEDED`
  sets unchanged; launcher core pin raised to `>=games-emulation/shadps4-bin-0.21.0`.
- `games-util/dlss-updater` `5.2.0`: Flatpak OSTree commit
  `addca4cf427e7436554fac2787b0805c55fdce50057ef4a7835fd8f7640ee77a`; inspecting
  `flet.version` and `flet_desktop.version` inside the PyInstaller PYZ
  (`libpython3.14t.so.1.0`) showed `FLET_PV` moved from `1.0.2` to `1.0.5`
  (Flutter `3.44.8`), max `GLIBC_2.34`.
- `media-gfx/photon-studio` `0.1.65`: Flatpak OSTree commit
  `703b6cbc36b770f7027ae243a113fe26dd1ab6dfc08c184565166c87e7546b19`. The
  Flatpak bundle dropped from 1.25 GB to 856.5 MB because upstream moved all 46
  `dist/models/*` files out of `app.asar` into `app.asar.unpacked/dist/models/*`
  and compressed the ONNX weights (~812 MB unpacked models + Electron = ~1.1 GB
  installed). Model families, `LICENSE-*.txt` notices (`LICENSE-DINOv3.txt`
  remains byte-identical to `files/LICENSE-DINOv3.txt`), native `*-licenses`
  directories, `DT_NEEDED`, max `GLIBC_2.39` (`build/cli/linux-x64/photon`), and
  the `X-KDE-RunOnDiscreteGpu` strip are unchanged.
- `media-gfx/opencadstudio` `2026.43` (tag `v2026.43`, commit `dbd50b20`):
  vendored crate count grew to 778 (MSRV still `1.92` from `iced` and `hayro`),
  adding `borrow-or-share` (`MIT-0` via `fluent-uri`), so `MIT-0` was added to
  `LICENSE+=` in both `2026.43` and `9999`. Running `src_test` (3,143 tests)
  caught a bug in `2026.43`'s new Linux spellchecker
  (`src/app/control/spellcheck.rs`): `LinuxSpeller::new()` checked only whether
  `hunspell` existed on `PATH` without probing that `-d <lang>` had an installed
  dictionary, and `check_via_cli()` ignored non-zero exit codes and `#`-prefixed
  zero-suggestion lines — causing hosts with `app-text/hunspell` but no `en_US`
  dictionary to claim `system_speller.available = true` while marking all typos
  valid. Fixed via `files/opencadstudio-2026.43-spellcheck-hunspell-dict-probe.patch`
  plus an `optfeature` hint for `app-text/hunspell app-dicts/myspell-en`.
- `net-im/zapfast` `0.20.1`: `Cargo.lock` changed only 1 registry crate
  (`ctutils@0.4.2` -> `ctutils@0.4.5`, `Apache-2.0 OR MIT`, MSRV `1.87`); all 46
  `GIT_CRATES` across 6 pinned git repositories and `RUST_MIN_VER="1.98.0"` are
  unchanged. Switched `BDEPEND` from unslotted `llvm-core/clang` to `llvm-r2`
  (`LLVM_COMPAT=( {18..23} )` with `llvm-r2_pkg_setup` + `rust_pkg_setup`) so
  `bindgen` (`libspa-sys`) selects a slot with `libclang.so` installed when a
  newer `llvm-core/llvm` slot is present on `PATH` without matching `clang`.
- `net-wireless/hcxdumptool` `8.0.0` and `net-wireless/hcxtools` `8.0.0`:
  upstream paired the `8.0.0` bump with `hashcat v8.0.0` (2026-10-25) for
  802.11r `WPA-FT-PSK` (`WPA*03`/`WPA*04` hash lines and 512-byte EAPOL limit),
  while `::gentoo` currently carries `app-crypt/hashcat-7.1.2-r1`. Auditing
  `hcxpcapngtool.c` proved standard non-FT captures still emit identical
  `WPA*01`/`WPA*02` lines compatible with `hashcat-7.1.2`, `hcxdumptool-8.0.0`
  retains every CLI flag used by `net-wireless/wiflux`, and
  `wiflux.tools.transition.select_hash_line()` prioritizes `WPA*01`/`WPA*02`
  ahead of `WPA*03`/`WPA*04`. Added a `pkg_postinst` `elog` to `hcxtools-8.0.0`
  noting that 802.11r FT-PSK `WPA*03`/`WPA*04` lines require
  `>=app-crypt/hashcat-8.0.0`.
- `app-emulation/hbmame` `0.289.4` (`_COMMIT="769c449fefc2f7719f8f28debd630fda81bbb12b"`,
  MAME `0.289` base): all three downstream CPS1/CPS2 patches still apply
  (`cps2-input-include` at 1-line offset).
- NOT bumped: `ci/pkgcheck-image` (`0.10.48` vs PyPI `0.10.49`). Upstream
  `pkgcore/pkgcheck`'s `v0.10.49` `release` GitHub Actions workflow failed on
  2026-10-24 after publishing `0.10.49` to PyPI and before pushing the container
  image to GHCR (`tags/list` ends at `0.10.48` and `latest` on GHCR is still
  `0.10.48`, `sha256:732a539c...`). Keep `.github/workflows/overlay-qa.yml` and
  `upstream-old.json` at `0.10.48` until GHCR publishes a newer image.
- Manual/snapshot/live packages verified unchanged: `unigine-superposition`
  (`1.1`), `linuxmameui` (`0.1.0`), `bully`, `mdk4`, `bettercap::caplets`,
  `kernelsmith` (`9999`, 0 tags), and `asusctl`/`supergfxctl` (`9999` on this
  branch; pinned `6.5.0`/`5.2.7` are tracked in open PR #31).

## Upstream audit (2026-11-06)

Eleven entries newer than the 2026-10-31 baselines: nine bumped, one blocked
upstream, one deliberately still held. Branch
`claude/upstream-updates-2026-11-06`, stacked on
`claude/upstream-updates-2026-10-31` (`af94066`), which is itself stacked on
`sys-kernel/kernelsmith-9999` (`b486b6b`, PR #32) over main `4f4aa9f`.

PROCESS FAILURE FOUND FIRST, and the cadence lesson was already written five
days before it happened: the complete 2026-10-31 audit (13 bumps) was sitting
COMMITTED BUT UNPUSHED on a branch named `claude/photocraft-ai`, mixed in with
two unrelated features. It was pushed as-is before anything else. Those 21
commits are really three things, so the audit was split onto its own branch at
`af94066` (which is a clean audit tip: kernelsmith + the 14 audit commits, no
photocraft) and pushed for its own PR; `claude/photocraft-ai` was left alone
rather than rewritten, since it was not this session's branch. By 11-06, five
of the 10-31 audit's thirteen bumps had already been superseded upstream, so
this is the second consecutive audit found going stale in under a week.

- `media-gfx/opencadstudio` 2026.44 is BLOCKED and NOT bumped. `cargo fetch`
  fails: the Cargo.lock pins `acadrust` to a git revision in
  `HakanSeven12/acadrust`, and that REPOSITORY NO LONGER EXISTS (GitHub API
  404, `git ls-remote` "Repository not found"). This is NOT a 2026.44
  regression — the packaged 2026.43 fails the same way with its own revision
  (`24b037af`), so every version is currently unbuildable from source. It
  built fine on 2026-10-23 and 2026-11-04, so upstream took the repo private
  or deleted it in between. Keeping 2026.43 rather than shipping an equally
  broken bump.
- `ci/pkgcheck-image` 0.10.49 still correctly held, re-verified: GHCR's
  `tags/list` still ends at 0.10.48 and 0.10.48 still resolves to the pinned
  `sha256:732a539c...`. Upstream's release workflow published to PyPI but
  never pushed the image, 13 days on.
- `app-misc/chatgpt-desktop` 26.1103.31037 LOWERED its glibc floor 2.30 ->
  2.28. The `sky_linux_x64`/`sky_linux_arm64` helpers that set 2.30 now need
  only 2.25, leaving libvips-cpp/node/node.napi.armv* at 2.28. Checked across
  BOTH arch bundles, since the ebuild keywords ~amd64 and ~arm64 and the
  staged image only covers one — extract the other deb and scan it too.
- `net-im/zapfast` 0.21.1 needs TWO lists updated, and the first build died
  because only one was. CRATES went 812 -> 813, but the new `mp4` crate is a
  GIT source from `crmne/mp4-rust`, which CARGO_CRATE_URIS cannot express:
  it belongs in `GIT_CRATES`. 0.21.1 also moved the egui pin (10 entries),
  the winit pin (2) and the fastframe tag (21). Verify GIT_CRATES
  programmatically afterwards: every `git+` package in Cargo.lock must have an
  entry whose commit matches (47 for 47 here).
- `net-misc/fluxcast` 0.3.0 needed a real merge; upstream has now ADOPTED
  `_netdev_tx_bytes` (it is in src/wfd/net.py), `allow_window`,
  `bitrate_explicit`, `n-threads=0` on videoscale/videoconvert, and replaced
  `videorate skip-to-first` with its own damage-aware
  `drop-only=true max-rate=<fps>`. Those downstream hunks were DROPPED. Still
  downstream-only: the `_WFD_LATENCY_PROFILES` knob and its queue sizing, the
  TX-byte attempt check (its baseline moved because upstream added a `dmabuf`
  argument to `_gst_cmd_for_caps`), the resolution-aware LG cap, the 16:10
  `wants_1200` test, and the "Start on login" tray item (whose menu entry now
  goes below the Settings item 0.3.0 added). 0.3.0 also restructures i18n to
  `translations/` and excludes `sync_translations.py` from the wheel.
- `media-gfx/photon-studio` 0.1.69: TRAP AVOIDED. Its models are no longer
  inside `app.asar` but in `app.asar.unpacked/dist/models` as plain files, so
  the ASAR inventory from earlier audits returns zero and looks like the
  models vanished. That relocation happened at or before 0.1.65, NOT in this
  bump — compare against the PACKAGED version's flatpak (0.1.65 was still in
  DISTDIR), not against a tree from two audits ago. Model set, the 27 native
  licence files and the glibc floors are all unchanged.
- `games-emulation/shadps4-qtlauncher-bin`: 404 again, third audit running.
  Offset 944632 re-validated (hit at 194183 still a false positive).
  Launcher-only this time: shadps4-bin 0.21.0 is current.
## pkgcheck failure on main: Python 3.12 (2026-11-11)

- Symptom: the `pkgcheck` job of Overlay QA failed on `main` from the scheduled
  run of 2026-11-07 on, and so on every pull request (first seen on #36), with
  `NonsolvableDepsInStable` for `dev-python/magika` 0.6.3 and 1.0.3 and
  `app-text/markitdown` 0.1.9. Nothing in the overlay had changed: the job
  scans the whole overlay against Gentoo and GURU as they are that day.
- Cause: GURU dropped Python 3.12. `sci-libs/onnxruntime` 1.28.0 and 1.29.0 are
  `python3_{13..14}`; `dev-python/markdownify` has 0.11.6 for 3.12 only and
  1.2.2 for 3.13 and 3.14, so no version covers all three. The three ebuilds
  still had `PYTHON_COMPAT=( python3_{12..14} )` with `[${PYTHON_USEDEP}]`.
- Fix: `PYTHON_COMPAT=( python3_{13..14} )` in the three ebuilds, with a
  comment naming the provider. No revision bump: only the 3.12 target goes.
  README's MarkItDown section now says 3.13 and 3.14.
- Not a failure: `NonsolvableDepsInDev` for `app-misc/unsloth-desktop` and
  `media-video/wolfcut` (glibc floor on the musl profiles) and `app-text/md2hd`
  (Node.js on x32) is printed in red but is not in the job's exit set; the
  passing runs of 2026-11-06 printed the same three. Left as they are.
  `app-misc/chatgpt-desktop` avoids it with `elibc_glibc? ( >=sys-libs/glibc-… )`
  if they should ever go; nothing in an overlay can fix the x32 one.
- Scanning a worktree: `pkgcheck scan` run inside `.claude/worktrees/<name>`
  scans the main checkout, because the path lies inside the configured `edorp`
  repository. Scan a worktree as the workflow does: a config folder with
  `make.profile` linked to `default/linux/amd64/23.0` and a `repos.conf` naming
  gentoo, guru and the worktree as `edorp`, then
  `pmaint --config <dir> regen --dir <cache>/repos edorp` and
  `pkgcheck --config <dir> scan --cache-dir <cache> --exit GentooCI,-VisibleVcsPkg`.
- Checks: that scan exits 0 on the worktree (it exited 1 before); `.github/tests`
  passes 8/8. No package was rebuilt: this machine's targets are 3.13 and 3.14.

## PhotoCraft AI (2026-11-03)

- Upstream: https://github.com/BLEZZ0102/photocraft-ai, an unofficial
  community fork of `storytold/photocraft` (Rust/egui image editor) with AI
  editing built in: ChatGPT subscription via the Codex CLI, or the user's own
  Gemini, FLUX and Seedream API keys. The author's r/ArtCraftAI post says it is
  not official; their upstream proposals are `storytold/photocraft` issue
  11014 (plugin extension API) and PR 10593 (built-in AI editing).
- Overlay ebuild: `media-gfx/photocraft-ai/photocraft-ai-0.19.0_beta2.ebuild`,
  `~amd64`. `MY_PV="${PV/_beta/-ai-beta.}"` maps to tag `v0.19.0-ai-beta.2`.
  All releases are Windows-only prereleases (MSI, portable zip, source zip),
  so the ebuild builds the GitHub tag tarball. `RUST_MIN_VER` 1.95.0 comes
  from the workspace `rust-version`.
- `CRATES` (863) and `GIT_CRATES` (21: craft-libs, the egui and winit forks,
  two winprint.rs commits) were generated with
  `uvx pycargoebuild -C -M --no-config -l /var/db/repos/gentoo/metadata/license-mapping.conf -d "$PWD/.distfiles" -i <ebuild> <clone>/apps/photocraft`.
  uvx's Python has no `portage` module, hence `--no-config` and `-l`; it also
  refuses the workspace root, so point it at a member.
- The root `Cargo.toml` pins the egui and winit forks through
  `[patch.crates-io]` git entries. Cargo resolves patch sources directly, so
  the eclass's `[patch.'<git url>']` tables do not apply and offline
  resolution fails with "can't checkout ... offline mode". `src_prepare`
  rewrites those entries to the unpacked tarball paths, reading the commits
  from `GIT_CRATES`. That also covers the unused `egui_demo_lib`,
  `egui_inspection` and `egui_system_font_provider` patches, which
  pycargoebuild leaves out of `GIT_CRATES`.
- Build mirrors `packaging/linux/package.sh`: `-p photocraft -p photocraft-cli
  --bins --features heif`, then the `man-and-completions` example in its own
  run. `PHOTOCRAFT_BUILD_SHA`/`PHOTOCRAFT_BUILD_DATE` come from
  `PHOTOCRAFT_COMMIT`/`PHOTOCRAFT_DATE` at the top of the ebuild; update both
  on bumps. The metainfo bugtracker URL is redirected to the fork's issues.
- The only native code built on Linux is `aws-lc-sys` (bundled AWS-LC via
  `cc`, for rustls). Both binaries NEED only glibc and libgcc; X11/Wayland,
  xkbcommon, Vulkan and EGL are dlopen'd, so RDEPEND follows upstream's
  `packaging/linux/nfpm.yaml`. `xcap` (PipeWire/bindgen) is Windows-only.
- The fork's updater is gated to Windows x86_64 (`installed_kind()`), so
  nothing needs patching. Codex is found via `PATH` or
  `PHOTOCRAFT_CODEX_PATH` on Linux; API keys go through `keyring` to the
  Secret Service. Settings live in `~/.config/photocraft-ai`.
- It installs the same `/usr/bin/photocraft` and `ai.storyteller.photocraft`
  desktop ID an official PhotoCraft package would use. None exists in any
  configured repo, so there is no blocker yet.
- `RESTRICT="test"`: upstream's suite is thousands of tests, many GPU-bound.
- Watcher: GitHub `use_max_tag` with
  `include_regex = '^v[0-9]+\.[0-9]+\.[0-9]+-ai-beta\.[0-9]+$'` (no
  `/releases/latest` because every release is a prerelease); covered by
  `test_photocraft_ai_watcher_normalizes_fork_beta_tags`.
- Local image installs as non-root also need `PORTAGE_INST_UID=$(id -u)
  PORTAGE_INST_GID=$(id -g)`, otherwise `dobin` fails trying to chown to root.
- Validation on 2026-11-03: `pkgcheck scan media-gfx/photocraft-ai` clean,
  watcher tests OK, `ebuild ... clean install` passed (Rust 1.99.0; about
  4.5 min for the binaries plus 2 min for the man/completion example; 147 MiB
  installed). The image `photocraft-cli` converted PNG to PSD, WebP and
  `.pcraft`; a 10 s GUI launch with throwaway XDG dirs on KDE Wayland picked
  the RTX 4090 Vulkan adapter and the portal file chooser with no warnings.
  `desktop-file-validate`, `appstreamcli validate --no-net` and `xmllint` on
  the MIME XML passed. The only QA notice is the machine-wide pre-stripped one.
  AI generation itself was not exercised (needs an account or API key).

### Fork, live ebuild and Claude (2026-11-04)

- Own fork: https://github.com/firesand/photocraft-ai, cloned at
  `/home/edo/Downloads/PhotoCraft_AI` (remotes `origin` = fork, `upstream` =
  BLEZZ0102; commit identity firesand). The fork's `main` mirrors official
  PhotoCraft; the AI code is upstream's `codex/package-ai-beta` branch (= tag
  `v0.19.0-ai-beta.2`). Work branches from the tag:
  `feat/openai-compatible-images` → `feat/comfyui-workflows`, merged into the
  integration branch `ai-main`, which `photocraft-ai-9999.ebuild` follows
  (`git-r3` + `cargo_live_src_unpack`, no `[patch]` rewrite needed because the
  git checkouts stay reachable offline).
- Fork features: an OpenAI Images (`/v1/images/edits`, JSON) protocol with an
  aspect-matched multiple-of-16 size; API keys optional on loopback addresses;
  a ComfyUI provider (workflow `<name>.json` in
  `~/.config/photocraft-ai/comfyui-workflows/`, `{{image}}`/`{{prompt}}`/
  `{{seed}}` placeholders, default `http://127.0.0.1:8188`, upload → `/prompt` → `/history` → `/view`, cancel
  dequeues). New UI strings are English only.
- Live-ebuild pitfall: `cargo vendor` names the `xml` crate's directory plain
  `xml`, and zbus-lockstep's `validate` macro prefers `../xml` over
  atspi-common's own `xml/`, then panics ("File has no extension") on the
  crate's LICENSE files. `src_unpack` renames `${ECARGO_VENDOR}/xml` to
  `xml-crate`. Versioned ebuilds are unaffected (dirs are `name-version`).
- Test the live ebuild before pushing with
  `EGIT_OVERRIDE_REPO_FIRESAND_PHOTOCRAFT_AI=file:///home/edo/Downloads/PhotoCraft_AI EGIT_CLONE_TYPE=shallow`
  (the clone is `--filter=blob:none`, so only a shallow fetch works).
- Validation: fork crates `photocraft-gen` 45 tests, engine `ai_` 21, UI
  `ai` 465 pass; strict clippy `-D warnings` clean on gen/engine/ui-egui;
  end-to-end with `photocraft-cli` against a mock OpenAI server and with the
  desktop app over MCP against a mock ComfyUI. The live ebuild built and
  installed from the local clone (binary reports the fork commit). No real
  OpenAI account or ComfyUI edit model was used.
- Claude cannot output images (Anthropic vision docs), so it drives PhotoCraft
  through MCP instead: `photocraft-cli mcp --bridge 127.0.0.1:47219
  --control-token-file ~/.config/photocraft-ai/control.token` is registered in
  Claude Code (user scope) and Claude Desktop; the app must run with
  `--control 47219 ...`, which makes it a separate process (no single-instance
  file forwarding). The user-level launcher
  `~/.local/share/applications/photocraft-ai-claude.desktop` does that with
  ~/Pictures as the automation read/write root.

## Mister Download Manager, combined build (2026-11-10)

Branch `claude/misterdownloadmanager`, based on `main` at a932d51 (PR #35).

- Source repo: `/home/edo/Downloads/DownloadManager`, a checkout of
  https://github.com/anefzaoui/misterdownloadmanager (Rust workspace, egui,
  GPL-3.0-or-later) with two of Plexo's capabilities written for it in Rust
  (Combine networks, Usenet/NZB) and three fixes. Published 2026-11-10 as
  branch `combined` of the fork https://github.com/firesand/misterdownloadmanager
  (`5f54562` = upstream tag `v0.5.2` + one commit; the fork's `main` mirrors
  upstream). No tags of its own.
- Overlay ebuild: `net-misc/misterdownloadmanager/misterdownloadmanager-9999.ebuild`
  (live: `git-r3` with `EGIT_BRANCH="combined"` + `cargo_live_src_unpack`,
  `cargo_src_configure --locked`, one `cargo_src_compile` for `mdm-app`,
  `mdm-nmhost`, `mdm-cli`, `mdm-mcp`). Watcher entry is `policy = "live"`
  with baseline `9999`.
- `cargo_live_src_unpack` now runs `cargo fetch` in the current directory,
  which is `${WORKDIR}` in `src_unpack` (Gentoo tree synced 2026-11-09), so
  the ebuild does `cd "${S}"` first. Without it: "could not find Cargo.toml
  in .../work". `sys-kernel/kernelsmith-9999` fails that way today
  (`ebuild ... clean unpack`, checked 2026-11-10); `mameuix-9999`,
  `asusctl-9999`, `supergfxctl-9999` and `photocraft-ai-9999` call it the
  same way and were NOT checked or changed here.
- Installs the four programs, a desktop entry written in the ebuild (as
  `tools/installer/build-linux.sh` writes it, plus `application/x-nzb`), a
  256 px icon resized from `art/Mister Download Manager.png` with
  ImageMagick, the browser extension packed in bash (upstream's
  `tools/extension/pack.ps1` needs PowerShell): the unpacked Chromium folder
  and `mdm-firefox.xpi` under `/usr/share/misterdownloadmanager/`, and the
  native messaging manifests the built `misterdownloadmanager-nmhost
  --package-manifests` writes for `/etc/opt/chrome`, `/etc/chromium`,
  `/etc/opt/edge` and `/usr/lib{,64}/mozilla`.
- The programs link only libc, libm and libgcc_s; X11, Wayland, EGL/GL,
  xkbcommon and D-Bus are `dlopen()`ed, hence the RDEPEND list. File dialogs
  use the desktop portal (rfd without GTK).
- `RESTRICT="test"`: the 857 tests pass with `cargo test --workspace` in the
  source repo, but the release profile is fat LTO for every test program.
- The program's own Update now treats a copy in `/usr/bin` that dpkg and rpm
  don't own as the system's and leaves it alone (`crates/tools/src/update.rs`).
- Checks on 2026-11-10: `pkgcheck scan --exit GentooCI,-VisibleVcsPkg
  net-misc/misterdownloadmanager` exits 0 with no output; `.github/tests`
  8/8; `DISTDIR="$PWD/.distfiles" PORTAGE_TMPDIR="$PWD/.portage-tmp"
  PORTAGE_INST_UID=$(id -u) PORTAGE_INST_GID=$(id -g) ebuild ... clean
  install` completes (release build 6m 53s on the i9-14900K, build directory
  3.7 GiB, image 56 MiB). The only QA notice is "Pre-stripped files", from
  this machine's `RUSTFLAGS="... -C strip=symbols"` as with every Rust
  package here. From the image, `misterdownloadmanager-cli get <100 MB url>
  --combine eno2,wlp0s20f3` saved the file in 9.5 s (33.7 MB over Ethernet,
  66.3 MB over Wi-Fi). `virtual/pkgconfig` was added to BDEPEND after that
  build (x11-dl's and wayland-sys's build scripts probe with it).
- Afterwards, the same day: pushed, PR #36, and a real `sudo emerge -av
  net-misc/misterdownloadmanager` by the maintainer (it pulled in only
  `virtual/imagemagick-tools`), 80 files merged, the installed CLI combined
  both networks. #36 was merged on 2026-11-11 after #37. Still NOT done:
  opening the installed desktop entry.
- Do not probe the image with `misterdownloadmanager --version`: there is no
  such option and it opens the window with the real settings folder. Use
  `misterdownloadmanager-cli` with `MDM_DATA_DIR` set.
- Next: when upstream tags a release, rebase `combined` onto it in the source
  repo and push; add a versioned ebuild with `CRATES`/`GIT_CRATES` (egui,
  rqbit and craft-libs forks) once the fork tags one.

## Mister Download Manager on upstream's main (2026-11-13)

Branch `claude/misterdownloadmanager-main`, based on `main` at 8a97171 (PR #36).

- Asked for "the latest": upstream had no release after 0.5.2, so `combined`
  was rebased onto upstream's `main` at `4328526e` (0.5.2 + 114 commits,
  development code). The 0.5.2-based tip is kept in the fork as tag
  `combined-v0.5.2` (`5f54562`); `combined` was force-pushed.
- What changed in the source: upstream fixed #379 and #475 itself, so the
  fork's own fixes for them are gone (the clipboard one stays). Upstream
  rewrote the engine's download loop (browser-like connection, a disk
  writer, a new yardstick for slow connections) and moved single-file videos,
  HLS/DASH pieces and galleries onto its engine; Combine networks was fitted
  into that by hand. Single-file videos now combine (`video-get --combine`
  was added to test it); pieces, galleries and browser-like downloads use
  the first usable network, and pieces and galleries are not counted against
  a network's allowance. 1182 tests pass in the source repo, clippy clean.
- Ebuild changes, all from upstream's new BoringSSL dependency (`btls-sys`,
  under the browser-like connection) and its Rust floor:
  `RUST_MIN_VER="1.98.0"`; `dev-build/cmake`; `LLVM_COMPAT=( {20..22} )` with
  `llvm-r2` (llvm-r1 is deprecated) and `llvm-core/clang:${LLVM_SLOT}` for
  libclang; `pkg_setup` calls `llvm-r2_pkg_setup` then `rust_pkg_setup`;
  `src_configure` exports `LIBCLANG_PATH="$(get_llvm_prefix -b)/$(get_libdir)"`.
  Without it bindgen asks the default `llvm-config`, and this machine's LLVM
  23 has no clang: "Unable to find libclang". Go, NASM and Perl are NOT
  needed (BoringSSL asks for Go only with FIPS or its own symbol prefixing).
  The build script runs `git init`/`git apply` on the crate's vendored
  BoringSSL; nothing is downloaded at build time.
- The programs now also link `libstdc++.so.6` (BoringSSL is C++); no
  RDEPEND for it, as for any gcc runtime library.
- Upstream's own packaging did not change between 0.5.2 and `4328526e`:
  `tools/extension/pack.ps1`, `tools/installer/build-linux.sh` and the
  extension's file list are identical, so the install phases are unchanged.
- To test an ebuild change before the fork's branch is pushed, point git-r3
  at the local repo: `EGIT_OVERRIDE_REPO_FIRESAND_MISTERDOWNLOADMANAGER=file:///home/edo/Downloads/DownloadManager`
  and `EGIT_OVERRIDE_BRANCH_FIRESAND_MISTERDOWNLOADMANAGER=<branch>`.
- Checks on 2026-11-13, in a worktree with the CI-style pkgcheck setup (see
  the Python 3.12 section): pkgcheck on the package exits 0 with no output;
  `ebuild ... clean install` from the local branch completes in 7m 51s (the
  whole run), build directory 4.1 GiB, image 64 MiB, 80 files, the only QA
  notice "Pre-stripped files". The image's commit was `0545ae64` (the
  pushed tip differs from it by one sentence in the Combine networks
  window), its Chromium extension folder has every file of the source's
  `extension/`.
  From the image: `misterdownloadmanager-cli get <100 MB url> --combine
  eno2,wlp0s20f3` in 9.0 s (47.8 MB Ethernet, 52.2 MB Wi-Fi), and `video-get
  <YouTube url> -f b --combine eno2,wlp0s20f3` (24.3 MB Ethernet, 3.1 MB
  Wi-Fi). The dev build's window was run on `Xvfb :97`: a 100 MB download
  with Combine networks on, the networks and Usenet server windows, no
  panic in its log. NOT done: a real `emerge` of this version (it will be
  the first build of it inside Portage's network sandbox).
- Run a test window under `dbus-run-session --`: on the real session bus it
  puts its tray icon in the maintainer's Plasma tray and reads the keychain,
  even with `DISPLAY` on Xvfb.

## Future Session Checklist

1. Read this file before proposing or changing overlay structure.
2. Check whether an overlay repo already exists locally or on GitHub.
3. Inspect source locations before writing ebuilds.
4. Keep source code repos separate from the Gentoo overlay unless there is a
   deliberate reason to vendor a small patch or helper file.
5. Run relevant Gentoo checks when available, such as `pkgcheck`, `repoman`, or
   `ebuild ... manifest`, depending on the installed tooling.

Validation already performed:

```bash
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild net-misc/fluxcast/fluxcast-9999.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild app-portage/equery-gui/equery-gui-0.1.0.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild app-emulation/linuxmameui/linuxmameui-0.1.0.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild app-emulation/mame/mame-0.288.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild app-emulation/hbmame/hbmame-0.288.2.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild app-emulation/mameuix/mameuix-0.1.7.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild app-emulation/mameuix/mameuix-9999.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild net-wireless/hcxtools/hcxtools-7.1.2.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild net-wireless/hcxdumptool/hcxdumptool-7.1.2.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild net-wireless/pixiewps/pixiewps-1.4.2.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild net-wireless/mdk4/mdk4-4.2_p20260529.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild net-wireless/bully/bully-2.0_p20260622.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild net-analyzer/bettercap/bettercap-2.41.7.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild net-wireless/wiflux/wiflux-1.0.5-r1.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild net-wireless/wiflux/wiflux-1.0.5-r2.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild net-wireless/wiflux/wiflux-1.0.5-r3.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild sys-firmware/ds5dongle/ds5dongle-0.7.2.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild sys-power/asusctl/asusctl-9999.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild sys-power/supergfxctl/supergfxctl-9999.ebuild clean
PORTAGE_TMPDIR=/home/edo/EDORP/.portage-tmp ebuild app-benchmarks/unigine-superposition/unigine-superposition-1.1.ebuild clean
```

All listed basic parse checks passed after enabling thin manifests and using a
local `PORTAGE_TMPDIR`.

## Upstream audit (2026-11-13)

- Bumped 10 packages to current upstream releases (and dropped superseded ebuilds):
  - `app-misc/chatgpt-desktop`: `26.1103.31037` -> `26.1111.21308` (`amd64` & `arm64`, max `GLIBC_2.28`).
  - `app-misc/claude-desktop`: `4.23118.0` -> `5.11492.2` (`amd64` & `arm64`, `/usr/lib/claude-desktop`, max `GLIBC_2.34`).
  - `app-misc/comfy-desktop`: `1.1.8` -> `1.1.9` (`amd64`, max `GLIBC_2.28`).
  - `app-misc/grok-bot`: `0.79.2` -> `1.0.3` (`amd64` & `arm64`, `/opt/Grok Bot`, max `GLIBC_2.38`).
  - `app-misc/unsloth-desktop`: `0.1.915_beta` -> `0.1.917_beta` (`amd64`, max `GLIBC_2.34`).
  - `media-gfx/opencadstudio`: `2026.43` -> `2026.45` (unblocked previous `acadrust` hold; upstream now uses `opencadcodec`/`opencadkernel`/`opencadgraph`, added `BlueOak-1.0.0` to `2026.45` and `9999` `LICENSE`).
  - `media-gfx/photocraft-ai`: `0.19.0_beta2` -> `0.20.1_beta3_p1_p2` (`v0.20.1-ai-beta.3.1.2`; updated `[patch.crates-io]` for `craft-libs` `hayro*` alongside `egui*` and `winit`; normalized upstream tag to PEP 440 local-version `+0\2` in `.github/upstream.toml` and added regression tests).
  - `media-gfx/photon-studio`: `0.1.69` -> `0.1.73` (Flatpak commit `f0cb18ff1d149893d134a32cf1525270d556762cd9f5e9e0e7c292974d33cb37`, bumped min glibc dep to `>=sys-libs/glibc-2.35`).
  - `media-video/wolfcut`: `0.2.9` -> `0.2.10` (Concat desktop `0.2.10`, added `DeepFilterNet3` license docs).
  - `sys-firmware/ds5dongle`: `0.7.2` -> `0.8.0` (`MY_PV="${PV}"`, Web UI URL updated to `https://ds5-0.8.awalol.eu.org`, tested both `USE=""` and `USE="other-boards"`).
- Held entries (2):
  - `ci/pkgcheck-image`: held at `0.10.48` because `ghcr.io/pkgcore/pkgcheck:0.10.49` does not exist yet on GHCR.
  - `media-video/wolfcut`: `v0.2.11` held because the release assets return HTTP 404 (unpublished draft release).
- Live `-9999.ebuild` fix: inserted `cd "${S}" || die` before `cargo_live_src_unpack` (where `EGIT_CHECKOUT_DIR` leaves `src_unpack` in `${WORKDIR}`) across `app-emulation/mameuix`, `media-gfx/photocraft-ai`, `sys-kernel/kernelsmith`, `sys-power/asusctl`, and `sys-power/supergfxctl`.

## Upstream audit (2026-11-14)

- Bumped 3 packages to current upstream releases (and dropped superseded ebuilds):
  - `app-misc/claude-desktop`: `5.11492.2` -> `5.11492.5` (`amd64` & `arm64`, `/usr/lib/claude-desktop`, untagged weak `pidfd_spawnp`, max `GLIBC_2.34`).
  - `app-misc/grok-bot`: `1.0.3` -> `1.1.0` (`GROK_BOT_BUILD="83d46d618ef4c12afa17edd8e3c29d6caf046d17"`, `amd64` & `arm64`, max `GLIBC_2.38`, tested both `USE=""` and `USE="apparmor suid"`).
  - `media-video/wolfcut`: `0.2.10` -> `0.2.11` (Concat `v0.2.11` published `2026-11-13T23:50:00Z`; FFmpeg ABI `60.62.62`, max `GLIBC_2.35`, `THIRD_PARTY_NOTICES.md` & DeepFilterNet3 notices unchanged, tested both `USE="system-ffmpeg"` and `USE="-system-ffmpeg"`).
- Held entries (1):
  - `ci/pkgcheck-image`: still held at `0.10.48` because `ghcr.io/pkgcore/pkgcheck:0.10.49` still returns HTTP 404 (`latest` resolves to `0.10.48`).
- Live `-9999` check: `anefzaoui/misterdownloadmanager` `main` gained commit `2947cfce546d` ahead of the `firesand/misterdownloadmanager:combined` fork (`a8c1f6e8a446`); left external repos untouched and smoke-unpacked `misterdownloadmanager-9999`.

## Upstream audit (2026-11-22)

- Updated all 15 upstream deltas (14 packages + CI `pkgcheck` container image, zero held items):
  - `app-emulation/hbmame`: `0.289.4` -> `0.289.6` (commit `fa040eced0dea161bb4e5d55bdbcb85aaf8de632`, still MAME 0.289 base; all 3 CPS patches apply cleanly).
  - `app-misc/chatgpt-desktop`: `26.1111.21308` -> `26.1117.41037` (`amd64` & `arm64`, max `GLIBC_2.28`, `NEEDED` & `cua_node` notices unchanged).
  - `app-misc/claude-desktop`: `5.11492.5` -> `6.28899.6` (`amd64` & `arm64`, untagged weak `pidfd_spawnp`, max `GLIBC_2.34`).
  - `app-misc/comfy-desktop`: `1.1.9` -> `1.2.1` (`BUILD_ID="261121uldis3ube"`, max `GLIBC_2.28`; ToDesktop serves `1.2.1` on staged rollout buckets).
  - `app-misc/grok-bot`: `1.1.0` -> `1.2.3` (`GROK_BOT_BUILD="a5927fa2ba82336a29f9343babd28b4c903abbb2"`, `amd64` & `arm64`, max `GLIBC_2.34`, updated `RDEPEND` floor to `>=sys-libs/glibc-2.34`).
  - `app-misc/unsloth-desktop`: `0.1.917_beta` -> `0.1.922_beta` (`amd64`, max `GLIBC_2.34`, same 14-file layout).
  - `ci/pkgcheck-image`: `0.10.48` -> `0.10.50` (resolved GHCR digest `sha256:c8ae68267c7c74a6675691ddf048552b9b2c70d60d6032aa4ac131b9a26c6cef` in `.github/workflows/overlay-qa.yml`).
  - `dev-python/pdfplumber`: `0.11.10` -> `0.11.11` (raised `Pillow` dep to `>=dev-python/pillow-13.0.0`, rebased optional-`pypdfium2` patch for `pypdfium2>=5.15.2`).
  - `games-emulation/shadps4-qtlauncher-bin`: `0_p20261106063314` -> `0_p20261119130547` (release `shadPS4QtLauncher-2026-11-19-1c35b9b147a8e67474fba6500bdfc309bef6f8e1`, SquashFS offset `944632`, max `GLIBC_2.38`, baseline `20261119.133638`).
  - `media-gfx/opencadstudio`: `2026.45` -> `2026.46` (`v2026.46`, hunspell patch & crate licenses unchanged).
  - `media-gfx/photocraft-ai`: `0.20.1_beta3_p1_p2` -> `0.23.1_beta4` (`v0.23.1-ai-beta.4`, commit `a5be55cd3139681ca97386895de4cabaadb0b221`; added `craft-ai-integrations` & `vectorcraft` `GIT_CRATES`, expanded `[patch.crates-io]` `craft-libs` vendor rewrite for `krilla`, `hayro*`, `linesweeper`, `vello_*`, added `UbuntuFontLicense-1.0`).
  - `media-gfx/photon-studio`: `0.1.73` -> `0.1.81` (`FLATPAK_COMMIT="e5e148d482f8a29565509d287a1dde7dcf344c8d866f2c575b25f4dcc5e68909"`, max `GLIBC_2.35`, models & licenses unchanged).
  - `media-video/wolfcut`: `0.2.11` -> `0.2.12` (Concat `v0.2.12`, FFmpeg ABI `60.62.62`, max `GLIBC_2.35`, added `beat-this/LICENSE` doc install).
  - `net-analyzer/bettercap`: `2.41.7` -> `2.42.0` (refreshed `EGO_SUM`, rebased `portage-managed-caplets` patch, caplets snapshot unchanged).
  - `net-im/zapfast`: `0.21.1` -> `0.21.3` (refreshed `CRATES` & `GIT_CRATES` including `oxidezap/whatsapp-rust`, added `WTFPL-2 public-domain` for `sqlcipher-src`).

## Upstream audit (2026-11-27)

- Updated all 8 upstream deltas (zero held items):
  - `app-misc/chatgpt-desktop`: `26.1117.41037` -> `26.1120.50957` (`amd64` & `arm64`, max `GLIBC_2.28`, `resources/native/*.node` NEEDED & `cua_node` packages unchanged).
  - `app-misc/comfy-desktop`: `1.2.1` -> `1.2.2` (`BUILD_ID="261125wtbx8bz4v"`, SHA512 matched ToDesktop feed, max `GLIBC_2.28`).
  - `app-misc/grok-bot`: `1.2.3` -> `1.3.0` (`GROK_BOT_BUILD="bfb372966cec77c6ec2750957965f2a2268da17d"`, `amd64` & `arm64` SHA256s matched APT index, max `GLIBC_2.34`, tested both `USE=""` and `USE="apparmor suid"`).
  - `app-misc/unsloth-desktop`: `0.1.922_beta` -> `0.1.925_beta` (`amd64` SHA256 matched GitHub release digest, max `GLIBC_2.34`, same 14-file layout).
  - `games-util/goverlay`: `1.9.4` -> `2.0` (dropped now-upstream `data/*.png` Makefile sed backport; added `goverlay-2.0-isolate-bgmod-master-in-tests.patch` so `FindMasterBGModDir` honors `GOVERLAY_TEST=1` during `logic_tests` when an older host `/usr/libexec/bgmod` is installed; all `logic_tests`, desktop, AppStream, and `scanelf` checks passed).
  - `media-gfx/opencadstudio`: `2026.46` -> `2026.47` (`v2026.47`, hunspell patch & vendor SPDX licenses unchanged, desktop/AppStream/`--help` verified).
  - `media-gfx/photocraft-ai`: `0.23.1_beta4` -> `0.23.1_beta4_p0_p1` (`v0.23.1-ai-beta.4.0.1`, commit `a44e5baa1b3289af9f575692d6f369ef2b9fc9ea`, 895 `CRATES`, 106 `GIT_CRATES`; unified `craft-develop`/`craft-develop-model` onto `craft-libs` `3656e8aa` to avoid Cargo offline path lockfile collision with `craft-cms`, as the two commits differ only in doc comments/tests for `develop*`; `photocraft-cli --version` verified).
  - `media-gfx/photon-studio`: `0.1.81` -> `0.1.84` (`FLATPAK_COMMIT="e19c74fa356445e8fd015977f925fe39301dcafb9e2c5e96e8a5d4eda610079e"`, OSTree fsck 601/601 OK, max `GLIBC_2.35`, `dist/models` & `*-licenses` unchanged).

## Upstream audit (2026-12-01)

- The 2026-11-27 audit above was never committed: its 27 changed files sat
  uncommitted directly on `main` in the live checkout, the third audit in a row
  left unpushed. They were preserved as WIP commit `0a3da6e` on branch
  `upstream-updates-2026-11-27` (pushed, left untouched) and `main` stayed at
  `c196ded`. Three of its eight bumps were still the newest release and were
  carried over (`chatgpt-desktop`, `goverlay`, `photocraft-ai`); the other five
  had been superseded and were bumped again from `main`'s versions.
- Updated all 12 upstream deltas (zero held items) on branch
  `claude/upstream-updates-2026-12-01`:
  - `app-misc/chatgpt-desktop`: `26.1117.41037` -> `26.1120.50957` (carried from `0a3da6e`).
  - `app-misc/comfy-desktop`: `1.2.1` -> `1.2.3` (`BUILD_ID="261201obhz5ydeo"`, SHA512 matched ToDesktop feed, max `GLIBC_2.28`, external NEEDED unchanged).
  - `app-misc/grok-bot`: `1.2.3` -> `1.4.0` (`GROK_BOT_BUILD="8ef34a36b025f83373979ccacad03c8db4a01324"`, `amd64` & `arm64` SHA256s matched APT index, max `GLIBC_2.34` on both arches, external NEEDED unchanged).
  - `app-misc/unsloth-desktop`: `0.1.922_beta` -> `0.1.926_beta` (SHA256 matched GitHub release digest, max `GLIBC_2.34`).
  - `games-util/goverlay`: `1.9.4` -> `2.0` (carried; the newest 2026-11-26 log ended in "EThread: Failed to create new thread", make Error 217, called "a transient host resource failure" at the time, which was WRONG: see the correction in the 2026-12-05 entry; a local rebuild with tests passed with 0 failures and 0 errors).
  - `media-gfx/opencadstudio`: `2026.46` -> `2026.48` (`v2026.48`, 1852 upstream commits; iced moved from `iced-rs/iced` to the `HakanSeven12/iced` fork, `opencadkernel` was dropped and `solidcore` (Apache-2.0, see upstream's new `THIRD_PARTY.md`) added; hunspell patch applies with offsets; the vendored SPDX set needs no new LICENSE entry (`self_cell` is `Apache-2.0 OR GPL-2.0-only`); the new dev-dependency `serial_test` 4 declares rust-version 1.93.1, so `RUST_MIN_VER` went `1.92.0` -> `1.93.1` in both `2026.48` and `9999` to satisfy ::gentoo's `60cargo-eclass` QA check, which reads every vendored Cargo.toml and is fatal from EAPI 9; desktop entry, AppStream and `--help` verified).
  - `media-gfx/photocraft-ai`: `0.23.1_beta4` -> `0.23.1_beta4_p0_p1` (carried; see the 2026-11-27 entry).
  - `media-gfx/photon-studio`: `0.1.81` -> `0.1.87` (`FLATPAK_COMMIT="4723340113970fef42dc5844ea4b83827fa48c0b83cba41f3bf356485a614fab"`, OSTree fsck OK, Electron `44.5.1` unchanged, `dist/models`, `*-licenses` and desktop entry unchanged, max `GLIBC_2.35`, NEEDED of the three changed native binaries unchanged, smoke launch OK). The watcher note's "2.39" floor was stale since `0.1.73` and now says 2.35.
  - `media-video/wolfcut`: `0.2.12` -> `0.2.13` (deb matched `SHA256SUMS` and GitHub digest; `0.2.13` statically links the Bungee time stretcher with Eigen (MPL-2.0) and PFFFT (FFTPACK licence, BSD-style), so LICENSE gained `MPL-2.0` and the three notices install under `concat-stretch/`; all 90 FFmpeg imports resolve against `ffmpeg-8.1.3`, max `GLIBC_2.35`).
  - `net-misc/plexo`: `1.0.0_rc15` -> `1.0.0` (first stable; `ELECTRON_PV` `44.4.4` -> `44.11.5`; `verify-resources.py` false-failed on the new napi-rs `@oxc-parser` addon, published as one npm package per platform, and now accepts a family whose `*-linux-x64-gnu` package holds an x86-64 binary; negative-tested with fixtures; bundle max `GLIBC_2.25` under the declared 2.28).
  - `net-wireless/hcxdumptool` & `net-wireless/hcxtools`: `8.0.0` -> `8.1.0` (hcxtools elog: 802.11r WPA*03/WPA*04 lines, now including key version 2, need `>=app-crypt/hashcat-8.1.0`, which ::gentoo does not have yet; the profile directory moved to `~/.local/share/hcxtools`; `whoismac` was removed).

## New package: dev-util/grok-build-bin (2026-12-04)

- Added `dev-util/grok-build-bin` `2.0.9` (new `dev-util` category) for
  https://grok.com/product/build. "Grok Build" is two products on Linux: the
  `grok` terminal agent (packaged here) and a desktop app that is literally
  the Cursor editor (`cursor_3.32.25_amd64.deb` from api2.cursor.sh, already
  gentoo-zh `app-editors/cursor`), which was not packaged.
- Feed: `install.sh` (grok.com/product/build/install.sh = x.ai/cli/unified/install.sh)
  reads `https://x.ai/cli/unified/latest` (plain semver, GCS fallback
  `storage.googleapis.com/grok-build-public-artifacts/cli/unified`) and fetches
  `agent-host-<ver>-linux-{x86_64,aarch64}[.zst|.gz]` plus `.sha256`. The
  `.sha256` covers the DECOMPRESSED binary; both arches matched for 2.0.9
  (`4a7e09e9...`, `d2bb3d5c...`). arm64 is checksum- and `file`-verified only,
  never executed. Alpha feed: `cli/unified-alpha` (2.0.12 on this date).
- Overlaps: gentoo-zh `dev-util/grok-build-bin` 1.0.98 packages the NATIVE
  build (`x.ai/cli/grok-<ver>-*`; `x.ai/cli/stable` says 1.0.100, the old
  `x.ai/cli/latest` is gone). The unified 2.0.9 prints
  `grok 2.0.9 (a43f92cc35ed, public 1.0.100) [unified]`. EDORP's 2.x wins on
  version, which the overlap policy allows. GURU `dev-util/grok-build` 1.0.45 builds the
  Apache-2.0 GitHub tree (last synced 2026-09-29) and is blocked
  (`!dev-util/grok-build`): both install `/usr/bin/grok` and `agent`.
- Licence: the unified build bundles Cursor's private
  `@anysphere/agent-cli-runtime`, so `all-rights-reserved` with
  `bindist mirror strip`, not the GitHub repo's Apache-2.0.
- `agent-host` is static-pie (no NEEDED). Its first launch (or
  `grok local-admission unpack`) extracts ~410 MiB into
  `~/.grok/runtime/<hash>/`: node 22.23.3, deno 2.9.6, cursor-worker, rg and
  `.node` addons needing libstdc++, libgcc_s, libz and max GLIBC_2.28. That
  sets RDEPEND (`virtual/zlib`, glibc >= 2.28). The binary dir is never
  written, so a root-owned `/usr/bin` install works.
- Auto-update: with no user `config.toml`, 2.0.9 refuses to update at all
  ("config defines no custom channel with binary = agent-host"). With the
  channel table `install.sh` writes, `grok about` shows the feed's latest.
  The unsigned `/etc/grok/requirements.toml` with `[cli] auto_update = false`
  turns that into `Latest disabled`. VERIFIED without root by binding a file
  over `/etc/grok` in a `bwrap --unshare-user --tmpfs /` synthetic root (the
  static binary needs only /usr, /proc, /dev and a few /etc files for TLS and
  DNS). An explicit `grok update --check` still works. A real
  `grok update --force-reinstall` (vendor config present) downloads into
  `~/.grok/downloads/` plus a `~/.grok/bin/agent-host` link, creates nothing
  in `~/.local/bin`, leaves config.toml alone, and prints "The Grok you ran,
  <path>, is a separate copy this doesn't update. Remove it".
- `zstd FILE` silently IGNORES symlinked inputs ("is a symbolic link,
  ignoring", exit 1, hidden by `-q`), and Portage's build-time DISTDIR is all
  symlinks: decompress from stdin (`zstd -d < "${DISTDIR}/x.zst" > out`).
- Completions come from `grok completions {bash,fish,zsh}` at build time:
  0.05 s, offline (`unshare -rn`), fine under `chrt --batch` + nice 19 +
  RLIMIT_NICE=0. Each run writes `docs/` and `logs/` into `$GROK_HOME`, so
  the ebuild points HOME/GROK_HOME at `${T}`. The function is `_grok`
  whatever argv[0] is.
- 2026-12-04, `2.0.9-r1`: after PR #44 merged, the user noticed nothing in the
  KDE menu (it is a CLI; upstream ships no .desktop or icon). Added
  `files/grok-build.desktop` (`Exec=grok`, `Terminal=true`,
  `Icon=utilities-terminal`, Development category, an "Agent Dashboard"
  action running `grok dashboard`), installed via `domenu`, with `xdg`
  inherited and `xdg_pkg_postinst` called from the custom `pkg_postinst`.
  Launched from the menu it starts in `$HOME`.
  Renamed to "Grok Build CLI" the same day: Cursor 3.32.25's own
  `cursor.desktop` (gentoo-zh `app-editors/cursor`) is already `Name=Grok Build`,
  and that IS the Grok Build desktop app (same deb as
  api2.cursor.sh/updates/download/golden/linux-x64-deb/cursor/latest). On the
  user's host a 2026-03 override `~/.local/share/applications/cursor.desktop`
  (Name=Cursor, runs ~/.local/bin/cursor-wayland) hides the system entry, so
  the menu shows "Cursor".

## Upstream audit (2026-12-05)

- Branch `claude/upstream-updates-2026-12-05`, stacked on PR #45
  (`claude/grok-build-launcher`, grok-build-bin `2.0.9-r1` + menu launcher)
  because grok-build-bin had a new release too. Updated all 10 upstream deltas
  (zero held items):
  - `app-misc/chatgpt-desktop`: `26.1120.50957` -> `26.1201.41126` (both debs matched the APT index; new `native/browser-use-peer-authorization.node` needs only the C/C++ runtime, GLIBC_2.14 amd64 / 2.17 arm64; bundle floor stays 2.28, external NEEDED unchanged on both arches).
  - `app-misc/claude-desktop`: `6.28899.6` -> `18.35363.2` (both debs matched the APT index; Electron `45.3.3` -> `45.6.1`, bundled Claude Code CLI `2.1.330` -> `2.1.335`; NEEDED, GLIBC_2.34 floor and `claude-native` binding unchanged). New `resources/hidden-gpu-drivers/`: four 116-byte text placeholders named like GPU driver `.so` files, which keep drivers from loading while hardware acceleration is off; not ELF, installed as-is, no QA notice.
  - `app-misc/comfy-desktop`: `1.2.3` -> `1.2.4` (`BUILD_ID="261204psfv9snyb"`, SHA512 matched the ToDesktop feed's deb entry, floor 2.28, same 1460-file layout). Its "Unresolved soname" QA notice for `bootstrap-python/lib/libpython3.so` (`$ORIGIN/../lib/libpython3.13.so.1.0`) is identical in 1.2.3.
  - `app-misc/grok-bot`: `1.4.0` -> `1.7.0` (`GROK_BOT_BUILD="6a60430c0dc190e5160df6a7fc69e7d674205e1f"`, both debs matched the APT index, floor 2.34, same 127-file layout and licence files; built with default USE and `USE="apparmor suid"`).
  - `app-misc/unsloth-desktop`: `0.1.926_beta` -> `0.1.929_beta` (GitHub digest matched, floor 2.34).
  - `app-text/markitdown`: `0.1.9` -> `0.1.10` (no runtime dependency change for the offered USE flags). Four IDs in `python_test` named files the tests never lived in, so `FEATURES=test` failed at "not found" since 0.1.9; now `test_html.py`, `test_docx.py` (x2) and `test_pdf.py`. The full all-USE selection passes (17) in a `--system-site-packages` venv; pytest is not installed for the system Python here. 0.1.9 had also shifted the positional `test_convert_local` vectors (in 0.1.8: 5=test.pdf, 6=test_blog.html, 9=csv, 10=json, 11=rss, 13=zip), so the base set had become a pptx file and three PDFs and failed with only the pdf extras; `python_test` now maps vector file names to indices via `tests/_test_vectors.py` and dies if one disappears. Run as extracted from the ebuild: 9 passed (no extras), 11 (`pdf`), 17 (all flags with their libraries).
  - `dev-util/grok-build-bin`: `2.0.9-r1` -> `2.0.13` (decoded binaries matched the feed's `.sha256`; in a bwrap synthetic root `grok about` says `Latest disabled`; unpacked runtime 380 MiB, NEEDED glibc/libstdc++/libgcc_s/zlib, GLIBC_2.28; launcher carried over, elog/README runtime size made version-independent).
  - `games-util/dlss-updater`: `5.2.0` -> `5.2.1` (`FLATPAK_COMMIT` `0774686c...`, Flatpak matched its GitHub digest). `flet.version` in the PYZ says Flet `1.1.4` (Flutter 3.47.9), so `FLET_PV` `1.0.5` -> `1.1.4`; the client adds `libflutter_timezone_plugin.so`, NEEDED and GLIBC_2.34 unchanged, 34 new NOTICES entries all MIT/BSD/Apache-2.0. `flet_desktop` still reads `FLET_VIEW_PATH`; smoke launch with a scratch HOME used the bundled client.
  - `media-gfx/photon-studio`: `0.1.87` -> `0.1.88` (`FLATPAK_COMMIT` `9e7ceb7c...`; same file list, Electron 44.5.1, models, licences and desktop entry; only the CLI binary changed, NEEDED same; floor 2.35).
  - `net-misc/fluxcast`: `0.3.0` -> `0.3.1` (DLNA cast now stops when the TV never requests or stops playing the stream; the portable-fixes patch applies cleanly). Unpatched 0.3.1 passes 388 tests; with the overlay patch 18 `test_wfd.py` tests fail, identically on 0.3.0, because the patch's `_netdev_tx_bytes` RTP-traffic check is not mocked by the tests. The GitHub tag leaves `src/version.py` at `__installed_version__ = "dev"` and `pyproject.toml` at 0.1.5 (PyPI's sdist has 0.3.1 filled in; otherwise identical), so installs reported "unknown" and `fluxcast-0.1.5.dist-info` since at least 0.3.0; `src_prepare` now writes `${PV}` into both and dies if the lines change.
- Correction to the 2026-12-01 entry: goverlay 2.0's "EThread: Failed to create
  new thread" under real `emerge` was NOT transient. The maintainer's make.conf
  had `PORTAGE_SCHEDULING_POLICY="idle"`; `emerge` applies it to itself, and Free
  Pascal 3.2.2 (`rtl/unix/cthreads.pp`) creates every thread with
  `PTHREAD_EXPLICIT_SCHED`, which an unprivileged SCHED_IDLE process with a low
  `RLIMIT_NICE` may not do, so `lazbuild` died with exit 217. The plain `ebuild`
  command does not apply the policy, which is why local builds passed. Switching
  to `PORTAGE_SCHEDULING_POLICY="batch"` with `PORTAGE_NICENESS="19"` fixed it.

## Upstream audit (2026-12-12)

- Branch `claude/upstream-updates-2026-12-12` off `main` `9c5ae7a`. Updated all
  12 upstream deltas (zero held items); the snapshot, manual and live entries
  had not moved:
  - `app-misc/chatgpt-desktop`: `26.1201.41126` -> `26.1209.22210` (both debs matched the APT index; same 33/34 ELF objects, external NEEDED, `resources/native/*.node`, node_modules packages and GLIBC_2.28 floor on amd64/arm64; only bundled skill files changed; desktop entry, AppArmor profile and copyright byte-identical; smoke launch OK).
  - `app-misc/claude-desktop`: `18.35363.2` -> `19.9903.1` (both debs matched the APT index; Electron `45.6.1` -> `45.7.0`, bundled Claude Code CLI `2.1.335` -> `2.1.345`; identical file list, `.deb` Depends, external NEEDED and GLIBC_2.34 floor on both arches; `claude-native` and `chrome-native-host` dropped their own `libgcc_s` NEEDED; the desktop entry gained a "New Window" action; staged, not launched).
  - `app-misc/comfy-desktop`: `1.2.4` -> `1.2.5` (`BUILD_ID="2612089j3jd34zh"`, SHA512 matched the ToDesktop feed; only `app.asar` and the changelog differ, 1460 files, floor 2.28; same `libpython3.so` QA notice; smoke launch OK).
  - `app-misc/grok-bot`: `1.7.0` -> `1.11.1` (`GROK_BOT_BUILD="67ecf8bbbfe86f0920c3e9f52850c082312efed2"`; both debs matched the APT index, which listed 1.11.1; same 127-file layout, 17 ELF objects, NEEDED and GLIBC_2.34 floor; smoke launch OK).
  - `app-misc/unsloth-desktop`: `0.1.929_beta` -> `0.1.933_beta` (GitHub digest matched, same 14 files, floor 2.34; not launched, since the first run downloads a multi-GB Python environment).
  - `dev-python/mammoth`: `1.13.0` -> `1.13.1` (escapes HTML in the Markdown writer; cobble pin unchanged; in a venv the ebuild's DOCX smoke test passes and upstream's suite gives 502 passed with the same 6 `cli_tests` failures as 1.13.0, which need a `mammoth` command on PATH).
  - `dev-util/grok-build-bin`: `2.0.13` -> `2.0.15` (decoded binaries matched the feed's `.sha256`; `grok about` in the bwrap synthetic root says `Latest disabled`; unpacked runtime 381 MiB, NEEDED glibc/libstdc++/libgcc_s/zlib, GLIBC_2.28).
  - `games-emulation/shadps4-qtlauncher-bin`: `0_p20261119130547` -> `0_p20261209084435` (release `shadPS4QtLauncher-2026-12-09-26c7ee6`, 16 commits on; zip matched its GitHub digest, SquashFS offset still 944632; same 294 files, 130 ELF objects, NEEDED and GLIBC_2.38 floor; GUI start OK with a scratch home; core IPC not exercised, `shadps4-bin` is not installed on the maintainer's host).
  - `media-gfx/opencadstudio`: `2026.48` -> `2026.49` (`v2026.49`, `b261dd3c`; upstream split the app into `ocs_ui`/`ocs_render`/`ocs_session`/`ocs_commands`/`ocs_prefs`/`ocs_mcp`/`ocs_expr` crates; cargo fetch+vendor OK, hunspell patch applies with offsets (~104 lines), no rust-version QA notice so `RUST_MIN_VER` stays 1.93.1; binary grew 271 -> 332 MB, NEEDED unchanged, desktop entry and AppStream validate, `--version` says 2026.49). NOT packaged: 2026.49's new first-party OpenCAD LISP & IDE plugin (`plugins/opencad-lisp-and-ide`, its own Cargo workspace and lockfile, a cdylib plus an iced `opencad_lisp_ide` binary built by `tools/stage-bundled.sh`), which upstream's AppImage stages into `<exe dir>/plugins/opencad.lisp_and_ide`. The host looks for bundled plugins in `<exe dir>/plugins` (`src/plugin/external.rs`, override `OCS_BUNDLED_PLUGINS_DIR`), i.e. `/usr/bin/plugins` for this ebuild, so packaging it means a second vendored workspace and moving the binary under a private libdir. (Done the same day as `2026.49-r1` behind USE=lisp, see "OpenCADStudio: LISP & IDE plugin behind USE=lisp" below.)
  - `media-gfx/photocraft-ai`: `0.23.1_beta4_p0_p1` -> `0.24.2_beta4_p0_p2` (`v0.24.2-ai-beta.4.0.2`, commit `d5645601129c92d789ac87086a53e4efd34a824e`, 933 `CRATES`, 112 `GIT_CRATES`; `craft-libs` is at ONE commit again, `fa00c191`, and absorbed the two `vectorcraft` crates, so the 0.23.1 unification workaround is gone; egui `079906a4`, winit `3fd7ae64`; LICENSE gained `CC0-1.0` for `notify` 9.0.0, which is compiled in; NEEDED unchanged, `--version` of both binaries verified, desktop entry and AppStream validate; the Nightly-only `/usr/lib/photocraft-nightly` wrappers in upstream's `package.sh` do not apply; `9999` untouched, the fork's `ai-main` is still on a 0.19.0 base without `notify`).
  - `media-video/wolfcut`: `0.2.13` -> `0.2.14` (deb matched `SHA256SUMS` and the GitHub digest; same 53 files, 26 ELF objects, NEEDED, GLIBC_2.35 floor and FFmpeg `60.62.62` ABI; the new Parakeet TDT (CC-BY-4.0) and Kokoro-82M (Apache-2.0) models are downloaded on demand, never bundled, so LICENSE is unchanged; smoke launch against system FFmpeg 8.1.3 OK).
  - `net-im/zapfast`: `0.21.3` -> `0.22.0` (CRATES 808 -> 834; of the SEVEN pinned git repositories, egui `f10a3930` (0.38), winit `87de1de0`, fastframe `v0.19.0`/`f90acaa2` (+`fastframe-ui`) and whatsapp-rust `8d17998a` moved, cpal/mp4-rust/rodio stayed; 48 of 48 `git+` lock packages covered; no new licence; `RUST_MIN_VER` stays 1.98.0; test phase 2828 passed; NEEDED identical to the installed 0.21.3).
- Lessons: `ebuild ... manifest` keeps the old Manifest entry of a distfile that is
  missing from DISTDIR (assume-digests) without downloading it, so the later
  `ebuild ... install` re-fetched 128 crates one by one through the Gentoo
  mirrors (rsync misses first) and the photocraft-ai build spent its first six
  and a half minutes fetching (the compile itself took 16). `scratchpad`-style helpers worth re-creating: a tomllib
  script that turns Cargo.lock into the sorted `CRATES` list and finds every
  `git+` package's directory inside the `<repo>-<commit>.gh.tar.gz` tarballs
  (the 112 photocraft-ai `GIT_CRATES` came out of it unedited), and a
  `readelf -hdV` scanner that also handles the arm64 debs, which the host's
  `objdump -T` only sees as generic `elf64-little`.
- Installed `app-misc/chatgpt-desktop` (26.1204.51411) and
  `app-misc/claude-desktop` (18.57950.2) on the maintainer's host came from
  gentoo-zh, which was ahead of `main`; these bumps put EDORP ahead again, so the
  next world update moves both back to `::edorp`.

## OpenCADStudio: LISP & IDE plugin behind USE=lisp (2026-12-12)

- `media-gfx/opencadstudio` `2026.49` -> `2026.49-r1` (and `9999`): new
  `lisp` USE flag, on by default because every bundle upstream publishes
  since 2026.49 carries the plugin. It builds upstream's first-party OpenCAD
  LISP & IDE plugin from `plugins/opencad-lisp-and-ide`, a separate Cargo
  workspace with its own lockfile that depends on `crates/ocs_plugin_api` by
  path. Started on top of branch `claude/upstream-updates-2026-12-12`.
- Layout with the flag: the real binary is
  `/usr/lib64/opencadstudio/OpenCADStudio`, `/usr/bin/OpenCADStudio` is a
  relative symlink to it, and the plugin is
  `/usr/lib64/opencadstudio/plugins/opencad.lisp_and_ide/` with
  `opencad.lisp_and_ide.so` (cargo's `libopencad_lisp.so`, renamed),
  `opencad_lisp_ide`, `plugin.toml` and `tutorials/`, which is exactly what
  upstream's `tools/stage-bundled.sh` stages. Without the flag the binary
  stays in `/usr/bin` and the image is unchanged. Reason for the move: the
  host only looks for bundled plugins in `<directory of its executable>/plugins`
  (`bundled_plugins_dir()` in `src/plugin/external.rs`), found through
  `std::env::current_exe()`, i.e. `/proc/self/exe`, which resolves the symlink.
  A wrapper exporting `OCS_BUNDLED_PLUGINS_DIR` was rejected: the app
  re-executes itself by its real path (plugin runner, GPU probe, restart) and
  writes that path into file associations and MCP client configs.
- `plugin.toml` is installed verbatim. The `rustc_version`/`acadrust_source`
  match that `plugins/README.md` still describes is only applied to plugin
  API 4 to 13 (`uses_acadrust_gate`, `4..14` in
  `crates/ocs_plugin_api/src/version_info.rs`); this plugin declares
  `api_version = 46` on the tag and 65 on HEAD. From API 14 the plugin runs
  its own runner loop and only the wire schema (`OCS_WIRE_SCHEMA`, a hash of
  the codec type registry) has to match, which it does because both
  lockfiles pin the same `opencaddocument` and `acadrust` commits. If a
  future plugin.toml drops below API 14 the two keys have to be filled in.
- Vendoring: `src_unpack` adds `cargo fetch --manifest-path <plugin>/Cargo.toml`
  and passes `-s <plugin>/Cargo.toml` to the one `cargo vendor` run (a second
  run into the same directory would prune the first one's crates). 859 -> 879
  vendored directories; the plugin's 539 lock packages add 10 crate names
  (`syntect`, `two-face`, `plist`, `yaml-rust`, `linked-hash-map`,
  `iced_highlighter`, `time-macros` and its own three). Its six git sources
  are a subset of the application's at the same commits, so the offline build
  needs nothing new in `${ECARGO_HOME}/git`. No crate licence beyond the
  existing LICENSE list (`lisp? ( GPL-3 )` added for the plugin itself, which
  is GPL-3.0-only), and the QA check's rust-version maximum over the whole
  work tree stays 1.93.1 (the plugin's own lockfile tops out at 1.92), so
  `RUST_MIN_VER` is unchanged. Same result on HEAD for `9999`.
- Build: `src_compile` runs `cargo_src_compile --locked --bin OpenCADStudio`,
  then in the plugin directory `cargo_src_compile --locked --lib` and
  `cargo_src_compile --locked --bin opencad_lisp_ide --features ide-gui`, the
  two steps of `stage-bundled.sh` (library first and without the GUI feature,
  so it does not link iced; the second step leaves `target/release/libopencad_lisp.so`
  untouched, same sha256 before and after). Upstream's `$ORIGIN` rpath is left
  out: both objects need only libgcc_s/libm/libc, and the host loads a copy of
  the library from `/tmp/ocs-plugin-shadow/` anyway. Times on this host with
  a second build running: application 9 m 07 s, library 2 m 20 s, editor
  1 m 43 s; image 317 -> 352 MiB, build directory 6.0 -> 8.4 GiB.
- Verified on the staged flag-on image, started through the `/usr/bin`
  symlink with a scratch HOME and `OCS_BUNDLED_PLUGINS_DIR` unset:
  `OpenCADStudio --serve` prints
  `Loaded plugin: OpenCAD LISP & IDE (opencad.lisp_and_ide 0.6.0)`, a child
  `…/lib64/opencadstudio/OpenCADStudio --ocs-plugin-runner …` appears, the
  request `{"op":"run","cmd":"(entmake …)"}` answers `"added":1` and
  `{"op":"entities"}` then lists one Line, and a LISP `(open … "w")` form
  wrote its file. The same requests with `OCS_BUNDLED_PLUGINS_DIR=/nonexistent`
  answer `"added":0` and write nothing. After `{"op":"new"}`, `OCIDE` spawned
  `…/plugins/opencad.lisp_and_ide/opencad_lisp_ide` (alive after 8 s, then
  stopped); `opencad_lisp_ide --translate-dcl` converted the plugin's
  `scripts/test_dcl_import.dcl` with no window. Not exercised: the editor's
  own UI, the debugger and the ribbon tab in a real GUI session.
- `9999` built in full at upstream `f3ba7a53b` (2026-12-12, plugin API 65,
  `opencaddocument` `def3ebf3` in both lockfiles, same `stage-bundled.sh`
  steps): same layout, and the staged image passes the same `--serve` probe
  and control.
- Flag-off image against the 2026.49 image of the audit: same 20 entries
  (paths, types, modes), every file except the binary byte-identical, the
  binary with the same NEEDED and `--version` output.
- QA: the flag-on log has one notice, "Pre-stripped files" for the two plugin
  objects, which is this machine's `RUSTFLAGS="… -C strip=symbols"` as with
  every Rust package (the plugin workspace has no `strip` in its profile; the
  eclass passes `-C strip=none` and make.conf's flag comes after it).
  `QA_PRESTRIPPED` now names both possible paths of the application binary,
  whose pre-strip does come from upstream's release profile. `pkgcheck` with
  the CI configuration shows the same single `VisibleVcsPkg` as before;
  `.github/tests` passes 8/8.
- Probing recipe worth keeping: `--serve` reads one JSON request per line on
  stdin. A line starting with `(` is silently ignored when the plugin is
  missing and `LSPLIST` answers `completed` either way, so neither proves a
  load on its own; use a form with a side effect and compare with the
  `/nonexistent` control. Named commands such as `OCIDE` answer "No drawing
  open" on the start tab, where a headless session begins, so send
  `{"op":"new"}` first, and `OCIDE` shows a once-a-day notice instead of the
  editor unless
  `<config>/OpenCADStudio/plugins/opencad.lisp_and_ide/opencad_lisp_notice.json`
  already holds today's date.
- Install-phase rebuild removed (third commit on the branch): the old
  `cargo_src_install --locked --bin OpenCADStudio` compiled part of the
  application a second time, with and without the flag (`Dirty
  ifc-lite-processing v30.0.0: the file <vendor>/core/src is missing`, then
  `bim-drawing-ifc`, `ocs_io`, `ocs_commands`, `ocs_ui`, `ocs_mcp`,
  `ocs_prefs` and the binary; 2 m 37 s to 3 m 22 s). Cause: that crate's
  `build.rs` prints `cargo:rerun-if-changed` for `../core/src`,
  `../geometry/src` and `../processing/src`, the layout of its upstream
  repository, and beside the vendored crate those paths do not exist, so
  cargo takes the crate for changed on EVERY invocation. The ebuilds now run
  cargo once for the application and install `$(cargo_target_dir)/OpenCADStudio`
  with `dobin` (flag off) or `doexe` into `/usr/lib64/opencadstudio` (flag
  on). Any future second cargo run in the application workspace (a test
  phase, a second binary) will pay that rebuild again. Rebuilt both ways:
  no `Dirty` line and no cargo run in the install phase; the flag-off image
  still equals the audit's 2026.49 image (20 entries, modes, every file but
  the binary, NEEDED, `--version`, `--help`), the flag-on image has the same
  32 entries, modes and symlink target as before the change, and the
  `--serve` probe and its control pass again. `9999` rebuilt too, at upstream
  `2e16d7e9b`: probe and control pass; the whole flag-on build took 598 s on
  an otherwise idle machine (application 6 m 21 s, library 1 m 53 s, editor
  1 m 24 s).

## Upstream audit (2026-12-15)

- Branch `claude/upstream-updates-2026-12-15`, started from the LISP-plugin
  branch `claude/musing-nobel-9c298b` (`b81a1ac`) at the maintainer's choice,
  which itself sits on the still unmerged 2026-12-12 audit (PR #47, both
  checks green). Updated all 8 watcher deltas (zero held items):
  - `app-misc/chatgpt-desktop`: `26.1209.22210` -> `26.1212.21740` (both debs matched the APT index; bundled libvips `8.18.7` -> `8.18.8` and sharp `0.35.5` -> `0.35.6`, otherwise the same 33/34 ELF objects, external NEEDED, `resources/native/*.node` and GLIBC_2.28 floor; new PDF character maps under `resources/cmaps`; Depends, desktop entry, AppArmor profile and copyright unchanged; smoke launch OK, also without `--no-sandbox`).
  - `app-misc/grok-bot`: `1.11.1` -> `1.11.2` (`GROK_BOT_BUILD="fbd6f860e21a4bbff413c1768682f7b80d35cee2"`; both debs matched the APT index; same 127 files, 17 ELF objects, NEEDED, GLIBC_2.34; smoke launch OK).
  - `app-misc/unsloth-desktop`: `0.1.933_beta` -> `0.1.934_beta` (GitHub digest matched, same 14 files, floor 2.34; not launched).
  - `dev-util/grok-build-bin`: `2.0.15` -> `2.0.21` (decoded binaries matched the feed's `.sha256`; `Latest disabled` in the bwrap root; runtime 384 MiB, NEEDED glibc/libstdc++/libgcc_s/zlib, GLIBC_2.28).
  - `games-emulation/shadps4-qtlauncher-bin`: `0_p20261209084435` -> `0_p20261212132754` (release `2026-12-12-588d2e3`, three commits on; digest matched, offset 944632, same 294 files and 130 ELF objects, floor 2.38; GUI start OK).
  - `media-gfx/opencadstudio`: `2026.49-r1` -> `2026.51` with `USE=lisp`. The first build died in `src_unpack`: `cargo vendor --locked -s plugins/opencad-lisp-and-ide/Cargo.toml` -> "found duplicate version of package `dpi v0.1.1` vendored from two sources", because 2026.51's application lockfile pins `HakanSeven12/winit` `de4ce85b` while the plugin's lockfile still pins `iced-rs/winit` `05b8ff17` (in 2026.49 both pinned the latter). Fix in `2026.51` and `9999`: the application is vendored into `${ECARGO_VENDOR}` as before, the plugin's lockfile into `${ECARGO_HOME}/gentoo-lisp` (`OCS_LISP_VENDOR`), and `src_unpack` writes `plugins/opencad-lisp-and-ide/.cargo/config.toml` with `[source.gentoo] directory = <that directory>`, which cargo reads before `${CARGO_HOME}/config.toml` for builds started in the plugin directory. `opencaddocument` (`def3ebf3`) and `acadrust` (`5dc5c6c0`) are still the same commit in both lockfiles, so the wire schema matches. The plugin code moved to `src/app/plugin/external.rs` (same `<exe dir>/plugins` lookup), `plugin.toml` declares API 66, `stage-bundled.sh` is unchanged. Verified: flag-on image has the 2026.49-r1 layout; `--serve` through the `/usr/bin` symlink prints `Loaded plugin: OpenCAD LISP & IDE (opencad.lisp_and_ide 0.6.0)`, `{"op":"new"}` + `{"op":"run","cmd":"(entmake (list (cons 0 \"LINE\") (list 10 0.0 0.0 0.0) (list 11 10.0 10.0 0.0)))"}` answers `"added":1` and `{"op":"entities"}` lists one Line; with `OCS_BUNDLED_PLUGINS_DIR=/nonexistent` the same run answers `Unknown command` and no entity. GUI start OK, desktop entry and AppStream validate, hunspell patch applies with offsets (~127 lines), no rust-version notice. A `USE=-lisp` build completes with no QA notice and installs `/usr/bin/OpenCADStudio` alone. Flag-on build about 15 minutes with zapfast compiling beside it.
  - `net-im/zapfast`: `0.22.0` -> `0.22.1` (`serde_json` 1.0.154 -> 1.0.157 and the egui pin `f10a3930` -> `b6bb69b8`; CRATES still 834, 48 git packages; test phase 2873 passed; NEEDED unchanged; GUI start OK).
  - `net-misc/fluxcast`: `0.3.1` -> `0.3.2` (FFmpeg 9 no longer gets `-thread_queue_size` as an input option, strict-sink keepalive fix, `--doctor` reports missing pychromecast/upnpclient, Japanese; dependencies unchanged; the portable-fixes patch applies with offsets of 1 to 3 lines; unpatched suite 410 passed, patched the same 18 `test_wfd.py` failures as 0.3.1; the image reports 0.3.2).
- Test-harness trap: fluxcast's new `tests/test_pypi_sysinstall.py` compares
  `sys.executable` with what a child process prints, so running pytest as
  `../venv/bin/python -m pytest` fails that one test in both trees. Call the
  venv interpreter by absolute path.

## Mister Download Manager on upstream 0.6.0 (2026-12-15)

- Upstream released `v0.6.0` (`7968b2fa`, 2026-12-14), 892 commits after
  `4328526e`, the base of the fork's `combined` (`a8c1f6e8`). The watcher had
  this package as a `manual` 9999 entry, so nothing flagged it; the entry now
  follows upstream's GitHub releases with `policy = "live"` and the baseline is
  the release `combined` sits on (`0.6.0`).
- Port, done in a separate worktree of the source checkout
  (`git -C /home/edo/Downloads/DownloadManager worktree add -b combined-v0.6.0
  <overlay>/.portage-tmp/mdm-port v0.6.0`, then `git cherry-pick --no-commit
  a8c1f6e8`): 18 of the commit's 47 files conflicted (37 hunks in
  `crates/engine/src/download.rs`, 35 in `i18n/en.tsv`). Result: one commit
  `d145d1ab` on local branch `combined-v0.6.0`. The source checkout itself was
  not touched: `combined` stays at `a8c1f6e8` with 20 files of uncommitted work
  dated 2026-11-19 (Usenet download changes, `unix.rs`, `browsers.rs`, a
  `tools/extension/pack.py`), which was NOT ported.
- How Combine networks sits in 0.6.0: plain HTTP(S) downloads on a server that
  takes ranges, and a video that comes as one file, use every ticked network
  (each gets the wanted connections, 128 in all at most; the live connection
  count of #2687 is kept per network in `wanted.rs`). FTP, the browser-like
  connection, a server without ranges, videos in pieces, galleries, files
  picked from a remote ZIP and requests that are no connection's own use the
  first usable network. The fork's Linux clipboard fix was dropped: upstream
  has its own (#2444). `/show networks` and `/show usenet` open the two
  windows. Catalogs (`i18n/en.tsv`, 87 `.po` files) were regenerated with
  `tools/i18n/extract.py`, changelog entries are `changes/combined*.md`.
- Port checks: `cargo check --workspace --all-targets`, clippy as upstream's CI
  runs it, `cargo fmt --check` and the i18n/changelog/lint tools pass.
  `cargo test --workspace --no-fail-fast`: 3305 passed, 1 failed, 53 ignored;
  the failure (`chrome::tests::linux_menu_at_the_bottom_right_stays_on_the_monitor`,
  an egui "Dropped TexturesDelta" panic) is the same on a pristine `v0.6.0`
  export on this host and goes away with `DISPLAY` unset. Re-run afterwards
  from the committed tree with `DISPLAY` and `WAYLAND_DISPLAY` unset:
  `cargo clippy --locked --workspace --all-targets -- -D warnings` exit 0, and
  `cargo test --locked --workspace --no-fail-fast` 3306 passed, 0 failed,
  53 ignored.
- Ebuild (`9999`), following `tools/extension/pack.ps1` and
  `tools/installer/build-linux.sh` at 0.6.0: the extension also carries
  `popup-ui.js` and `popup-downloads.js`; the Chromium folder drops
  `_locales/si`; manifests (now `"version": "0.0.0"` in the repo) are stamped
  with `tools/release/version.py get addon` (and `addon_name` as Chromium's
  `version_name` for a pre-release), run with `${EPYTHON}` from
  `python-any-r1`; the one-colour tray icon is installed as
  `hicolor/scalable/apps/misterdownloadmanager-symbolic.svg`; the desktop
  entry gained `StartupWMClass` and `Keywords`. No new native dependency
  (`yeslogic-fontconfig-sys` is only reached on Windows and macOS), same four
  programs, `rust-version` still 1.98, `nmhost --package-manifests` unchanged.
  This ebuild FAILS against the old `combined` (no `version.py`), so it must
  land together with the fork's push.
- Published 2026-12-15 on the user's go-ahead. The fork's old tip is kept as
  the annotated tag `combined-pre-0.6.0` (`a8c1f6e8`); `combined` was then
  force-pushed to `d145d1ab` with
  `git push --force-with-lease=combined:a8c1f6e8 firesand combined-v0.6.0:combined`
  from the source checkout (GitHub accepts the push from the shallow clone).
  That checkout has no git identity configured, so `git tag -a` needs
  `GIT_COMMITTER_NAME`/`GIT_COMMITTER_EMAIL` taken from the port commit.
  Afterwards `ebuild ... clean unpack` with no override fetched `d145d1ab`
  from GitHub. The checkout's own local `combined` still sits at `a8c1f6e8`
  under the uncommitted work, so it has diverged from `firesand/combined`.
- Build from the local branch: `EGIT_OVERRIDE_REPO_FIRESAND_MISTERDOWNLOADMANAGER=file:///home/edo/Downloads/DownloadManager
  EGIT_OVERRIDE_BRANCH_FIRESAND_MISTERDOWNLOADMANAGER=combined-v0.6.0
  DISTDIR="$PWD/.distfiles" PORTAGE_TMPDIR="$PWD/.portage-tmp" ... ebuild ... clean install`.
  The source checkout is a SHALLOW clone (root `515cd55d`), so git-r3 fetching
  from it into a fresh store dies with "rejected ... because shallow roots are
  not allowed to be updated" / "not a valid SHA1"; the store under
  `.distfiles/git3-src` already holds the fork's full history from GitHub and
  accepts the fetch. Image: 83 files, NEEDED of the four programs unchanged,
  only the pre-stripped QA notice.
- From the image with `MDM_DATA_DIR` set: `misterdownloadmanager-cli get
  https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.6.tar.xz --combine
  eno2,wlp0s20f3` saved 140 MB in 2.0 s (91.1 MB Ethernet, 49.0 MB Wi-Fi, 8
  connections each), SHA256 as published; `--adapter eno2` 3.0 s,
  `--adapter wlp0s20f3` 5.5 s; `--combine eno2,nosuchif0` leaves the missing
  adapter out and completes. Do NOT use `proof.ovh.net/files/100Mb.dat` as the
  test file: after one 16-connection run it stopped answering this address
  altogether (plain curl included), which first looked like a stall in the
  port (85 of 100 MB, `connections: 0`).
- Windows, on `Xvfb :97` under `dbus-run-session --` with scratch `HOME` and
  `MDM_DATA_DIR`, captured with `import -display :97 -window root`: the main
  window, `/show networks` (the shared table header with Network, Address,
  Speed, Used, Limits; eno2 and Wi-Fi ticked) and `/show usenet` draw as
  expected, no panic. In a script that starts Xvfb in the background, `wait`
  must name the app's PID: a bare `wait` also waits for Xvfb and never returns.
- NOT done here: a Usenet download against a real news server and a download
  started from the window with Combine networks on.
- Real `emerge` (the user, from merged main, 2026-12-15):
  `emerge -1av net-misc/misterdownloadmanager` merged at `d145d1ab`, compile
  9m 28s, 83 files, `mdm-cli 0.6.0`, both extension manifests stamped 0.6.0,
  no missing libraries, only the pre-stripped QA notice.
- Licence re-check after both source builds (the `license` field of every
  crate under `work/cargo_home/gentoo*`, plus upstream's ATTRIBUTION.md diff):
  - `media-gfx/opencadstudio` was missing `LGPL-3+`: the application compiles
    in `bim-drawing` and `bim-drawing-ifc` (OpenAEC-Foundation/open-bim-drawing,
    LGPL-3.0-or-later). v2026.49's lockfile already had them, so the gap
    predates 2026.51 and is also in PR #47's 2026.49 ebuild. Added to
    `2026.51` and `9999`.
  - `net-misc/misterdownloadmanager`: every crate expression of the 0.6.0
    build is covered. 0.6.0 embeds browser logos
    (`crates/app/assets/browsers/SOURCES.txt`): browser-logos' set is MIT,
    Zen's and Helium's GPL-3.0, Floorp's MPL-2.0, Thorium's BSD-3-Clause,
    LibreWolf's and Waterfox's repositories state no licence. `GPL-3` added
    and the comment names them.
- `opencadstudio-9999` was not built in full after the vendoring change, but
  `ebuild ... clean unpack` at upstream `cb23ac3cc` passes: 857 crates in
  `gentoo`, 535 in `gentoo-lisp`, and the plugin's `.cargo/config.toml` is
  written.
- `net-misc/fluxcast/fluxcast-9999.ebuild` still named
  `fluxcast-0.2.8-portable-fixes.patch`, which was removed when 0.2.9 rebased
  the patch (only `fluxcast-0.3.0-portable-fixes.patch` exists), so the live
  ebuild could not prepare its sources. Fixed the same day on branch
  `claude/fluxcast-9999-patch-name`: it now names the 0.3.0 patch, and
  `ebuild ... clean install` passes at upstream `518a2c68` (`dev`, identical
  to `v0.3.2`; 494 files like the 0.3.2 image). Every bump that renames the
  patch must change the name in `9999` too; pkgcheck does not notice a
  `PATCHES` entry whose file is gone. Left as it is: the live ebuild has no
  version rewrite, so its build reports `dev` and its metadata says 0.1.5
  (upstream's stale `pyproject.toml` version).
- Other manual/live entries looked at once: `sys-kernel/kernelsmith` has no
  tag and its HEAD is still 2026-10-27; `sys-power/asusctl` and
  `sys-power/supergfxctl` are left to the open PR #31.

## Upstream audit (2026-12-17)

- Branch `claude/upstream-updates-2026-12-17` off `main` `7cd620c`. The watcher
  (nvchecker 2.20, run locally) reported 7 deltas, all updated (zero held
  items). The manual, snapshot and live entries had not moved: Unigine's page
  still says 1.1, `sys-kernel/kernelsmith` HEAD is still 2026-10-27,
  upstream Mister Download Manager's newest release is still `v0.6.0`,
  OpenCADStudio's `v2026.51`; `app-emulation/linuxmameui`'s upstream
  repository still answers 404, so it cannot be compared;
  `sys-power/asusctl`/`supergfxctl` stay with the open PR #31.
  - `app-misc/chatgpt-desktop`: `26.1212.21740` -> `26.1212.42035` (both debs matched the APT index; bundled browser engine `159.0.8154.59` -> `159.0.8154.108`; same 3037/3038 files, 33/34 ELF objects, NEEDED, GLIBC_2.28 floor; `.node` modules and libvips byte-identical; smoke launch OK).
  - `app-misc/claude-desktop`: `19.9903.1` -> `19.28495.1` (both debs matched the APT index; Electron stays `45.7.0`, bundled Claude Code CLI `2.1.345` -> `2.1.347`; same 105 files, 14 ELF objects, Depends, NEEDED, GLIBC_2.34 floor; staged, not launched).
  - `app-misc/comfy-desktop`: `1.2.5` -> `1.3.0` (`BUILD_ID="261215j6adxhuvh"`, SHA512 matched the ToDesktop feed; despite the minor-version step only `app.asar`, `resources/lib/git_operations.py` and the changelog differ: 1460 files, Electron 45.3.2, floor 2.28, same `libpython3.so` QA notice; smoke launch OK).
  - `app-misc/grok-bot`: `1.11.2` -> `1.11.3` (`GROK_BOT_BUILD="54b433c79d03a12404eb11ca3cb74992591d2e8a"`; both debs matched the APT index; same 127 files, 17 ELF objects, Electron 43.8.9, GLIBC_2.34; smoke launch OK).
  - `app-misc/unsloth-desktop`: `0.1.934_beta` -> `0.1.935_beta` (GitHub digest matched, same 14 files, floor 2.34; not launched).
  - `media-gfx/photon-studio`: `0.1.88` -> `0.1.91` (`FLATPAK_COMMIT` `0b8bd41c...`; no vendor checksum, the download's MD5 equals the server's ETag; same 410 Flatpak files / 175 image files, Electron 44.5.1, the 46 `dist/models` files and both licence file sets unchanged, floor 2.35; `app.asar` gains 24 translation catalogues in `dist-electron/photon-i18n`; CLI says 0.1.91; smoke launch OK).
  - `games-util/goverlay`: `2.0` -> `2.1.1` (96 commits: one `bgmod` launch command for all games, gamepad navigation, MAKO 5.5, DLSS-NR 0.1.1; Makefile install rules, licence files and the prebuilt-object set unchanged; no new hard dependency: gamepad support dlopens `libSDL2-2.0.so.0` (already required, evdev/joystick fallback) and `libXtst.so.6` for its mouse pointer, and WebP covers go through `dwebp`, `magick`/`convert` or `ffmpeg`, so `x11-libs/libXtst` and the WebP tools became `optfeature` lines; other new external commands are `pgrep` and `xdg-open`; image = the installed 2.0's 199 files plus two icons; NEEDED of the five programs unchanged; desktop entry and AppStream validate; GUI start OK; `FEATURES=test` 210 of 210 with 2.0 still installed).
- goverlay's logic tests and an installed goverlay: `FindMasterBGModDir` tries
  the system locations first, so bgmod under test takes the host's
  `/usr/libexec/bgmod` as master, overwrites itself with it and re-executes the
  OLD binary. Unpatched 2.1.1 fails 32 of 210 tests on this host; with the 2.0
  patch (guard on `GOVERLAY_TEST=1`) 5 still failed, because 2.1's new tests
  start bgmod with an explicit `HOME`+`PATH` environment that drops the
  variable. The patch now also recognises the sandbox by its
  `goverlay_test_<n>` HOME. Proof of cause before touching the patch: the same
  test binary passes 210 of 210 under
  `bwrap --dev-bind / / --bind <empty dir> /usr/libexec`. So a goverlay bump
  must run `FEATURES=test` while the previous version is still installed; a
  clean CI host would never show this.
- Upstream's new `test-tzguard` target is NOT in `src_test`: it expects a probe
  built without the timezone guard to crash on a malformed TZ file, but with
  FPC 3.2.2 the probe spun forever in 8 of 9 runs (one exit 216), and the
  script has no timeout; inside `ebuild ... test` it hung until killed.
- Scratch-tree trap: upstream's Makefile rebuilds `bgmod-uninstaller` only when
  `bgmod-uninstaller.lpr` or `tzguard.pas` change, so after patching
  `bgmod_resources.pas` a plain `make test-logic` reuses the stale helper and
  reports two phantom uninstaller failures. Delete the binary first.
- Looking for new run-time needs of a source build: my first pass grepped one
  unit for `LoadLibrary` and a fixed list of process helpers, and missed
  `libXtst` (in `gamepad_nav.pas`) and the `TryTool('dwebp', ...)` chain.
  What found them: diff every `'lib*.so*'` literal between the two releases,
  and intersect the NEW string literals with the commands on PATH
  (`command -v`, then `qfile`). Most hits are noise (`free`, `realpath` as
  libc imports, launcher names that are only compared), so read each one.
- A minor-version step need not mean a new layout: `comfy-desktop` 1.3.0
  differs from 1.2.5 in two files and the changelog.

## Upstream audit (2026-12-20)

- Branch `claude/upstream-updates-2026-12-20` off `main` `a149cfb`. The watcher
  (nvchecker 2.20, run locally) reported 8 deltas. Seven are bumped here; the
  eighth, Mister Download Manager 0.6.1, has its own section below. The manual
  entries had not moved: Unigine's page still says 1.1,
  `sys-kernel/kernelsmith` HEAD is still 2026-10-27 with no tag,
  `app-emulation/linuxmameui`'s upstream repository still answers 404;
  `sys-power/asusctl`/`supergfxctl` stay with the open PR #31, which GitHub now
  reports as conflicting with `main`.
  - `app-emulation/hbmame`: `0.289.6` -> `0.289.8` (commit `7360792a44f11391b38fa6b54166fb0211afccf7`, "Files for 289.8"; `BARE_VERS` still 0.289). Upstream moved its CPS sources: `src/hbmame/video/cps1.cpp` -> `drivers/cps1_v.cpp`, `video/cps2.cpp` -> `drivers/cps2_v.cpp`, `includes/cps2.h` -> `drivers/cps2.h`, so all three patches failed with "can't find file to patch". Each defect is still in the moved file (`m_unknown1..3` under `MAME_DEBUG`, no `input.h` include, `CPS1config` without `bootleg_kludge`), so the patches were regenerated against the new paths and renamed `hbmame-0.289.8-*`. LTO build (global `USE=lto`, about 13 minutes beside a cargo test run): two compiler-warning QA notices, the bundled-zlib ODR one and `plib::normal_distribution_t<double>::m_buf` used uninitialized in the netlist library (MAME 0.289's own builds show that second one too, plus an ODR notice in `z80scc.cpp`); `-version` says `0.289.8 (automated)`, 9921 machines, `-validate sf2|ssf2|dino` exit 0, no missing libraries. The first two patches only matter with `MAME_DEBUG` (`USE=debug`), which was not built in full; instead each file was compiled alone with the build's own flags plus `-DMAME_DEBUG -fsyntax-only` (`make -s -f capcom.make config=release64 --eval 'pv: ; @echo $(CXX) $(ALL_CXXFLAGS)' pv` in `build/projects/sdl/hbmame/gmake-linux` prints them): patched files pass, the unpatched text fails on the three undeclared members and on the incomplete `input_manager` type.
  - `app-misc/chatgpt-desktop`: `26.1212.42035` -> `26.1215.41732` (both debs matched the APT index; bundled browser engine `159.0.8154.108` -> `159.0.8154.113`; 13 new files, all documentation or `.d.ts`; same 33/34 ELF objects, NEEDED, GLIBC_2.28 floor; the postinst differs only in the re-exported APT signing key, same key id, which the ebuild does not install; smoke launch OK).
  - `app-misc/claude-desktop`: `19.28495.1` -> `19.39161.4` (both debs matched the APT index; Electron stays `45.7.0`, bundled Claude Code CLI `2.1.347` -> `2.1.349`; same 105 files, 14 ELF objects, Depends, NEEDED, GLIBC_2.34 floor; the four `hidden-gpu-drivers` placeholders are installed; staged, not launched).
  - `app-misc/grok-bot`: `1.11.3` -> `1.13.1` (`GROK_BOT_BUILD="18375552e40bd4e76c99b1e8d21b82c39d0a7ba6"`; both debs matched the APT index). NOT a plain rename, see below. Electron stays 43.8.9, 127 files, external NEEDED and GLIBC_2.34 floor unchanged; smoke launch OK.
  - `app-misc/unsloth-desktop`: `0.1.935_beta` -> `0.1.939_beta` (GitHub digest matched; same 14 files, only the program and `install.sh` differ: uv cache repair, torch 2.14 on aarch64, ROCm 10; floor 2.34; not launched).
  - `dev-util/grok-build-bin`: `2.0.21` -> `2.0.25` (both decoded binaries matched the feed's `agent-host-<ver>-linux-<arch>.sha256`; `grok 2.0.25 (d45bc0d81417, public 1.0.116) [unified]`; runtime 386 MiB with node 22.24.0 and deno 2.9.6, NEEDED glibc/libstdc++/libgcc_s/zlib, GLIBC_2.28; `Latest disabled` in the bwrap root).
  - `media-gfx/photon-studio`: `0.1.91` -> `0.1.93` (`FLATPAK_COMMIT` `d73c37e6...`; no vendor checksum, the download's MD5 equals the server's ETag; same 410 Flatpak files / 175 image files, 6 changed, Electron 44.5.1, the 46 `dist/models` files and both licence file sets unchanged, floor 2.35 for what the ebuild installs; CLI says 0.1.93; smoke launch OK).
- Grok Bot 1.13.1 ships two new native parts and drops five `sand-*.node`
  addons:
  - `resources/helpers/cursorsandbox` ("Sandboxing helper for Everysphere
    shell-exec"), which the local execution daemon runs commands through.
    Tested from the image with a policy file
    `{"sandbox":{"type":"workspace_readwrite","cwd":"<dir>"}}` and
    `--policy <file> --preflight-only -- /bin/true`: exit 0 here, with
    user namespaces (newuidmap/newgidmap), Landlock ("ruleset fully enforced",
    effective ABI 9 of the kernel's 11) and seccomp. Its own messages say it
    refuses to continue when Landlock ABI 3 is missing, so the ebuild inherits
    `linux-info` with `CONFIG_CHECK="~SECURITY_LANDLOCK"`. With
    `CURSOR_SANDBOX_LINUX_BACKEND=bubblewrap` it runs `/usr/bin/bwrap`, and
    without one it exits 2 ("no root-owned executable 'bwrap' was found on
    PATH"): `sys-apps/bubblewrap` is an `optfeature`.
  - `@anysphere/auth-linux` ("Linux TPM 2.0 (/dev/tpmrm0) DPoP hardware enclave
    provider"), NEEDED glibc only. The main process asks `isAvailable()` and
    otherwise creates a software key (`protection:"software"`), so it is not a
    dependency; `pkg_postinst` mentions the `tss` group.
- Audio libraries (done the same day, on the maintainer's request, as two extra
  commits): `app-emulation/mame` and `app-emulation/hbmame` linked
  `libpulse.so.0` and `libpipewire-0.3.so.0` without declaring them. MAME's
  build scripts enable PulseAudio on Linux unconditionally (a build without
  libpulse fails) and PipeWire whenever `pkg-config --exists libpipewire-0.3`
  succeeds (automagic). Both ebuilds now have `pipewire` and `pulseaudio` USE
  flags, as ::gentoo's `games-emulation/mame` does, with
  `NO_USE_PIPEWIRE`/`NO_USE_PULSEAUDIO` set from them and
  `media-video/pipewire` / `media-libs/libpulse` behind them. `pulseaudio` is a
  global flag; `pipewire` is not in `use.desc`, so both `metadata.xml` files
  describe it (pkgcheck's `UnknownUseFlags` caught the omission). PortAudio
  stays as it was: MAME builds its bundled copy against ALSA, no external
  library. `mame` became `0.289-r2`; `hbmame-0.289.8` was not yet in `main`, so
  it has no revision bump.
  - Builds (LTO): `hbmame` with both flags on has the same NEEDED list as
    before; with both off it links neither library and `-showusage` offers
    `sdl, portaudio or none`; `mame-0.289-r2` with this machine's flags
    (`pipewire`, and `-pulseaudio` from `make.conf`) links PipeWire only, has
    the same 2336 files as the installed `-r1` and offers
    `sdl, portaudio, pipewire or none`. A two-second run of the ROM-less `pong`
    works with `-sound pipewire` and `-sound sdl`; `-sound pulse` prints
    "Value pulse not supported for option sound - falling back to auto".
    Not built: `mame` with `pulseaudio` on or with both off.
  - So the maintainer's own MAME changes at the next rebuild: it had linked
    PulseAudio against the global `-pulseaudio`, and no longer does. The
    default output does not change: with no `-sound` option both the installed
    `-r1` and the staged `-r2` print "Audio: Driver is alsa" (SDL). The
    installed `-r1` offers `sdl, portaudio, pulse, pipewire or none`.
  - Other users: Gentoo's desktop profiles enable both flags
    (`targets/desktop/make.defaults`), so they build what they built before;
    a profile with neither flag now gets SDL and PortAudio output only, where
    PipeWire used to be picked up whenever it was installed.
  - `.portage-tmp/audit-tools/mame-audio-builds.sh` runs that matrix and saves
    each build's NEEDED list under `out/`.
- Tools: the scratchpad was wiped by a reboot again, so the audit helpers now
  live in `.portage-tmp/audit-tools/` (git-ignored, durable): the nvchecker
  venv, `gate.sh` (the CI lint gate, with a saved baseline per run under
  `out/`), `build.sh` (emerge-like scheduling and a timeout), `debx.sh`,
  `cmp.sh`, `elfscan.py`/`elfdiff.py`, `asar.py` (ls/cat/grep) and the
  download manager's `mdm-verify.sh`/`mdm-build.sh`.

## Mister Download Manager on upstream 0.6.1 (2026-12-20)

- Upstream released `v0.6.1` (`1783656c`, 2026-12-20), 74 commits after
  `v0.6.0`. The watcher's `live` entry flagged it, as intended since 12-15.
- Port, in a separate worktree of the source checkout
  (`git fetch --depth=1 origin tag v0.6.1`, then
  `git worktree add -b combined-v0.6.1 <overlay>/.portage-tmp/mdm-port v0.6.1`
  and `git cherry-pick --no-commit d145d1ab`): only the catalogs conflicted
  (`i18n/en.tsv`, `mdm.pot`, 86 `.po` files). They were taken from 0.6.1 and
  regenerated with `tools/i18n/extract.py` (3580 texts, the same 178 added
  rows as on 0.6.0). The other 53 files of the commit merged by themselves, and
  `git range-diff v0.6.0..d145d1ab v0.6.1..<port> -- . ':!i18n' ':!Cargo.lock'`
  shows no difference outside the commit message, so the fork's own changes are
  the same on both releases. `Cargo.lock` is 0.6.1's plus `mdm-usenet`, whose
  entry had to carry the new workspace version before `--locked` worked.
  Result: one commit on local branch `combined-v0.6.1`. The source checkout's
  working tree (20 changed files) and its local `combined` (`a8c1f6e8`) were
  not touched.
- Port checks, with `DISPLAY` and `WAYLAND_DISPLAY` unset: `cargo fmt --all
  --check`, `cargo clippy --locked --workspace --all-targets -- -D warnings`
  and `cargo test --locked --workspace --no-fail-fast` (3391 passed, 0 failed,
  56 ignored; the fork's `tests/networks.rs` and `mdm-usenet` suites ran).
  Upstream's script checks pass too: `extract.py --check`, `po.py check`,
  `version.py check` (0.6.1), the `tools/release`, `tools/ci` and `tools/i18n`
  unit tests, `reviewed_guard.py --base v0.6.1`.
- What 0.6.1 changes for packaging: nothing in the ebuild.
  `tools/installer/build-linux.sh` and `tools/extension/pack.ps1` are unchanged,
  the extension changes are translations plus three scripts the ebuild already
  copies, `rust-version` stays 1.98, `ATTRIBUTION.md` and the browser-logo
  sources are unchanged. `accesskit`, `accesskit_consumer` and
  `accesskit_android` now come from a git fork (`anefzaoui/accesskit`, one
  Android change); the live ebuild vendors git sources at unpack by itself.
  No new external program: the only new `Command::new` calls start the app
  itself in tests, and `yt-dlp` is already an `optfeature`.
- Building the ebuild from the local branch first died in `git-r3` ("shallow
  roots are not allowed to be updated"): the store under `.distfiles/git3-src`
  had the fork's history up to 0.6.0 only, and the checkout's `v0.6.1` is a
  one-commit shallow root. Fetching upstream's tag with full history straight
  into the store fixed it:
  `git --git-dir=.distfiles/git3-src/firesand_misterdownloadmanager.git fetch https://github.com/anefzaoui/misterdownloadmanager.git '+refs/tags/v0.6.1:refs/tags/v0.6.1'`.
- Ebuild built from the local branch (`.portage-tmp/audit-tools/mdm-build.sh
  combined-v0.6.1`, i.e. the two `EGIT_OVERRIDE_*` variables and
  `DISTDIR=$PWD/.distfiles`): the build tree's HEAD is the port commit, cargo
  finished in 11m 54s, image 83 files with the same file list as the installed
  0.6.0 build, `mdm-cli 0.6.1` and `misterdownloadmanager-mcp 0.6.1`, the
  Chromium manifest and the Firefox `.xpi` both stamped 0.6.1, NEEDED of the
  four programs unchanged, no missing library, only the pre-stripped QA notice.
- Licences: `Cargo.lock` at 0.6.1 lists the same 1002 packages and versions as
  at 0.6.0 (the three accesskit crates changed source only, still
  `MIT OR Apache-2.0`), and the port adds `mdm-usenet` as before, so `LICENSE`
  stays as it is.
- From the image with `MDM_DATA_DIR` set:
  `misterdownloadmanager-cli get https://cdn.kernel.org/pub/linux/kernel/v6.x/linux-6.6.tar.xz --combine eno2,wlp0s20f3`
  saved 140 MB in 2.6 s (95.0 MB Ethernet, 38.6 MB Wi-Fi), SHA256 as
  published; `--adapter eno2` 3.6 s; `--combine eno2,nosuchif0` leaves the
  missing adapter out and completes. On `Xvfb :97` the main window,
  `/show networks` (Network, Address, Speed, Used, Limits; Wi-Fi and Ethernet
  ticked, tailscale0 listed) and `/show usenet` draw without a panic;
  captures are in `.portage-tmp/mdm-shots/0.6.1-*.png`.
- NOT done: a Usenet download against a real news server, a download started
  from the window, and a real `emerge` from the pushed fork.
- Published 2026-12-20 on the maintainer's go-ahead. The fork's previous tip
  is kept as the annotated tag `combined-pre-0.6.1` (`d145d1ab`); `combined`
  was then moved to the port (`6570fcdf`) with
  `git push --force-with-lease=combined:d145d1ab... firesand combined-v0.6.1:combined`
  from the source checkout (GitHub again accepted the push from the shallow
  clone). Afterwards `ebuild ... clean unpack` with no override fetched
  `6570fcdf` from GitHub (`version = "0.6.1"`, 982 crates vendored). The
  checkout's own local `combined` still sits at `a8c1f6e8` under the
  uncommitted work.

## Upstream audit (2026-12-22)

- Branch `claude/upstream-updates-2026-12-22` off `main` `57bd702`. The watcher
  (nvchecker 2.20, run locally) reported 9 deltas, all bumped here. The manual
  entries had not moved: Unigine's page still says 1.1,
  `sys-kernel/kernelsmith` HEAD is still 2026-10-27 with no tag,
  `app-emulation/linuxmameui`'s upstream repository still answers 404,
  asusctl's newest release is still 6.5.0 (its `v1.0.0`/`v1.0.1` tags are from
  2020) and supergfxctl's is 5.2.7; PR #31 still conflicts with `main`.
  - `net-wireless/hcxdumptool` & `net-wireless/hcxtools`: `8.1.0` -> `8.1.1`
    (both tarballs matched the release digests). Security-relevant: the release
    only adds length checks against global buffer overflows in the 802.11
    frame parsers (`process80211*` in hcxdumptool, hcxnmealog and
    hcxpcapngtool). hcxdumptool's README raises the oldest supported kernel
    from 5.15 to 6.1 with no matching code change; `DEPEND` follows it
    (`>=sys-kernel/linux-headers-6.1`). The hcxtools elog said "hcxpcapngtool
    8.1.0 emits ..." and now says "Since 8.1.0 ...". Same 14 and 12 image
    files and the same NEEDED as 8.1.0, no QA notice. Round trip of hashcat's
    example `WPA*01` line through `hcxhash2cap` and `hcxpcapngtool` gives the
    same output in 8.1.0 and 8.1.1. `hcxhashtool --show-vendor` wants a full
    12-digit MAC in both versions (a 6-digit prefix answers "wrong MAC
    format"). Neither package is installed on this machine.
  - `games-util/dlss-updater`: `5.2.1` -> `5.3.0` (`FLATPAK_COMMIT`
    `6efd24ec...`, Flatpak and Flet client tarball matched their GitHub
    digests). `flet.version` in the
    PYZ still says Flet `1.1.4` (Flutter 3.47.9), so `FLET_PV` stays and the
    client tarball is the same file under a new name; `flet_desktop` still
    reads `FLET_VIEW_PATH`; `dlss_updater.version` says 5.3.0. Same 206
    Flatpak files, same 323 PyInstaller archive entries; the PYZ lost
    aiosqlite and aiofiles (2176 -> 2163 modules). The V5.3.0 TAG still says
    5.2.1 and its `release_notes.txt` stops at 5.2.1, so the installed notes
    miss this release (the metainfo file has them). Same 61 image files as the
    installed 5.2.1; desktop entry and metainfo validate. Smoke launch OK with
    a scratch HOME and `FLET_VIEW_PATH` set to the image's `flet` directory:
    the bundled client starts and `~/.flet/bin` stays empty (no download).
  - `app-misc/chatgpt-desktop`: `26.1215.41732` -> `26.1215.61830` (both debs
    matched the APT index; same 3050/3051 files, control and scripts; 23 files
    differ: the asars, `codex`, `codex-code-mode-host` and the bundled plugins;
    browser engine stays `159.0.8154.113`; same 33/34 ELF objects, NEEDED,
    GLIBC_2.28 floor; smoke launch OK).
  - `app-misc/claude-desktop`: `19.39161.4` -> `19.39161.7` (both debs matched
    the APT index; only `app.asar`, `ion-dist.asar` and the `smol-bin` image
    differ; bundled Claude Code CLI `2.1.353` -> `2.1.354`; same 105 files, 14
    ELF objects, NEEDED, GLIBC_2.34 floor; staged, not launched).
  - `app-misc/grok-bot`: `1.13.1` -> `1.14.0`
    (`GROK_BOT_BUILD="ca06e62d39cec89bf1a79e14035cdf8ff12a959e"`; both debs
    matched the APT index). 127 files; `@anysphere/auth-linux` moved its
    loader from `src/targets/*.cjs` to `dist/targets/*.js`; the Electron
    binary and `cursorsandbox` are byte-identical to 1.13.1; same 14 ELF
    objects, NEEDED, GLIBC_2.34 floor. The helper's preflight exits 0 from the
    image; smoke launch OK.
  - `app-misc/unsloth-desktop`: `0.1.939_beta` -> `0.1.940_beta` (GitHub
    digest matched; same 14 files, only the program and `install.sh` differ:
    uv 0.14 and newer reject AMD's ROCm wheels, so the installer keeps its own
    pinned uv; floor 2.34; not launched).
  - `media-gfx/photon-studio`: `0.1.93` -> `0.1.94` (`FLATPAK_COMMIT`
    `26d7f894...`; MD5 equals the server's ETag; same 410 Flatpak files / 175
    image files, 4 changed: `app.asar`, the CLI, its `version.json` and the
    Flatpak manifest; Electron 44.5.1, the 46 `dist/models` files and both
    licence file sets unchanged; smoke launch OK).
  - `media-gfx/opencadstudio`: `2026.51` -> `2026.52` (tag `v2026.52` ->
    commit `a9f1cba7`), `USE=lisp`. Builds with the ebuild as it was. What
    changed around it: `plugin.toml` declares API 81 (was 66) and a new
    `LSPRESUME` prefix; `stage-bundled.sh` is unchanged; the two lockfiles pin
    the SAME winit/dpi again (the 2026.51 split is gone), but the separate
    vendor directory stays because nothing keeps them in step; six new
    vendored crates (`cad-mesh`, `cad-nurbs`, `solidcore-blend`, `-failure`,
    `-offset`, `-sweep`), all Apache-2.0; highest `rust-version` still
    serial_test's 1.93.1; `opencaddocument` (`d3f38625`) and `acadrust`
    (`c5af96ad`) are the same commit in both lockfiles. The plugin LIBRARY now
    links `libwayland-client.so.0`: `rfd` became an unconditional dependency
    so that `getfiled` can open the system file dialog (`dev-libs/wayland` is
    already in RDEPEND). No new `lib*.so` literal in the project sources.
    The build still ends with "QA Notice: Pre-stripped files found" for the
    plugin's two objects, as 2026.51's did. That is THIS MACHINE, not the
    package: `/etc/portage/make.conf` sets
    `RUSTFLAGS="-C target-cpu=x86-64-v3 -C strip=symbols -C opt-level=2"`, and
    on the rustc line it comes after the `-C strip=none` that cargo.eclass
    adds, so every Rust binary built here is stripped by rustc. The plugin's
    workspace has no `strip` setting at all (only the application's
    `[profile.release] strip = true`, which the eclass's `strip=none` would
    override on a stock machine). An entry for the plugin in `QA_PRESTRIPPED`
    was written and then taken out again for that reason; the existing entries
    for the main binary are left as they were. The licence files `LICENSE` and
    `THIRD_PARTY.md` are identical to 2026.51's, and the 52 new files under
    `assets/` are the project's own icons. Verified: same 14 image files as
    the installed 2026.51;
    `--serve` prints `Loaded plugin: OpenCAD LISP & IDE (opencad.lisp_and_ide
    0.6.0)`, the `entmake` request answers `"added":1` and lists one Line,
    and the `/nonexistent` control answers `Unknown command`; GUI start OK;
    desktop entry and AppStream validate; hunspell patch applies. Build about
    25 minutes beside the other work. `USE=-lisp` was not rebuilt.
- New helper kept in `.portage-tmp/audit-tools/`: `pyz.py`
  (`info|ls|car|consts|grep`, run with the Python minor the binary bundles:
  `python3.14 -I pyz.py consts <binary> flet.version`) and `debpair.sh
  <workdir> <old.deb> <new.deb>` (extract both, file/control/ELF diff).
- Gates: `.github/tests` 8/8; the local lint gate exits 0 with the same 18
  finding blocks as untouched `main`; `nvcmp --newer` is empty after the
  baselines moved.
- Not tested: a real `emerge` of any of the nine, arm64 builds, Claude
  Desktop and Unsloth launches.

## New package: gui-terms/kwi (2026-12-23)

- Added `gui-terms/kwi` `0.3.0` (new `gui-terms` category) for
  https://github.com/KDE/kwi, a mirror of https://invent.kde.org/utilities/kwi.
  ::gentoo, GURU and the other enabled overlays do not have it. The KDE team's
  `gentoo/kde` overlay (not enabled here) has `gui-terms/kwi` 0.2.0 and 9999;
  this ebuild is a port of that one under the same name. Drop EDORP's copy once
  `gentoo/kde` or ::gentoo is current.
- STATUS (2026-12-24): built, tested, merged on this machine with `app kpart`
  and launched from /usr/bin. `app kpart`, `app -kpart` and `-app kpart` all
  build with the host's LTO flags and no QA notice (libghostty-vt 1.1.0,
  kirigami-app-components 1.1.1, Qt 6.12.1, KF 6.33). Tests 27/27 in 31 s.
- `files/kwi-0.3.0-configgui-as-needed.patch`: `libkwi-terminal` links
  `libKF6ConfigGui` only for the QColor hooks its constructor registers, so
  `--as-needed` dropped it and `terminalcolorstest` failed 2 of 4. The `kwi`
  binary links ConfigGui itself and was never affected. Not fixed on upstream
  master; recheck on every bump.
- `src_configure` gives the tests a D-Bus session bus without service
  directories. On the normal one they start the host's `xdg-desktop-portal`,
  which outlives them and holds ctest's output pipe open: five tests then time
  out although every assertion passed.
- Launch check without touching the desktop: `kwin_wayland --virtual` with a
  scratch HOME and XDG_RUNTIME_DIR, `spectacle -b -n -f` inside it. Window,
  tabs, splits, resizing, truecolor and emoji work.
- In that isolated session (empty HOME, Liberation Mono) Han characters showed
  as boxes in Kwi AND in Konsole, and drew with `WenQuanYi Zen Hei Mono`. Cause
  not diagnosed; nothing points at the package. Kwi 0.3.0 does not join Arabic
  letters, Konsole does.
- The tests ran through `ebuild` as a normal user, not under a root `emerge`
  with `network-sandbox`. `kpartplugintest` covers loading the KPart.
- Source: `mirror://kde/stable/kwi/0.3.0/kwi-0.3.0.tar.xz`, signature good
  (Eike Hein, `B3DDDB9F432544A89CF89C573E7B50C5FC57EE47`, key taken from KDE's
  sysadmin/release-keyring), contents identical to tag `v0.3.0`.
- Differences from `gentoo/kde`'s 0.2.0: libghostty-vt >= 1.1.0; `kservice`
  added (`src/ui/LinkActions.cpp` includes KService); MIT added to LICENSE (the
  two new Forge colour schemes); `test?` needs Python and `dbus-run-session`,
  which the autotests look up at configure time. `KDE_VERIFY_SIG` was dropped:
  ::gentoo's `kde.org.eclass` does not implement it, only the KDE overlay's does.
- `kconfigwidgets` is linked only by `kwipart.so`, and the app-only build never
  looks for it, so it sits under `kpart?`.
- `org.kde.union.impl` is imported only by the `+org.kde.union` style variants,
  so `kde-plasma/union` is not a dependency.
- Dolphin 26.12 and Kate's terminal plugin hardcode `kf6/parts/konsolepart`, so
  kwi's KPart does not replace Konsole there. Both desktop files declare
  `X-KDE-Shortcuts=Ctrl+Alt+T`.
- Gates: `.github/tests` 8/8; the CI pkgcheck gate exits 0 with no finding for
  this package; nvchecker reads 0.3.0 from download.kde.org.

## claude-desktop 19.56994.1 (2026-12-24)

- `app-misc/claude-desktop`: `19.39161.7` -> `19.56994.1` (both debs matched the
  APT index; Electron `45.7.0` -> `45.8.2`, bundled Claude Code CLI `2.1.354` ->
  `2.1.355`; same 105 files, control, scripts, 14 ELF objects, NEEDED and
  GLIBC_2.34 floor; `pidfd_spawnp` still an untagged weak reference). The debs
  are about 18 MB smaller: `ion-dist.asar` lost 39 MB (web assets, translations,
  one wasm file), `app.asar` 7 MB and Electron's `resources.pak` 5.5 MB. No file
  of the package itself is gone. Ebuild unchanged; emerged on GenX (amd64)
  the same day, all 135 installed files verify; running since the
  boot at 07:57 that day (its own log says 19.56994.1); arm64 only compared, not
  staged.
- Gates: `.github/tests` 8/8; the local lint gate exits 0 with no new finding.

## Upstream audit (2026-12-24)

- Branch `claude/upstream-updates-2026-12-24` off `main` `ffa280f`; the Claude
  Desktop bump above is its own commit there.
  The watcher (nvchecker, run locally, 50 of 50 entries) reported 8 more deltas,
  all bumped here. The manual entries had not moved: Unigine 1.1, kernelsmith
  HEAD 2026-10-27 without a tag, linuxmameui 404, asusctl 6.5.0, supergfxctl
  5.2.7.
  - `net-analyzer/bettercap`: `2.42.0` -> `2.43.0`. New userland USB WiFi
    drivers with embedded Ralink/Realtek/MediaTek firmware, a WiFi rogue access
    point and BlueZ-based Bluetooth modules. LICENSE gained `Clear-BSD GPL-2+ ISC
    linux-fw-redistributable`; the last one is outside the default
    `ACCEPT_LICENSE="-* @FREE"` (this machine accepts `*`, so it does not show
    here), hence `metadata/package.license/edorp-bettercap`. The firmware notices
    are installed, and
    `net-wireless/bluez` and `sys-kernel/linux-firmware` are optfeatures (the
    drivers read uncompressed firmware only). EGO_SUM rebuilt: 274 entries. The
    caplets patch applies unchanged; the caplets snapshot is still the newest.
    `/usr/local/share/bettercap` stays in the binary on purpose: it is upstream's
    extra firmware directory, after `/lib/firmware`.
    - TRAP: the first Manifest was WRONG. Portage shuffles the two
      `mirror://goproxy` hosts, and `goproxy.io` answers `golang.org/x/*`
      requests with an HTML redirect page and status 200.
      Portage recorded 41 such pages (7 zips, 34 .mod files) and `ebuild
      manifest` exited 0; only the build failed ("checksum mismatch"). Run
      `.portage-tmp/audit-tools/gosum.py <go.sum>` after every Go manifest (add
      `fix` to refetch from proxy.golang.org). None of the 162 entries shared
      with 2.42.0 was affected.
    - `TestRTL8852PowerAndFirmwareErrors` is skipped: it expects the firmware to
      be missing, but the driver also searches `/lib/firmware`, so it panics on
      a host with linux-firmware. With that directory hidden, all 16 driver
      test packages pass, this test included. An upstream test bug, not reported.
    - `>=dev-lang/go-1.25.0` added to BDEPEND (go.mod's version; QA notice).
  - `net-im/zapfast`: `0.22.1` -> `0.22.2` (832 crates, 48 git crates from the
    same 7 repositories, fastframe v0.20.0; same files and NEEDED; 2998 tests
    pass, 28 ignored). CRATES and GIT_CRATES come from the new
    `.portage-tmp/audit-tools/crates.py <Cargo.lock> <ebuild> [out]`.
  - `games-emulation/shadps4-bin`: `0.21.0` -> `0.22.0` (GitHub digest matched;
    offset 944632, floor 2.38, same ELF set and NEEDED). Upstream replaced the
    SVG icon by a 512x512 PNG; `Unicode-3.0` added (`ime_japanese_charset.h`).
    `src/core/ipc` is identical, so the launcher's `>=0.21.0` floor stays; it is
    only raised together with a launcher bump. Big Picture mode starts. It writes
    `imgui.ini` into the current directory.
  - `app-misc/comfy-desktop`: `1.3.0` -> `1.4.0` (sha512 matched the feed). One
    new file, `resources/lib/fta-sidecar.pyz` (template search; runs on the Python
    environments the app provisions, so no new dependency). The shipped desktop file has a
    stray `entry=[object Object]` line that `src_prepare` now removes.
  - `app-misc/chatgpt-desktop` `26.1215.61830` -> `26.1218.51550`,
    `app-misc/grok-bot` `1.14.0` -> `1.15.0`, `app-misc/unsloth-desktop`
    `0.1.940_beta` -> `0.1.941_beta`, `media-gfx/photon-studio` `0.1.94` ->
    `0.1.96`: checksums matched (Photon: ETag only, the vendor publishes none);
    same file sets, ELF objects, NEEDED and GLIBC floors (2.28, 2.34, 2.34, and
    Photon unchanged). Grok Bot's sandbox preflight exits 0.
- Launched from the staged images in a hidden `kwin_wayland --virtual` session
  with a scratch HOME: ChatGPT, Comfy, Grok Bot, Photon Studio, ZapFast, Unsloth
  and shadPS4 all draw their first window. ZapFast shows a keyring error there
  because the session has no Secret Service; the installed 0.22.1 does the same.
- README: the QtLauncher snapshot texts still named two older releases; now
  2026-12-12 (`588d2e3`).
- Not tested: a real `emerge` of the eight, sign-in to any of the apps, a game in
  shadPS4, bettercap on real WiFi, USB or Bluetooth hardware, arm64 builds.
- Gates: `.github/tests` 8/8; the local lint gate exits 0 with no new finding
  against the starting tree; `nvcmp --newer` is empty after the baselines moved.

## New package: app-office/wordcraft (2026-12-25)

- Added `app-office/wordcraft` `0.22.0` (new `app-office` category) for
  https://github.com/storytold/wordcraft, tag `v0.22.0` = `e059dd7e`
  (2026-12-23). Upstream calls it alpha. Same atom as GURU's 0.6.1, which has no
  maintainer and whose SRC_URI does not fetch the font and translation data;
  EDORP's newer version wins.
- Built from source, sibling of `media-gfx/photocraft-ai`: 738 crates and 127 git
  crates from nine tarballs. `src_prepare` rewrites `[patch.crates-io]` to the
  unpacked forks and dies when a `git =` entry is left over.
- TRAP: the fonts and the translations are separate repositories, and a build
  without them succeeds with an English-only interface and no CJK, Arabic,
  Hebrew or Thai fonts. The ebuild fetches both at the revisions the release
  used (`craft-fonts-ref` in the tag's `.github/workflows/release.yml`, and
  `craft-i18n.rev`) and sets `CRAFT_FONTS_REQUIRED` / `CRAFT_I18N_REQUIRED`, which
  turn missing data into a build failure. `src_prepare` compares the i18n pin with
  `craft-i18n.rev`; the fonts pin has to be checked by hand.
- LICENSE is read from every crate's `Cargo.toml`, plus the embedded data
  (OFL-1.1 fonts, SCOWL and Ispell as `myspell-en_CA-KevinAtkinson`, the Moby list,
  hyphenation patterns) and `Old-MIT` for the vendored HarfBuzz. All in `@FREE`.
- Only pkg-config and a C++ compiler are needed besides Rust: `bindgen` and
  `clang-sys` are in the lockfile but not in the Linux tree.
- The binaries link only glibc and libgcc_s; X11, Wayland, EGL, Vulkan, D-Bus and
  fontconfig are opened with dlopen(), so RDEPEND lists them by hand.
- The updater never replaces `/usr/bin/wordcraft` when no dpkg, rpm or pacman
  database claims it (craft-libs `crates/update/src/self_update/detect.rs`). The
  check at start is left on; Download only opens the release page.
- "Pre-stripped files" in the build log comes from this host's
  `RUSTFLAGS="-C strip=symbols"`, not from upstream.
- Compared with the official Linux tarball (SHA-256 matched GitHub's digest): same
  file list except the two LICENSE files, identical desktop, AppStream, MIME,
  man and completion files, same NEEDED. `wordcraft-cli` gives the same PDF pages
  and the same command list, and embeds Noto Sans CJK, Arabic, Hebrew, Thai,
  Devanagari and Georgian when fontconfig finds no font.
- Launched in a hidden `kwin_wayland --virtual` session: start page, a `.docx` with
  the German interface, and native Wayland (`WORDCRAFT_WAYLAND=1`).
- Upstream's suite, run by hand in a debug build of an unpacked copy (not through
  Portage's test phase): about 8100 tests pass and 12 fail. Eleven are in
  `wordcraft-validate` and only need a git checkout (349 of 349 pass in one). The
  twelfth, `symbol_thumbnails_read_in_the_strips_real_tiles`, is upstream issue
  9438, open, with the same message; it also fails with the host's fonts hidden.
  `RESTRICT="test"`, because the suite rebuilds the workspace (11 GB) and runs for
  over five minutes.
- The rewritten Cargo.lock resolves the same 884 packages and versions as upstream's.
- Not tested: a real `emerge` (so `pkg_postinst` never ran), printing, Read
  Aloud, the file dialogs (they need xdg-desktop-portal), Rust 1.95 (built with
  1.100).
- Gates: `.github/tests` 8/8; the local pkgcheck gate exits 0 with no finding for
  this package; nvchecker reads 0.22.0.

## Upstream audit (2026-12-27)

- Branch `claude/upstream-updates-2026-12-27`, cut from the tip of
  `claude/wordcraft` (PR #55, merged since, `main` = `4323d2c`). The watcher
  (nvchecker, run locally, all 51 entries) reported six deltas, all bumped here.
  The manual entries had not moved: Unigine 1.1, kernelsmith HEAD 2026-10-27
  without a tag, linuxmameui 404, asusctl 6.5.0, supergfxctl 5.2.7.
  - `media-gfx/photocraft-ai`: `0.24.2_beta4_p0_p2` -> `0.24.6_beta4_p0_p3`
    (927 crates, 128 git crates; every crate matches Cargo.lock's checksum). New
    git source `storytold/harfbuzz` (`harfbuzz-subset-sys`, compiles HarfBuzz's
    bundled C++). LICENSE gained `CC-BY-SA-4.0` (German Morphy word list, embedded
    by `crates/text`) and `Old-MIT` (HarfBuzz).
    - TRAP: the translations left the source tree in 0.23.1 (`craft-i18n.rev`),
      and a build without `CRAFT_I18N_DIR` succeeds with an English-only
      interface; EDORP's 0.24.2 package had that defect. The fonts are
      a separate repository too (`craft-fonts-ref` in the tag's `release.yml`);
      without them the app falls back to installed system fonts. The ebuild now
      fetches both and sets `CRAFT_I18N_REQUIRED` / `CRAFT_FONTS_REQUIRED`, as
      wordcraft does. Quick check during a build: `craft_i18n.rs` and
      `craft_fonts.rs` under `target/release/build/*/out` must not be empty.
    - The live `9999` ebuild keeps its translations: `ai-main` (0.19) still has them
      in its tree. It does not embed the fonts and uses the installed ones; left
      as it was.
    - `craft-font-os-fontconfig` is new and opens `libfontconfig.so.1` with dlopen();
      RDEPEND gained `media-libs/fontconfig` and `sys-apps/dbus` (libdbus was
      already loaded that way). NEEDED is still only glibc and libgcc_s.
    - Launched in English and Japanese (translated menus), and `photocraft-cli`
      converts PNG to PSD, JPEG and WebP.
  - `app-misc/claude-desktop`: `19.56994.1` -> `20.3155.1`. Same control file, ELF
    set, NEEDED and glibc floor (2.34) on amd64 and arm64; the web interface moved into
    `ion-dist.asar`; bundled Claude Code CLI 2.1.355 -> 2.1.358.
  - `games-emulation/shadps4-qtlauncher-bin`: `0_p20261212132754` ->
    `0_p20261226081751` (`3bf20a1`). Offset still 944632, same 130 ELF files. Fixes
    launching by game ID with disabled folders and the Vulkan device order. IPC is
    unchanged, so the core floor stays `>=0.21.0`.
  - `app-misc/grok-bot` `1.15.0` -> `1.15.1` (sandbox preflight exits 0),
    `app-misc/unsloth-desktop` `0.1.941_beta` -> `0.1.942_beta`,
    `media-gfx/photon-studio` `0.1.96` -> `0.1.98`: same file sets, ELF objects and
    glibc floors.
  - Checksums match the vendors' for Claude, Grok Bot, Unsloth and QtLauncher; Photon
    publishes none, so only the ETag was compared.
- Launched from the staged images in a hidden `kwin_wayland --virtual` session with a
  scratch HOME: Grok Bot, Photon Studio, Unsloth, QtLauncher and PhotoCraft AI all draw
  their first window.
  - TRAP: while the real session is locked, the hidden KWin copies that state from logind
    and the screenshot shows a lock screen although the app is alive. Start the test
    session with `--no-lockscreen`, and always look at the picture.
- Not tested: a real `emerge` of the six, Claude Desktop's window (the audit ran inside
  it), sign-in to any of the apps, a game started from QtLauncher, AI edits in
  PhotoCraft, arm64 builds.
- Gates: `.github/tests` 8/8; the local lint gate exits 0 with no new finding against
  the starting tree; `nvcmp --newer` is empty after the baselines moved.

## Upstream audit (2026-12-28)

- Branch `claude/upstream-updates-2026-12-28`, cut from `main` = `559dfb7` (PR #56
  merged). The watcher (nvchecker, run locally, all 51 entries) reported five deltas,
  all bumped here. The manual entries had not moved: Unigine 1.1, kernelsmith HEAD
  2026-10-27 without a tag, linuxmameui 404, asusctl 6.5.0, supergfxctl 5.2.7.
  - `media-gfx/opencadstudio`: `2026.52` -> `2026.53` (tag `v2026.53` -> commit
    `ee68090f`), `USE=lisp`.
    - The hunspell patch is gone (also from `9999`): upstream now has the same two
      checks (`cli_has_dictionary`, and `#` answers in `parse_cli_answer`).
    - LICENSE gained `IJG` (`jpeg-encoder`, new through `ecw2tiff`), and `GPL-3` is
      now unconditional: `crates/ocs_plugin_api` is GPL-3.0-only and the application
      links it with or without the plugin. 2026.52 already had that gap.
    - `assets/fonts/known_fonts.bin` (new, compiled in) holds letter widths only, no
      outlines, so it adds no licence. Its notice in `THIRD_PARTY.md` wants the Hershey
      acknowledgement to go along, so both ebuilds now install that file.
    - Plugin API 81 -> 108; `stage-bundled.sh`, the installed file list (but for
      `THIRD_PARTY.md`) and NEEDED of all three objects are unchanged. Both lockfiles
      still pin the same `acadrust` (`48799489`) and `opencaddocument` (`1f567f0d`).
      `cryoglyph` now comes from the iced fork. Highest `rust-version` is still
      serial_test's 1.93.1.
    - Upstream now ships `plugins/opencad-lisp-and-ide/.cargo/config.toml` (only
      `RUST_TEST_THREADS` so far). `src_unpack` used to overwrite that path; it now
      appends its `[source.gentoo]` table, in `9999` too. That is also why `--version`
      says `+dirty`, as 2026.52 did for the patch and the new file.
    - What was built: the image checked below came from the ebuild that still overwrote
      that file. The appending version was unpacked (one `[source.gentoo]` table) and the
      plugin library compiled offline with it, crates from `gentoo-lisp`; the lost key is
      read only by `cargo test`. `THIRD_PARTY.md` was added by re-running the install phase
      on the same build: every other file is byte-identical.
    - `--serve` loads the plugin, the `entmake` request answers `"added":1` and lists
      one Line; the `/nonexistent` control answers `Unknown command`. The GUI starts.
    - TRAP: `opencad_lisp_ide` ignores `--help` and opens its window. Do not run it
      outside the hidden session.
  - `net-im/zapfast`: `0.22.2` -> `0.23.0` (856 crates, all matching Cargo.lock's
    checksums; 48 git crates, of the seven repositories only winit `6da77fa5` and
    whatsapp-rust `5c78c7d9` moved). The new crates (libcrux, hax-lib, ml-kem) are
    Apache-2.0 or MIT, so LICENSE is unchanged; `crabgrind` in the lockfile is only for
    `cfg(valgrind_ct_test)`. Same file list and NEEDED. 3568 tests pass, 0 fail,
    29 ignored.
  - `media-video/wolfcut`: `0.2.14` -> `0.2.15`. Same 53 files, 26 ELF objects, NEEDED,
    glibc floor (2.35) and FFmpeg `60.62.62` ABI. The new `LICENSE-FREE.md` and
    `LICENSE-COMMERCIAL.md` are offers beside the AGPL, which still applies, so LICENSE is
    unchanged. MediaPipe BlazeFace (Apache-2.0) is compiled in. Both `system-ffmpeg`
    settings start.
  - `app-misc/claude-desktop`: `20.3155.1` -> `20.3155.2`. Same files, control file,
    NEEDED and glibc floor (2.34) on amd64 and arm64; bundled Claude Code CLI still 2.1.358.
  - `media-gfx/photon-studio`: `0.1.98` -> `0.1.99` (OSTree commit `1af03df7`). Same
    files, ELF set and floors; only `app.asar` and the `photon` CLI changed.
  - Checksums match the vendors' for Claude and Concat; Photon publishes none (the ETag
    is the file's MD5 and matches).
- Launched from the staged images in the hidden session: WolfCut, Photon Studio, ZapFast
  (keyring error there, as before) and OpenCADStudio all draw their first window.
  - TRAP: with an `XDG_RUNTIME_DIR` path of 78 characters KWin prints "Xwayland process
    failed to start" (the 108-byte socket path limit; 76 works) and X11 applications hang on
    a black screen while they still count as alive. A long test label was enough. The
    launch script now uses a short runtime directory of its own.
- Not tested: a real `emerge` of the five, Claude Desktop's window (the audit ran inside
  it), WhatsApp pairing, a video export in Concat, OpenCADStudio's new commands,
  `USE=-lisp`, a full build of `opencadstudio-9999`, arm64.
- Gates: egencache and pkgcheck with the CI configuration exit 0 with the same findings
  as untouched `main`; `.github/tests` 8/8; all 869 distfiles of the four Manifests match;
  `nvcmp --newer` is empty with the new baselines.
