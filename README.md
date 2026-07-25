# JLabTextQuickLook

[![CI](https://github.com/radwanparvez/JLabTextQuickLook/actions/workflows/ci.yml/badge.svg)](https://github.com/radwanparvez/JLabTextQuickLook/actions/workflows/ci.yml)
[![GitHub release](https://img.shields.io/github/v/release/radwanparvez/JLabTextQuickLook)](https://github.com/radwanparvez/JLabTextQuickLook/releases)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

JLabTextQuickLook teaches macOS that several text-based JLab and nuclear
physics file formats are plain text. Finder can then display them using its
native Quick Look interface: select a file and press **Space**.

![Quick Look rendering example](docs/images/quick-look-preview.png)

## Supported formats

| Extension | Registered type |
| --- | --- |
| `.inp` | JLab input text |
| `.hist` | JLab history text |
| `.report` | JLab report text |
| `.dat` | JLab data text |
| `.gen` | JLab generator text |
| `.geni` | JLab generator information text |

The app does not parse or modify files. It registers each extension as a type
that conforms to `public.plain-text`; Apple provides the actual preview UI.

## Requirements

- macOS 13 Ventura or later
- Apple silicon or Intel Mac

## Install

1. Download `JLabTextQuickLook.dmg` from the
   [latest release](https://github.com/radwanparvez/JLabTextQuickLook/releases/latest).
2. Open the DMG and drag `JLabTextQuickLook.app` to **Applications**.
3. Launch the app once.
4. In Finder, select a supported file and press **Space**.

Public release artifacts are Developer ID signed and notarized by Apple.
Compare the downloaded DMG with the accompanying `.sha256` file if you want to
verify its checksum.

## Troubleshooting

If Finder still shows a generic icon or an empty preview:

1. Confirm the app is in `/Applications`.
2. Launch `JLabTextQuickLook.app` once.
3. Close existing Quick Look windows.
4. Restart Finder, or run:

   ```sh
   qlmanage -r cache
   killall Finder
   ```

The `qlmanage -p` command-line preview harness has a known failure on some
macOS 26 builds even when Finder Quick Look works. Use Finder's Space-bar
preview for the authoritative test.

Other applications may also claim broad extensions such as `.dat`. The active
type association can therefore depend on the applications installed on a Mac.
Please open an issue with the output of:

```sh
mdimport -t -d2 /path/to/example.dat
```

Do not attach private experiment data; use a minimal synthetic example.

## Build from source

Full Xcode is not required for local development. Install Apple's Command Line
Tools, then run:

```sh
./scripts/test.sh
```

This creates an ad-hoc-signed universal application at:

```text
build/JLabTextQuickLook.app
```

To exercise Launch Services and Quick Look thumbnail integration:

```sh
RUN_LAUNCH_SERVICES_TESTS=1 ./scripts/test.sh
```

To create an unsigned-development DMG after building:

```sh
./scripts/create-dmg.sh
```

The GitHub release workflow is the only supported process for publishing
official binaries. It signs with Developer ID, enables hardened runtime,
notarizes and staples both the app and DMG, validates Gatekeeper acceptance,
and publishes a SHA-256 checksum.

## Release setup

Repository administrators must configure these GitHub Actions secrets:

- `MACOS_CERTIFICATE`: base64-encoded Developer ID Application `.p12`
- `MACOS_CERTIFICATE_PASSWORD`: password protecting that `.p12`
- `APPLE_TEAM_ID`
- `APPLE_API_ISSUER_ID`
- `APPLE_API_KEY_ID`
- `APPLE_API_PRIVATE_KEY`: contents of the App Store Connect `.p8` key

Create a release by updating the plist and changelog, committing the change,
and pushing a matching signed tag such as `v1.3.0`. Missing credentials or a
version mismatch stops the workflow before any release is published.

Homebrew installation will be added after the first notarized GitHub release
has been validated.

## Contributing and security

See [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request. Report
security issues according to [SECURITY.md](SECURITY.md).

JLabTextQuickLook is available under the [MIT License](LICENSE).
