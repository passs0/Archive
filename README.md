<h1 align="center">Archive</h1>

<p align="center">
  A tiny, native macOS archive utility powered by <code>unar</code> and built-in system tools — over 200× smaller than Keka.
</p>

<p align="center">
  <a href="https://github.com/passs0/Archive/releases/latest"><img src="https://img.shields.io/github/v/release/passs0/Archive?label=Latest%20Release&color=007AFF" alt="Latest Release" /></a>
  <img src="https://img.shields.io/badge/macOS-14.0%2B%20%7C%20Apple%20Silicon-black?logo=apple" alt="macOS 14.0+" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-green" alt="MIT License" /></a>
</p>

<p align="center">
  <img src="assets/preview.png" width="680" alt="Archive" />
</p>

---

## What it does

- **Compress with clean defaults:** Create `ZIP`, `TAR.GZ`, `TAR.ZST`, `TAR.XZ`, `TAR.BZ2`, `TAR`, `7Z`, `CPGZ`, and `DMG` archives, with optional `.DS_Store` and resource-fork exclusion.
- **Extract almost anything:** Powered by `unar` and `lsar` for `ZIP`, `7Z`, `RAR`, `TAR`, `GZ`, `XZ`, `ZST`, `ISO`, `CAB`, `LHA`, `XAR`, `DMG`, and more.
- **Password support:** Encrypt `ZIP`, `7Z`, and `DMG` archives, inspect encrypted archives, and get automatic password prompts when extracting protected files.
- **Native macOS footprint:** Built in pure Swift and SwiftUI (under 1 MB app bundle) with negligible idle RAM usage.

## Install

Download **`Archive-v1.0.0.dmg`** from [Releases](https://github.com/passs0/Archive/releases/latest) and drag `Archive.app` to `/Applications`.

Or build from source (requires macOS 14+, Swift 6+, and `unar` via `brew install unar`; optional: `zstd`, `xz`, `sevenzip`):

```zsh
git clone https://github.com/passs0/Archive.git && cd Archive
./scripts/build-app.sh
```

## Credits

Built on top of [The Unarchiver (`unar` / `lsar`)](https://theunarchiver.com/command-line) and macOS system archiving tools (`zip`, `tar`, `ditto`, `hdiutil`).

Built with [Google Antigravity](https://antigravity.google) — 100% AI-written code and UI, steered and tested by hand.

## License

[MIT](LICENSE)
