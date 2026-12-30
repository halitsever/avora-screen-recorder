# Avora

Open-source macOS screen recorder (Swift, ScreenCaptureKit, SwiftUI) with automatic click-to-zoom, used by people who record product demos and tutorials and download it from GitHub Releases.

## Verify a change

- CI (`.github/workflows/test.yml`) runs `swift test` on `macos-26` with a 30 minute timeout. Run it before pushing any Swift change.
- Package tools version is 6.0, so building needs Xcode 16 or later on macOS 14+. Linux cannot build or test it.
- `./scripts/build-app.sh` assembles `build/Avora.app`. Without `SIGN_IDENTITY` it signs ad hoc, and macOS asks for Screen Recording permission again after every rebuild.
- `APP_STORE=1 ./scripts/build-app.sh` builds the Mac App Store copy and `build/Avora.xcarchive`, which Xcode signs and uploads. It is sandboxed and leaves out the updater. Check `Distribution.isAppStore` or `#if APP_STORE` for anything else that must differ. `swift test` covers only the GitHub copy.
- For website changes: `npm ci && npm run docs:build` from the repository root.

## Gotchas

- Zoom logic lives in the `ZoomEngine` target with no UI code, which is what lets `swift test` cover it. Keep UI code in `Sources/Avora`.
- `.build/release/Avora render "<recording folder>" out.mp4` re-renders a raw recording from `~/Library/Application Support/Avora/Recordings` without the UI (`Sources/Avora/RenderCommand.swift`). Use it to check renderer changes.
- `Avora mcp` (`Sources/Avora/MCP`) speaks MCP over stdio and hands tool calls to the running app over a socket in Application Support, because macOS gives Screen Recording permission to the app and not to an assistant's child process. Tools are listed in `MCPTool.swift` and run in `MCPActions.swift`.
- Without Xcode, `swift test` needs `-F` and `-rpath` flags for the Testing framework in the Command Line Tools.
- Publishing a GitHub release triggers `.github/workflows/release.yml`, which fails unless `CFBundleShortVersionString` in `Resources/Info.plist` equals the tag without the `v`. The in-app updater installs the `Avora.zip` that workflow uploads.
- That workflow signs with a Developer ID and notarizes. It needs the repository secrets `DEVELOPER_ID_P12` (base64), `DEVELOPER_ID_P12_PASSWORD`, `NOTARY_KEY` (the text of the App Store Connect `.p8`), `NOTARY_KEY_ID` and `NOTARY_ISSUER_ID`, and fails without them. It builds the tag, so a tag from before `Resources/Avora.entitlements` can't be notarized.
- The app runs with the hardened runtime. A new protected capability, such as Apple events, needs a key in `Resources/Avora.entitlements` or macOS blocks it without a prompt.
- `CHANGELOG.md` gets an entry per release.
- Tests skip pushes that only touch `docs/**`, `**.md` or the root `package.json` and lockfile.

- A sandboxed app may only read files the user picked, its own container and `~/Movies`, and it can't pass arguments to an app it opens. The listing text, screenshots and review notes are in `assets/app-store/`.

## Docs and site

- The root `package.json` belongs to the VitePress site in `docs/`, not to the app.
- `.github/workflows/deploy-docs.yml` deploys it to https://projects.halit.org/avora-screen-recorder/ on pushes to `main` that touch `docs/**`, `Resources/Brand/**`, `package.json` or `package-lock.json`.
- `DOCS_URL` overrides the site URL for a custom domain; the base path follows from it. `docs/public/robots.txt` and `docs/public/llms.txt` hardcode the Pages URL, so update them with it.
- The home page (`docs/index.md`) stays short, with the sections `#mcp`, `#using`, `#zoom`, `#backgrounds` and `#install`. Every detail goes in `docs/guide.md`. The README feature links point at both.
- The site is flat: no gradients, glows or grain outside the backdrops Avora itself offers. Red is for the logo, the main button and a running recording.

## Conventions

- Conventional-commit subject lines only, in English, with no body and no trailer.
- Work on a branch and open a pull request. The owner merges.
- No emoji in new text. Code comments are short, one line where possible, and explain why.
- The README follows the owner's template. Every image served from `halitsever-api.vercel.app` stays byte-for-byte; only the issue wrapper link may be corrected. `assets/readme-banner.webp` replaces the template's icon and `api/repo-title` image, so don't add them back.
- Version bumps in `Info.plist` and publishing releases are done by the owner.
