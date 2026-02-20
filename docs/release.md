# SuperNotch Direct-Download Release Profile

This project is configured for direct download distribution first (outside Mac App Store).

## Build Requirements

- macOS 14+ target
- Full Xcode installation (not just Command Line Tools)
- Apple Developer account for signing and notarization

## Build

```bash
swift build -c release
```

## Sign

Use your Developer ID Application certificate:

```bash
codesign --force --deep --options runtime --sign "Developer ID Application: <TEAM_NAME>" .build/release/SuperNotchApp
```

## Notarize

Submit and staple:

```bash
xcrun notarytool submit .build/release/SuperNotchApp.zip --keychain-profile "SUPERNOTCH_NOTARY" --wait
xcrun stapler staple .build/release/SuperNotchApp
```

## Credentials

- Never commit API keys.
- Load OpenAI credentials from shell environment:

```bash
export OPENAI_API_KEY="<rotated-key>"
```

For local development, place exports in a non-committed shell profile (for example `~/.zshrc.local`).
