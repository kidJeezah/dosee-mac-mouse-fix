# Community posts

Copy the text under the relevant heading. The links to existing discussions are for finding the right thread.

## Steam Community

[Existing thread about UI bugs on MacBook Pro M2](https://steamcommunity.com/app/373420/discussions/0/695375393909158152/)

I ran into the same problem on a MacBook Air M4. I could see an inventory item under the pointer, but the tooltip or click sometimes went to the window behind it.

I put together a small unofficial fix for the macOS Steam version of Divinity: Original Sin Enhanced Edition. In my first tests I could hover over overlapping inventories and drag items with the icon visible again.

You can double-click the installer or copy the prompt in the README into Codex or Claude Code on your Mac.

https://github.com/kidJeezah/dosee-mac-mouse-fix

The script checks your game files and makes a separate patched copy of the UI library on your Mac. To undo it, quit Steam, run the installer again and type REMOVE. I’ve only tested build 9676486 so far. If you try it on an M2, I’d love to know whether it also helps with the hotbar and character portraits.

## Larian Studios forum

[Existing macOS interface thread](https://forums.larian.com/ubbthreads.php?Number=949702&ubb=showflat)

I found a reproducible case of mouse input passing through overlapping windows in the macOS Steam build of D:OS Enhanced Edition. Open two inventories, position a top item over another item, then stop moving the pointer and watch the tooltip before clicking.

In the build I examined, the game clears its result buffer before calling IggyPlayerDispatchEventRS. When the coordinates repeat, the move handler can return success without writing the hit flags. The game then sees an empty result. Forcing another full move event caused the dragged item icon to disappear in my tests.

My workaround checks Iggy’s current UI target on repeated coordinates and returns the hit bit without dispatching a second move. Initial testing on a MacBook Air M4 with Steam build 9676486 fixed both symptoms for me. I’d appreciate independent testing, especially when an inventory closes under a stationary cursor.

Technical notes, source and rollback instructions — https://github.com/kidJeezah/dosee-mac-mouse-fix

## Reddit · r/macgaming

**Title**

Divinity: Original Sin Enhanced Edition on Mac — beta fix for clicks going through inventory windows

**Body**

When I stopped moving the pointer over an item, the tooltip sometimes showed something underneath the inventory. Then I’d click and select the wrong thing. I eventually traced one cause to how the game handles repeated mouse coordinates.

I made a small patch and tested it on my M4 MacBook Air. Overlapping inventories and the icon that follows the cursor when dragging now work in my short tests. I’m looking for feedback from other Mac users.

https://github.com/kidJeezah/dosee-mac-mouse-fix

It’s for the first game, macOS Steam build 9676486. Quit Steam, unzip the download and double-click Install.command. It builds a separate library from your installed copy and sets the launch option for you. Run it again with Steam closed to uninstall.

If you try it, which Mac and macOS version are you using? Do tooltips, trading and dragging between inventories work for you?

## Reddit · r/DivinityOriginalSin

**Title**

[DOS1 EE, macOS] Fix for selecting the item behind an inventory window

**Body**

Has anyone else had the wrong item light up when two inventories overlap? My Mac kept selecting things behind the top window. I made a small unofficial fix that worked in a short test on an M4 MacBook Air, including the drag icon.

Source, instructions and rollback — https://github.com/kidJeezah/dosee-mac-mouse-fix

The script only accepts the game files I tested from the macOS Steam release, build 9676486. It leaves the original installation alone. I’d especially like to hear how it behaves during crafting and trading.
