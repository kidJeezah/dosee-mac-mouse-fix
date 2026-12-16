# Divinity: Original Sin Enhanced Edition — Mac mouse fix

Fixes clicks going through inventory windows and tooltips showing the wrong item. Tested on a MacBook Air M4 with the macOS Steam release of the first game, build 9676486. Unofficial beta.

## [Download the installer](https://github.com/kidJeezah/dosee-mac-mouse-fix/raw/refs/heads/main/Install.zip)

1. Quit the game and **quit Steam** with ⌘Q.
2. Unzip the download and double-click **Install.command**.
3. When you see **Installed**, reopen Steam and click **Play**.

**To uninstall**, quit the game and Steam, open the same file again and type `REMOVE`.

The installer creates a patched copy in `~/.dosee-mouse-fix` and sets the game's launch option for the last Steam account that played it. Your game files and saves stay untouched. If you already use custom launch options, the installer stops. Save and clear them first if you want to switch.

**Trouble launching?** Clear the game's Launch Options under Steam → Properties → General to play normally. If the installer reports an unsupported build, leave the original files in place.

[View the Bash script](Install.command) · [Technical notes](docs/technical.md) · [Forum posts](docs/forum-posts.md)
