# Addon Development

How our own addons are built and shipped. Overview of the repo: [README.md](README.md).

## Workflow
1. **Edit on the Mac** in `Interface/AddOns/<Name>/`.
2. **Syntax check:** `luac -p Interface/AddOns/<Name>/*.lua` (Homebrew `lua`).
3. **Commit and push** to `main`.
4. **On the PC:** `git pull`, then `/reload`. **Restart the game** when an addon is new, or has new files or new SavedVariables. `/reload` doesn't pick those up.

The Mac has a WoW: Forever client too, which is handy for a quick look, but the PC is where things get tested for real. Each machine keeps its own `WTF/` settings and saved data.

## New Addon Checklist
1. Create `Interface/AddOns/<Name>/` with a `.toc` and at least one `.lua`.
2. **Add it to `.gitignore`'s allow list**, or git silently ignores it:
   ```gitignore
   !/Interface/AddOns/<Name>/
   !/Interface/AddOns/<Name>/**
   ...
   !Interface/AddOns/<Name>/
   ```
   (Copy the existing `AudioToggle` / `GrimlightAuctions_Plus` lines.)
3. Add a row to the "Our addons" tables in [README.md](README.md) and [ADDONS.md](ADDONS.md).

## TOC Template
```
## Interface: 16001
## Title: My Addon
## Author: J-Fricke
## Notes: One line on what it does.
## Version: 0.1.0
## Dependencies: SomeAddon          (only if it can't work without it)
## OptionalDeps: OtherAddon         (load after these if present)
## SavedVariables: MyAddonDB        (account-wide; PerCharacter for per-char)
## Category: Quality of Life        (AddOn list section; match related addons)
## Group: ParentAddon               (only for a sub-addon: nests it under the parent)
## IconTexture: Interface\Icons\INV_Misc_Horn_01   (built-in icon; a sub-addon reuses its parent's)

MyAddon.lua
```
Pick built-in icon names that other Forever addons already use (search `Interface\Icons` in `Interface/AddOns`), which confirms they exist in this client.
`16001` is WoW: Forever's interface version. A wrong number makes the game mark the addon "out of date". Check with `/dump select(4, GetBuildInfo())`.

Versions follow `Major.Minor.Patch`: patch for fixes, minor for features.

## Code Conventions
- **No globals** except SavedVariables, slash commands and anything deliberately shared. Use `local`, or the private table: `local ADDON, ns = ...`.
- **Read SavedVariables on `ADDON_LOADED`** (for your own addon name), not when the file loads. They aren't loaded yet at that point.
- **Chat output** gets a colored prefix, e.g. `|cFF87CEEB[MyAddon]|r`.
- **Working with other addons:** prefer their public API (e.g. `Auctionator.API.v1`) or global frames. Never write to another addon's saved data unless it's through a function that addon itself uses (GA Plus's bridge uses `Auctionator.Database:SetPrice`). Check that what you read still has the expected shape, and turn the feature off with one chat line if it doesn't.

## The WoW: Forever API
Forever is its own client flavor: Classic-era content (level 60, Classic tables) on a modern client (`C_AuctionHouse`, modern AH frames). Docs for either retail or Classic can be wrong for it.
- **Check calls in-game with `/dump`** before trusting docs or AI suggestions.
- **Installed addons are the best reference**, because they're known to work on Forever. Read their code in `Interface/AddOns/` (Grimlight Auctions, CraftProfit, NodeSight and Auctionator are well written).

## Debugging In-Game
- `/fstack`: which frame is under the mouse (names, parents).
- `/etrace`: which events fire.
- `/dump <expr>`: print any value.
- Turn on Lua errors (`/console scriptErrors 1`), or install BugGrabber + BugSack.

## References
- [warcraft.wiki.gg](https://warcraft.wiki.gg/wiki/World_of_Warcraft_API): the WoW API reference.
- VS Code extension **WoW API** (`Ketho.wow-api`): autocomplete and type info for the WoW API.
