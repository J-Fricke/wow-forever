# Addon Development Guide

This repository focuses on **custom addon development** for WoW: Forever. It's designed for cross-platform development with Mac handling code and Windows as the gaming rig.

## Repository Structure

- **`Interface/AddOns/`** — Custom addons maintained in this repo
  - Each addon in its own folder (e.g., `AudioToggle/`)
  - Addons are tracked and versioned
- **CurseForge Addons** — Managed separately on Windows, ignored by git
- **WTF/** — Player state (macros, keybinds, settings) — NOT tracked

## Addon Anatomy

Each addon folder contains:
```
AudioToggle/
├── AudioToggle.toc          # Addon metadata (name, version, files)
├── AudioToggle.lua          # Main addon code
├── Locales/
│   └── enUS.lua             # English strings
├── README.md                # Addon documentation
└── [other .lua files]
```

### TOC File Example
```
## Interface: 110100
## Title: Audio Toggle
## Author: J-Fricke
## Notes: Quick audio on/off toggle
## Version: 1.0.0
## SavedVariablesPerCharacter: AudioToggleDB

AudioToggle.lua
Locales/enUS.lua
```

## Development Workflow

### On macOS (Development Machine)
1. Edit addon code in `Interface/AddOns/YourAddon/`
2. Commit changes:
   ```bash
   cd /Applications/World\ of\ Warcraft/_forever_
   git add Interface/AddOns/YourAddon/
   git commit -m "Addon: YourAddon - Add feature X"
   git push origin main
   ```

### On Windows (Gaming Rig)
1. Run sync script to pull latest addons
2. Addons auto-load when you launch WoW
3. Test your changes in-game

## Adding a New Addon

1. Create folder: `Interface/AddOns/MyAddon/`
2. Add files (at minimum: `.toc` and `.lua`)
3. Test locally (optional)
4. Commit and push:
   ```bash
   git add Interface/AddOns/MyAddon/
   git commit -m "Add MyAddon addon"
   git push
   ```

## Version Numbering

Use semantic versioning in TOC files:
- `## Version: 1.0.0` — Major.Minor.Patch
- Bump patch for bugfixes
- Bump minor for features
- Bump major for breaking changes

## Windows Sync Script (sync.ps1)

The Windows gaming rig uses `sync.ps1` to:
1. Pull latest code from this repo
2. Extract addon folders to `Interface/AddOns/`
3. Launch WoW
4. **Does NOT sync back** (one-way pull only)

## Best Practices

- **Keep addons self-contained** in their folders
- **Document** your addon's purpose and usage
- **Test on Windows** before major commits (this is the gaming rig)
- **Use clear commit messages** ("Addon: YourAddon - brief description")
- **Don't track CurseForge addons** (they're managed separately)
- **Don't track WTF/** (player state is local only)

## Useful Resources

- [WoW Addon Development](https://wowwiki.fandom.com/wiki/Creating_a_World_of_Warcraft_addon)
- [Lua API Reference](https://wowwiki.fandom.com/wiki/World_of_Warcraft_API)
- Interface version for WoW: Forever (check in-game: `/dump GetBuildInfo()`)

## Questions?

See specific addon README.md files for addon-specific documentation.
