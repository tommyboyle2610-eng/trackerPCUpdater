# Second Life UK Tracker for Windows

The Windows version of the Second Life UK repair business tracker. Installers are on the [Releases](../../releases/latest) page, and the app updates itself from there.

## What's here

| File | What it is |
| --- | --- |
| `index.html` | The whole tracker: layout, styles and code. **This is the file to edit.** |
| `build.js` | Packs `index.html` into the program and makes the installer |
| `installer.nsi` | Installer script |
| `assets/` | Icon and installer pictures |
| `base/` | The original 1.0.1 program that each version is built from |

The Rust (Tauri) code for the 1.0.1 program isn't here because it no longer exists. Everything in the tracker itself can be changed through `index.html`. Changing the window, the title bar's native side or the updater would mean writing a new Tauri program.

## Making a new version

You need [Node.js](https://nodejs.org) and [NSIS](https://nsis.sourceforge.io).

1. Edit `index.html`.
2. Raise `PAGE_APP_VERSION` near the "Windows app" part of `index.html`. Use one digit in each place: after 1.0.9 comes 1.1.0.
3. Run `node build.js`. The installer appears in `dist/`.
4. Try the installer, then publish a release. The tag must be the version number, and the installer must be attached:

   ```
   gh release create 1.0.7 dist/Second.Life.UK.Tracker.Setup.v1.0.7.exe --title 1.0.7 --notes "What changed"
   ```

Installed apps offer the update once the release is published.

## Good to know

- `index.html` has to fit in a fixed space inside the program. The build says how much is used and stops if it's too big.
- The website version lives in the [Track](https://github.com/tommyboyle2610-eng/Track) repository. The two pages are nearly the same, but this one has the app's title bar and updater, so make shared changes in both.
- This repository is public, so anything in it can be read by anyone. Do not add tokens or customer details.
