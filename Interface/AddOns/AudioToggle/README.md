# AudioToggle Addon

Quick audio device and volume toggle for switching between headset and speaker configurations.

## Features

- **Toggle audio profile** between two configurations using `/at`
- **Headset mode:** Device 1 at 0.05 volume (default)
- **TV mode:** Device 2 at 0.30 volume
- **Persistent settings:** Remembers current profile across sessions
- **CLI commands:** Set volume, check status, sync from slider
- **Cache sync:** Updates stored settings when you adjust the game's audio slider

## Commands

```
/at              - Toggle between Headset and TV audio profiles
/at status       - Show current device and volume settings
/at set <vol>    - Manually set volume (0.0 to 1.0)
/at sync         - Sync current volume from game's audio slider
```

## Usage

**Switch from headset to TV:**
```
/at
```

**Check what's currently active:**
```
/at status
> [AudioToggle] TV (Device 2) - Volume: 0.30
```

**Manually adjust volume:**
```
/at set 0.25
```

## Settings

Saved settings are stored per-character in `AudioToggleDB`:
- `profile` - Active profile (1 = Headset, 2 = TV)
- `volumes` - Saved volume per profile (`/at set` and `/at sync` update the active one)

## Version History

- **v1.2** - Bug fixes
  - Toggle now actually switches the output device (`Sound_OutputDriverIndex` + sound system restart)
  - Saved settings load correctly (init on `ADDON_LOADED`)
  - Volume is remembered per profile instead of being reset on toggle
  - No global functions leaked
- **v1.1** - Initial release
  - Toggle between two audio profiles
  - Persistent saved settings
  - CLI-based control

## Author

J-Fricke

## License

Personal use addon for WoW: Forever
