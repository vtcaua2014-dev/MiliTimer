# MiliTimer

Ultra-minimalist native iOS stopwatch with Live Activities and Dynamic Island support.

- Bundle identifier: `com.player14.militimer`
- Signing: unsigned by default.
- UI: SwiftUI, black/white with restrained purple accents.
- Modes: HMS, MS (milliseconds), Automatic.
- Live Activity: ActivityKit + WidgetKit.

## Build

This project uses [XcodeGen](https://github.com/yonaskolb/XcodeGen).

1. Install Xcode and XcodeGen.
2. Run `xcodegen generate` in the repository root.
3. Open `MiliTimer.xcodeproj` and build for an iPhone with signing disabled.

The project sets `CODE_SIGNING_ALLOWED = NO` and `CODE_SIGNING_REQUIRED = NO`. An unsigned app is not directly installable on iOS; sign it with your own certificate/provisioning workflow (for example, ESign) before installation.

Live Activities require iOS 16.2 or later and must be enabled in iOS settings. Dynamic Island presentation depends on supported iPhone hardware.

## License

MIT. See [LICENSE](LICENSE).
