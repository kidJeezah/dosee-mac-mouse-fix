# Divinity: Original Sin Enhanced Edition — macOS mouse fix

[Русская инструкция](docs/README.ru.md) · [How it works](docs/technical.md) · [Forum posts](docs/forum-posts.md)

**Unofficial beta · v0.1.0-beta** for the first game's macOS Steam release.

If a tooltip shows the item behind your inventory or a click selects a window underneath, this patch may help. It also aims to keep the item icon visible while dragging.

| Tested | Result |
| --- | --- |
| MacBook Air M4, Steam build 9676486, Intel game under Rosetta | Overlapping inventories, hover and drag icons worked in a short play test |
| Other Macs, stores and long play sessions | Unverified |

The installer checks the exact game and library hashes. It builds a separate copy of Iggy from your installation. It does not modify the game bundle, saves or Steam settings. No game files are included. This project is independent of Larian Studios.

## Install

1. Quit the game. [Download the source ZIP](https://github.com/kidJeezah/dosee-mac-mouse-fix/archive/refs/heads/main.zip) and unzip it. Rename the extracted folder to `dosee-mac-mouse-fix` and put it in your Mac home folder (Finder → Go → Home). Keep it there while using the fix.
2. Review [patch.zsh](patch.zsh) and [steam.zsh](steam.zsh). Open Terminal and run this command once.

   ```sh
   /bin/zsh ~/dosee-mac-mouse-fix/patch.zsh
   ```

   **Another Steam library?** Append a space to that command and drag the game's `Divinity - Original Sin.app` from Finder into Terminal before pressing Return.
3. When you see **Ready**, copy only the last line printed by the script, including `%command%`. Open Steam → Library → right-click the game → Properties → General → Launch Options. Save any existing options elsewhere, then replace them with that line.
4. Launch from Steam. Move the pointer across two overlapping inventory windows, pause over an item and check its tooltip. Drag an inexpensive item between empty slots and check that its icon follows the pointer.

The script uses macOS tools including `codesign` for local ad hoc signing. No administrator access is needed. The generated library in `local/` belongs to your installation. Do not upload it.

## Undo or troubleshoot

**To revert**, quit the game, clear Launch Options or restore your previous options, then relaunch. You can now delete the extracted folder.

- **Game not found** — use the custom library instructions above.
- **Unsupported game build** — an input hash differs. Restore the original launch options. Never bypass the checks.
- **Steam stops launching the game** — revert first. If you moved the folder, run setup again and copy the new launch line. Keep macOS security protections enabled.
- **Something else went wrong** — [open an issue](https://github.com/kidJeezah/dosee-mac-mouse-fix/issues/new). Include Mac model, macOS version, Steam build, steps to reproduce and what happens with the patch disabled. Remove personal paths and account details. Please test trading, crafting and split inventories if you use them.
