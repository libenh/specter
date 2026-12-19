# Specter

<p align="center">
  <img src="./screenshots/banner.png" width="100%" alt="Specter">
</p>

[![latest release](https://img.shields.io/github/v/release/dpejoh/specter?label=Release&logo=github)](https://github.com/dpejoh/specter/releases/latest)
[![CI](https://github.com/dpejoh/specter/actions/workflows/build-test.yml/badge.svg)](https://github.com/dpejoh/specter/actions/workflows/build-test.yml)

OMK-focused integrity tools, keybox management, detection cleanup. Clean, focused, no bloat.

[Download](https://github.com/dpejoh/specter/releases/latest)

## Support

- Telegram: [Channel](https://t.me/dpejoh) · [Group](https://t.me/dpejoh0)
- Ko-fi: [ko-fi.com/dpejoh](https://ko-fi.com/dpejoh)
- BTC: bc1qfy4vfstns4aqhvck66x0r53n3hfkkzhwkt7zpw
- ETC: 0x895762C0Fd2BeF54EE3cD478Fc03212aeA673a68

## Quick start

1. Install [OhMyKeymint](https://github.com/qwq233/OhMyKeymint/releases/latest).
2. Install [Play Integrity Inject](https://github.com/KOWX712/PlayIntegrityFix/releases/latest)
   or [Play Integrity Fork](https://github.com/osm0sis/PlayIntegrityFork/releases/latest).
3. Install Specter via Magisk / KernelSU / APatch.
4. Reboot. First-boot runs backup, target, keybox and security-patch setup.
5. Open the WebUI.

## Features

- **OMK integration**: manages OMK injector.toml scoop targets and config.toml trust fields.
- **Keybox**: multi-source catalog, revocation watch with auto-replace, custom keybox, backup/restore.
- **Auto Target**: inotify + polling for new apps, updating OMK scoop targets.
- **App Targeting**: manage the OMK scoop package list.
- **Security Patch**: writes OMK trust security-patch values with live fetch and offline fallback.
- **ROM Fingerprint**: cleans custom ROM props and prefixes.
- **ADB Disabler**: dev options, USB debugging, OEM unlock.
- **PIF**: auto-detect variant, apply a preferred fingerprint or fetch one.
- **GMS Kill**: force-stops DroidGuard/GMS, clears Play Store.
- **HMA-OSS**: scope manager page, config generation, auto-update.
- **Zygisk Next**: detection and configuration.
- **Detection Cleanup**: removes detector logs, temp dirs, caches.
- **Widevine L1**: writes DRM attestation keys via KmInstallKeybox.
- **Conflict Resolution**: handles conflicts with aggressive and moderate modules.
- **Scheduler**: keybox revocation watch, auto-target, HMA auto-update, autopif.
- **First-Boot**: backs up OMK files and runs the default actions pipeline once.

## Build

```bash
git clone https://github.com/dpejoh/specter
cd specter
npm install
npm run build
```

Output: `Specter-v{version}-g{hash}.zip`

## Translations

The WebUI is translated into Arabic, Spanish, French, Hungarian, Indonesian, Polish, Russian, Turkish, Vietnamese, and Chinese (mostly AI-generated. Human review welcome).

To contribute translations:
- **Preferred**: Join the [Crowdin project](https://crowdin.com/project/specter-module) (web UI, no git needed)
- **Alternative**: Edit the JSON files in `src/webroot/lang/` and submit a PR

## Disclaimer

For educational purposes only. The developer does not condone illegal activities, including bypassing DRM, violating terms of service, or committing fraud; users are solely responsible for complying with applicable laws.

Specter is programmed not to cause problems, but an unlocked phone always comes with risks. Nothing is 100% guaranteed: your warranty may be voided, apps may break, and account bans are possible. Use at your own risk, and always maintain backups of important data.

## Thanks

- [chiteroman](https://github.com/chiteroman/PlayIntegrityFix), [KOWX712](https://github.com/KOWX712/PlayIntegrityFix) and [osm0sis](https://github.com/osm0sis/PlayIntegrityFork). PIF and forks.
- [qwq233](https://github.com/qwq233/OhMyKeymint). OhMyKeymint.
- [KOWX712](https://github.com/KOWX712/Tricky-Addon-Update-Target-List). Tricky Addon.
- [eltavine](https://github.com/eltavine/Duck-Detector-Refactoring). Duck Detector.
- [Citra-Standalone](https://github.com/Citra-Standalone/TSupport-Advance). TSupport-Advance.

## License

GNU GPL v3.0
