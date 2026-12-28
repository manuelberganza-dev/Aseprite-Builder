# Aseprite Builder

This repo contains GitHub Actions workflows that build **Aseprite** from the official source repo, for both **Windows x64** and **Linux x64**.

> Note: This repo does not contain Aseprite source; it only automates cloning and building from the official upstream project.

---

## Windows x64

Current default: **Aseprite v1.3.18.7**, the latest stable release as of 2026-12-15.

It will:

- Clone `aseprite/aseprite` at the version you choose (tag/branch/commit).
- Auto-detect the correct Skia branch from `INSTALL.md` and download a prebuilt Skia package.
- Build Aseprite with CMake + Ninja on `windows-latest`.
- Bundle required OpenSSL DLLs so the EXE runs on a clean Windows install.
- Upload a zip with `aseprite.exe` and other runtime files.

### How to build

1. **Fork this repo** to your GitHub account.
2. Go to your fork's **Actions** tab.
3. Select the workflow named `Build Aseprite (Windows x64)`.
4. Click **Run workflow** (top-right).
5. Fill in:
   - `aseprite_ref`: version to build. The default is `v1.3.18.7`.
   - `skia_release_tag`: usually leave empty (auto).
   - `skia_asset_name`: default should work; if a run fails it will print valid names.
   - `build_type`: usually `Release`.
6. Click **Run workflow**.
7. Wait 20-30 minutes for compiling.

When it finishes:

1. Open the finished run in the **Actions** tab.
2. Scroll to **Artifacts**.
3. Download the zip named like `aseprite-windows-x64-v1.3.18.7.zip`.
4. Extract it and run `aseprite.exe` from the extracted folder.

### Troubleshooting

- **Skia asset not found**
  The log will list available Skia asset names for that release. Copy one of those names into the `skia_asset_name` input and rerun.

- **DLL missing, e.g. `libcrypto-3-x64.dll`**
  The workflow already copies OpenSSL DLLs next to `aseprite.exe`. If you still see errors, make sure you are running directly from the extracted folder without removing any DLLs.

---

## Linux x64

Default: **`latest`**, which auto-resolves to the newest published `aseprite/aseprite` release at the moment the workflow runs (no version to keep updating by hand).

It will:

- Resolve `aseprite_ref` (`latest`, or a specific tag/branch/commit).
- Clone `aseprite/aseprite` at that ref.
- Auto-detect the correct Skia branch from `INSTALL.md` and download the prebuilt `libstdc++` Skia package for Linux.
- Install build dependencies and build Aseprite with CMake + Ninja + g++ on `ubuntu-24.04` targeting portable `x86-64` (compatible with CPUs without AVX2, e.g. `x86-64-v2`).
- Package the binary together with the official `aseprite.desktop` launcher, app icons, `.ase`/`.aseprite` MIME type definitions, and an `install.sh` script that registers Aseprite in your application menu (Omarchy / any freedesktop-compliant launcher, e.g. Walker), no `sudo` required.
- Upload a `.tar.gz` artifact.

### How to build

1. **Fork this repo** to your GitHub account (if you haven't already).
2. Go to your fork's **Actions** tab.
3. Select the workflow named `Build Aseprite (Linux x64)`.
4. Click **Run workflow**.
5. Fill in (defaults work for most people):
   - `aseprite_ref`: `latest` builds the newest release (currently `v1.3.18.7`); or give a specific tag like `v1.3.18.7`.
   - `skia_release_tag`: usually leave empty (auto).
   - `skia_asset_name`: default should work; if a run fails it will print valid names.
   - `build_type`: usually `Release`.
6. Click **Run workflow** and wait 20-40 minutes.

### Installing on Omarchy (or any Linux desktop)

1. Open the finished run in the **Actions** tab and download the artifact `aseprite-linux-x64-<version>.tar.gz`.
2. Extract it and run the installer:
   ```bash
   tar -xzf aseprite-linux-x64-*.tar.gz
   cd aseprite-linux-x64-*/
   ./install.sh
   ```
3. This installs to `~/.local/share/aseprite`, symlinks the binary into `~/.local/bin/aseprite`, drops a `.desktop` entry (with absolute `Exec`/`TryExec` paths for Omarchy's launcher), icons, and `.ase`/`.aseprite` MIME types into standard XDG user directories (`~/.local/share/applications`, `~/.local/share/icons/hicolor`, `~/.local/share/mime`), and verifies shared libraries via `ldd`. No root/sudo needed.
4. **Aseprite** should now show up in your Omarchy app launcher. If it doesn't appear right away, log out/in once (or restart the launcher) so it picks up the new `.desktop` file.
5. You can also just run `aseprite` from a terminal once `~/.local/bin` is on your `PATH` (it is by default on Omarchy).
6. To uninstall cleanly later, run `./install.sh --uninstall`.

### Troubleshooting

- **Skia asset not found**
  The log will list available Skia asset names for that release. Copy one of those names into the `skia_asset_name` input and rerun.
- **Missing shared library at runtime (`ldd` reports "not found")**
  The build job logs `ldd` output on the binary for reference. Install the missing package with `pacman`/`omarchy pkg add <pkg>` — Aseprite's runtime deps (X11, fontconfig, OpenGL, OpenSSL) are all standard on Omarchy.
- **App doesn't appear in the launcher after `./install.sh`**
  Log out and back in, or restart your launcher/menu cache, so it re-scans `~/.local/share/applications`.

---

## Forking and customizing

To have your own copy:

1. Click **Fork** on this repo and create a fork under your account.
2. Enable workflows in your fork (GitHub might ask the first time).
3. Run either workflow from your fork's **Actions** tab.
4. Optionally edit `.github/workflows/build-aseprite-windows.yml` or `.github/workflows/build-aseprite-linux.yml` to change defaults or add extra steps (themes, plugins, signing, etc.).
