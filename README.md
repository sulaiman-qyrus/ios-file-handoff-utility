# File Handoff for iOS

Choose a file from Files, then share the imported copy using the iOS share sheet. The utility makes no network requests of its own.

The GitHub Actions workflow builds an ARM64 device binary for iOS 16 or newer and packages it as an unsigned IPA. The artifact includes the IPA and its SHA-256 checksum. The IPA requires signing for ordinary installation on physical devices.
