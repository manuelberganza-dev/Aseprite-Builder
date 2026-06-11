# Aseprite Windows Builder

This repo contains a GitHub Actions workflow that builds **Aseprite for Windows x64** from the official source repo.

Current default: **Aseprite v1.3.17.2**, the latest stable release as of 2026-06-11.

It will:

- Clone `aseprite/aseprite` at the version you choose (tag/branch/commit).
- Auto-detect the correct Skia branch from `INSTALL.md` and download a prebuilt Skia package.
- Build Aseprite with CMake + Ninja on `windows-latest`.
- Bundle required OpenSSL DLLs so the EXE runs on a clean Windows install.
- Upload a zip with `aseprite.exe` and other runtime files.

> Note: This repo does not contain Aseprite source; it only automates cloning and building from the official upstream project.

---

## How to build your own Aseprite

1. **Fork this repo** to your GitHub account.
2. Go to your fork's **Actions** tab.
3. Select the workflow named `Build Aseprite (Windows x64)`.
4. Click **Run workflow** (top-right).
5. Fill in:
   - `aseprite_ref`: version to build. The default is `v1.3.17.2`.
   - `skia_release_tag`: usually leave empty (auto).
   - `skia_asset_name`: default should work; if a run fails it will print valid names.
   - `build_type`: usually `Release`.
6. Click **Run workflow**.
7. Wait 20-30 minutes for compiling.

When it finishes:

1. Open the finished run in the **Actions** tab.
2. Scroll to **Artifacts**.
3. Download the zip named like `aseprite-windows-x64-v1.3.17.2.zip`.
4. Extract it and run `aseprite.exe` from the extracted folder.

---

## Forking and customizing

To have your own copy:

1. Click **Fork** on this repo and create a fork under your account.
2. Enable workflows in your fork (GitHub might ask the first time).
3. Run the same workflow from your fork's **Actions** tab.
4. Optionally edit `.github/workflows/build-aseprite-windows.yml` to change defaults or add extra steps (themes, plugins, signing, etc.).

---

## Troubleshooting

- **Skia asset not found**
  The log will list available Skia asset names for that release. Copy one of those names into the `skia_asset_name` input and rerun.

- **DLL missing, e.g. `libcrypto-3-x64.dll`**
  The workflow already copies OpenSSL DLLs next to `aseprite.exe`. If you still see errors, make sure you are running directly from the extracted folder without removing any DLLs.
