# Black Ops Wii launcher for iPhone

The app displays as **Black Ops** on the Home Screen with the supplied artwork. Import your own Wii
disc image. When the app next starts, it looks for a supported Black Ops
Wii disc ID and opens the game through the fork's normal JIT and emulation
flow. This kit supplies the launcher patch and build workflow. The game
and the device pairing file are separate.

## Build on GitHub from Windows or Mac

1. Extract this ZIP. Create an empty GitHub repository and commit the
   extracted contents at its root, including the hidden `.github` folder.
   Never put your game image or pairing file in the repository.
2. Open **Actions → Build Black Ops IPA → Run workflow**. The workflow
   requests the same Xcode 27 runner label as the upstream fork. The
   repository needs access to that runner.
3. Download **Black-Ops-IPA** from the run's artifacts and extract the
   unsigned `Black-Ops.ipa`.

On a Mac with Xcode 27 and Homebrew, you can also run
`brew install cmake ninja bartycrouch` followed by `bash build.sh`.

## Install and launch

1. Sideload the IPA through SideStore as a standalone app. Keep the helper
   extension if prompted.
2. Open **Black Ops**. In **Settings → Debug → JIT Method**, choose
   **Built-in StikJIT** and import your phone's pairing file if prompted.
3. Connect LocalDevVPN and import your Wii disc image from the **Software**
   tab. Close the app from the app switcher, then tap **Black Ops** on the
   Home Screen to test cold launch.

The launcher uses CelloSerenity's DolphiniOS fork under GPL-2.0-or-later.
The source revision is pinned in `build.sh`, and `black-ops.patch` records
the launcher changes.
