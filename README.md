# Divinity: Original Sin Enhanced Edition — Mac mouse fix

Fixes clicks going through inventory windows and tooltips showing the wrong item. Tested on a MacBook Air M4 with the macOS Steam release of the first game, build 9676486. Unofficial beta.

## Let Codex or Claude Code install it

Use a session with Terminal access on your Mac. [Send it this text file](docs/install-with-ai.txt) or copy the prompt below.

<details>
<summary>Show the prompt</summary>

```text
Install the mouse click-through fix for Divinity: Original Sin Enhanced Edition on this Mac (Steam app 373420). Do the installation for me and reply in my language.

Use this exact installer. Download it to a temporary folder, or use a matching local copy.
https://raw.githubusercontent.com/kidJeezah/dosee-mac-mouse-fix/ebb0b796e1326e90a61bdb8ff4616741830268b9/Install.command

Verify its SHA-256 before running it:
dd7e0489d565b933228a1a82ed64b3bac110dd54fa2a684264a445f1e52dd259

Read the script first. Stop if the hash differs or the game build is unsupported. If the game or Steam is running, ask me to quit it and wait. Preserve existing custom launch options. Never use sudo, disable macOS protections, edit the original game files or touch saves.

Run the verified script with /bin/bash and the argument install. It should create a patched copy in ~/.dosee-mouse-fix and set only this game's launch option for the last Steam account that played it. If already installed, verify it instead of reinstalling.

Check the installed library's signature and checksum and the game's Steam launch option. Report what you verified, how to test overlapping inventories and dragging, and how to uninstall. If blocked, explain the exact issue. Don't claim an in-game test unless you actually ran one.
```

</details>

## [Install it yourself](https://github.com/kidJeezah/dosee-mac-mouse-fix/raw/refs/heads/main/Install.zip)

1. Quit the game and **quit Steam** with ⌘Q.
2. Unzip the download and double-click **Install.command**.
3. When you see **Installed**, reopen Steam and click **Play**.

**To uninstall**, quit the game and Steam, open the same file again and type `REMOVE`.

The installer creates a patched copy in `~/.dosee-mouse-fix` and sets the game's launch option for the last Steam account that played it. Your game files and saves stay untouched. If you already use custom launch options, the installer stops. Save and clear them first if you want to switch.

**Trouble launching?** Clear the game's Launch Options under Steam → Properties → General to play normally. If the installer reports an unsupported build, leave the original files in place.

[View the Bash script](Install.command) · [Technical notes](docs/technical.md) · [Forum posts](docs/forum-posts.md)
