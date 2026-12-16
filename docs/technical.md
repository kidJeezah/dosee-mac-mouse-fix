# Why stationary hover can fail

On the tested build, Divinity clears its result buffer before calling IggyPlayerDispatchEventRS. For a type 7 move with unchanged coordinates, the original handler can return success without writing the hit flags. The game then sees zero and can pass input to a lower window.

Forcing every duplicate through the full move handler fixed click-through in an early test, but the held item icon disappeared. Exempting held-button moves brought click-through back.

## Current patch

[Install.command](../Install.command) replaces 69 bytes starting at file offset `0x261cb` in a private copy of the exact supported Intel library. See [branch.s](../branch.s) between Lstart and Lprocess. The surrounding code in that file is a test harness.

For identical coordinates, the replacement checks the existing target at player offset `0x2a00` against null and the root at `0x26b0`. It sets bit 0 for a non-root target when the result pointer exists. This follows the target check observed in the motion handler. It works with either button state and avoids dispatching another move. New coordinates continue through normal processing. Other events use the stored pointer coordinates.

The target may become stale when an interface changes under a stationary cursor. Please report any such cases. Other versions may use different layouts.

## Developer check

On a Mac with clang and Intel execution support, run `/bin/zsh tests/run.zsh` from the repository root. It runs 60 synthetic cases and compares the embedded replacement bytes against the compiled harness. These tests do not exercise real UI rendering or save data.
