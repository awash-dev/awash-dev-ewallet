# Awash Dev eWallet

![Flutter](https://img.shields.io/badge/Flutter-Mobile-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-Language-0175C2?logo=dart)
![Android](https://img.shields.io/badge/Android-Supported-3DDC84?logo=android)
![iOS](https://img.shields.io/badge/iOS-Target-000000?logo=apple)
![Architecture](https://img.shields.io/badge/Architecture-Offline_First-059669)

**Your Documents. Your Identity. One Wallet.**

Awash Dev eWallet is a secure, offline-first digital document wallet developed by **Awash Dev Solution PLC**.

It helps users organize, store and access personal identity documents and important records without requiring an internet connection or mandatory online registration.

## Features

- Digital document management
- Front and back document images
- Encrypted local storage
- Biometric authentication
- Document expiration reminders
- Document search and filtering
- Password-protected backup and restore
- Personal profile management
- Adaptive light and dark themes
- Multilingual interface
- RTL and LTR support

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Application framework |
| Dart | Programming language |
| Drift / SQLite | Local database |
| AES-GCM | Data encryption |
| Material 3 | UI design system |
| GitHub Actions | CI/CD automation |

## Mobile Releases

Download available mobile builds from the [GitHub Releases](https://github.com/awash-dev/awash-dev-ewallet/releases) page.

- Android: APK
- iOS: IPA, subject to Apple signing and distribution requirements

## CI/CD

GitHub Actions runs quality checks on pushes and pull requests to `main`.

Releases are triggered by `v*` tags or manual dispatch. The release workflow builds:

- `Awash-Dev-eWallet-vVERSION-android.apk`
- `Awash-Dev-eWallet-vVERSION-ios.ipa`

Release builds require the configured Android and iOS signing secrets.

## Getting Started

Requirements:

- Flutter SDK
- Dart SDK
- Android SDK
- Xcode for iOS development

Clone the repository:

```bash
git clone https://github.com/awash-dev/awash-dev-ewallet.git
cd awash-dev-ewallet
flutter pub get
flutter run
```

## Testing

```bash
flutter analyze
flutter test
```

## Security and Privacy

Awash Dev eWallet follows an offline-first architecture. Personal documents are stored locally using encryption.

Stored documents are personal copies and are not officially verified government-issued digital credentials.

The application is not affiliated with any government identity authority.

## Developer

**Awash Dev Solution PLC**

Building innovative, accessible and secure digital solutions.

### Contact

- Phone: 0987025788
- Portfolio: https://portfolios.pro.et

To create a similar or advanced app, call 0987025788 or visit https://portfolios.pro.et.

## Copyright

Copyright © 2026 Awash Dev Solution PLC.

All rights reserved. No redistribution or commercial reuse without permission.
EOF