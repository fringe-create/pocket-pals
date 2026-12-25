Pocket Pals for macOS

Use a Mac with Xcode and the macOS SDK already installed. The tested
configuration is Apple silicon and macOS 26.2. No third-party dependencies.
In Terminal, change to this extracted folder and run

    sh build.sh test
    open "./Pocket Pals.app"

The script compiles the Swift sources with swiftc, uses a local .build
directory, runs motion and render tests and copies the result beside this
file. Omit "test" for a normal build. Quit any running version before rebuilding.
This is a local development build without Developer ID signing or notarization.
Keep macOS security protections enabled if launch is blocked.

Select a character, move the pointer and try the Tricks tab. Sound is off
initially. Close the playground to leave the pet running. Use the Dock icon
to reopen it and Command-Q to quit. No privacy permissions are requested.
Preferences reset on quit. Full-screen apps can obscure the pet.

See Sounds/CREDITS.txt for the recordings, edits and licenses. No additional
license for the original code or artwork is granted in this archive.
