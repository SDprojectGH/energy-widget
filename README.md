# Starlights Widget

A native SwiftUI iOS app and WidgetKit extension that displays the latest Persian text from:

`https://starlights.ir/energy/api/text`

## Features
- Home Screen widgets: Small, Medium and Large.
- RTL Persian text layout.
- Refresh from the app; the widget timeline also requests fresh text periodically (iOS controls the exact refresh time).
- Supports JSON responses containing common text keys such as `text`, `content`, `message`, `quote`, `data`, `value` or `result`.

## Build with GitHub Actions
1. Open **Actions**.
2. Select **Build Starlights iOS**.
3. Press **Run workflow** (or wait for a push build).
4. Download the `StarlightsWidget-IPA` artifact from the completed run.

The workflow creates an unsigned device IPA. Install/sign it with a compatible sideloading method such as SideStore. A free Apple ID signing setup may impose Apple's normal app/extension provisioning limits.

## Local build
Requires macOS, Xcode and XcodeGen:

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project StarlightsWidget.xcodeproj -scheme StarlightsWidget -sdk iphoneos -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

## API response
The client requests JSON using the `Accept: application/json` header and extracts text from common JSON field names. If the endpoint uses a different response structure, update `Shared/TextAPI.swift`.
