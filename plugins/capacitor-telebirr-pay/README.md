# capacitor-telebirr-pay (iOS)

Local Capacitor plugin that wraps Telebirr's InApp payment SDK for iOS. Android lives in
`android/app/src/telebirr` (see the root `android/app/build.gradle`).

## Vendor SDK (not committed)

The repo is public, so the vendor binary is git-ignored. Before running `npx cap sync ios` or
building in Xcode, copy the xcframework from Ethio Telecom's "iOS InApp Payment SDK And Demo" bundle to:

    plugins/capacitor-telebirr-pay/ios/EthiopiaPaySDK.xcframework

Android needs `android/app/libs/EthiopiaPaySdkModule-uat-release.aar` (debug) and
`EthiopiaPaySdkModule-prod-release.aar` (release); `*.aar` is git-ignored as well.

## Notes
- Return URL scheme: `bahirandelivery` (Info.plist `CFBundleURLTypes`), must match `defaultReturnScheme` in
  `TelebirrPayPlugin.swift`.
- The xcframework is a static library: SwiftPM links it, no "Embed" step.
