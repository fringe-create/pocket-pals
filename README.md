# Pocket Pals

A browser playground and an optional Mac desktop companion featuring Sophie the beagle, Pip the dinosaur and Marmalade the ginger cat.

## Play

Open the GitHub Pages site for this project, or open `docs/index.html` locally with the whole docs folder intact. All art, sounds and scripts are local. No account, server-side code, install or build is required for the browser version.

Choose a pal. Move or tap in the meadow, drag and toss the striped ball, choose a trick or leave the pointer still for a nap. Left and right clicks lift different paws. Middle click sends a heart. Scroll to roll, or shake the pointer to wiggle. The sliders button opens play settings. Turn sound on and try Speak. Muting stops playback immediately. Regular clicks have a 2.5-second sound cooldown.

The browser companion stays inside the meadow. Modern JavaScript, Canvas, WebP and Pointer Events are required. Sound needs a user gesture. Touch users can use the trick buttons for mouse-only gestures. Settings reset on reload.

## Mac downloads

- [Apple silicon app ZIP](docs/downloads/Pocket-Pals-arm64.zip) for **macOS 26 or later**. Extract the ZIP before opening the app. This ad hoc signature provides no verified developer identity. The app is **not Developer ID signed or notarized**. Gatekeeper may block a downloaded copy. Do not weaken security settings to open it.
- [Native Swift source ZIP](docs/downloads/Pocket-Pals-source.zip) for building locally on a Mac with Xcode and its SDK. Extract and follow README.txt inside. No third-party packages. Intel and older macOS releases are untested.
- [SHA-256 checksums](docs/downloads/SHA256SUMS.txt). From the folder containing both ZIPs and the checksum file, run `shasum -a 256 -c SHA256SUMS.txt`. These hashes check file integrity, not publisher identity.

The desktop pet uses a click-through overlay and samples pointer position and aggregate mouse event counts. It needs no Accessibility, Input Monitoring or Screen Recording permissions. It works offline. It adds no login item.

Click the **character portrait in the menu bar** to choose Sophie, Pip or Marmalade, toggle Animal Sounds, open the playground or settings, or quit. Closing the playground keeps the app running without a Dock icon. **Turn Desktop Pal Off** hides the pet and stops animation and current audio. The portrait closes its eyes and still follows character changes. Choose **Turn Desktop Pal On** to resume. Preferences reset on quit. Some full-screen or system windows may hide the pet. Multi-display geometry has simulated coverage. Physical multi-monitor testing is incomplete.

## Hosting

The repository root contains this README, the docs folder and the [native Swift source](native/) included in the source ZIP. For branch-based GitHub Pages hosting, select the branch containing these files and the **/docs** directory. Keep its directory structure and case unchanged. For local HTTP testing from this directory, use `python3 -m http.server 8000 --bind 127.0.0.1 --directory docs` and open http://127.0.0.1:8000/.

## Credits and rights

The original Pocket Pals drawings and animations were rendered from the Swift app. The interactions take inspiration from Cat Cursor. No Cat Cursor source or assets are included. [Recording credits, license links and edits](docs/sounds/CREDITS.txt) accompany both downloads. Marmalade’s adapted recording retains CC BY-SA 3.0. Sophie and Pip use CC0 and public-domain material. No separate open-source license has been selected for the original app, site or artwork.
