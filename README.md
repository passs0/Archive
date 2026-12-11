<p align="center">
  <img src="assets/icon_mac.png" width="160" height="160" alt="Archive Icon" />
</p>

<h1 align="center">Archive</h1>

<p align="center">
  A lightweight, native macOS archive utility powered by <code>unar</code> and system tools — 50× smaller than Keka.
</p>

<p align="center">
  <a href="https://github.com/passs0/Archive/releases/latest"><img src="https://img.shields.io/github/v/release/passs0/Archive?label=Latest%20Release&color=007AFF" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/macOS-14.0%2B%20%7C%20Apple%20Silicon-black?logo=apple" alt="macOS 14.0+" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License" /></a>
</p>

<p align="center">
  <img src="assets/preview.png" width="600" alt="Archive" />
</p>

---

## What it does

- **Compress with clean defaults:** Create `ZIP`, `TAR.GZ`, `TAR.ZST`, `TAR.XZ`, `TAR.BZ2`, `TAR`, `7Z`, `RAR`, `CPGZ`, and `DMG` archives, with split volumes and `.DS_Store` / resource-fork exclusion.
- **Extract almost anything:** Powered by `unar`, `lsar`, `pkgutil`, and `innoextract` for `ZIP`, `7Z`, `RAR`, `TAR`, `GZ`, `XZ`, `ZST`, `ISO`, `CAB`, `LHA`, `XAR`, `PKG`, `DMG`, and `.exe` installers (including Inno Setup and multipart volumes).
- **Inspect & extract selectively:** Preview archive contents with file sizes and encryption status, search entries, and extract only the files you check.
- **Passwords & repair:** Encrypt `ZIP`, `7Z`, `RAR`, and `DMG` archives (`AES-256` where supported), get automatic password prompts on extraction, and repair or salvage damaged archives (`zip -FF` + multi-format recovery).
- **Zero-bloat macOS integration:** Finder **Open With**, Dock drop, right-click **Services** (*Compress/Extract with Archive*), and one-click `unar` setup for Macs without Homebrew.

## How it compares

| | Archive | Keka |
| --- | --- | --- |
| **App bundle size** | **~2.0 MB** (with dynamic icon) | ~90–110 MB |
| **Bundled CLI tools** | Uses system / Homebrew tools (no duplicate binaries) | Bundles universal (`arm64` + `x86_64`) tools |
| **macOS design** | Native SwiftUI + Liquid Glass toolbar | Custom AppKit / Sparkle |

**Where Archive falls short:**
- Requires `unar` (`brew install unar` or one-click **Download Engine** in the app) for `.rar`, `.7z`, `.iso`, and `.exe`, and `sevenzip` / `rar` for creating `.7z` / `.rar`.
- No custom per-extension document icons, Sparkle auto-updater, or Apple Developer ID notarization yet.

## Install

Download **`Archive-v1.0.0.dmg`** from [Releases](https://github.com/passs0/Archive/releases/latest) and drag `Archive.app` to `/Applications`.

Or build from source (requires macOS 14+, Swift 6+, and `unar` via `brew install unar`; optional: `zstd`, `xz`, `sevenzip`, `innoextract`):

```zsh
git clone https://github.com/passs0/Archive.git && cd Archive
./scripts/build-app.sh
```

## Credits

Built on top of [The Unarchiver (`unar` / `lsar`)](https://theunarchiver.com/command-line), [innoextract](https://constexpr.org/innoextract/), and macOS system archiving tools (`zip`, `tar`, `ditto`, `hdiutil`, `pkgutil`).

Built with [Google Antigravity](https://antigravity.google) — 100% AI-written code and UI, steered and tested by hand.

## License

[MIT](LICENSE)
