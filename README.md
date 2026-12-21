# WoW: Forever — Addons & Notes

Personal addons and notes for **WoW: Forever**. The repo root is the WoW: Forever client folder (`_forever_`). `.gitignore` ignores everything by default, so only the files listed there are tracked. Game files, `WTF/` and CurseForge addons stay local.

## How it works
- **Mac:** write and edit addon code here, then commit and push.
- **Windows PC (where I play):** `git pull` in the client folder, then `/reload` or restart the game. The PC only pulls. Setup steps are in [deploy.md](deploy.md).
- **Third-party addons** come from CurseForge on each machine. The list and the reasons are in [ADDONS.md](ADDONS.md).

## Our addons
| Addon | What it does |
|---|---|
| [AudioToggle](Interface/AddOns/AudioToggle/) | `/at` switches between the headset and TV audio devices. |
| [GrimlightAuctions_Plus](Interface/AddOns/GrimlightAuctions_Plus/) | AH tab fixes for Grimlight Auctions, plus a bridge that sends Grimlight's scan prices to Auctionator for every other addon. `/gaplus` shows status. |
| [ForeverHunterPets_Plus](Interface/AddOns/ForeverHunterPets_Plus/) | Keeps your Beast Training filters (e.g. "Already known" off) after Forever Hunter Pets reads the window. |
| [GuildOnline](Interface/AddOns/GuildOnline/) | Click EllesmereUI's minimap Friends Online button to pin a list of online guild members with levels and hover details. Left-click whispers; right-click opens Whisper, Invite, Add Friend, Who and Ignore. |
| [ShortStats](Interface/AddOns/ShortStats/) | Item tooltips show Equip: bonuses as short stats ("+12 Spell Power", "+1% Hit"). |
| [Disenchantry_Plus](Interface/AddOns/Disenchantry_Plus/) | Solid backing under Disenchantry's windows; `/dplus <0-100>` sets the opacity. |
| [CompareKeeper](Interface/AddOns/CompareKeeper/) | Item tooltips in addon windows (GearQuest, AH, dungeon journal) keep the game's comparison with stat changes, placed clear of the cursor (Prepped's pick menu). `/ck` toggles. |
| [PartyOnTop](Interface/AddOns/PartyOnTop/) | Party and raid members stay on top of addon markers (EllesmereUI Map Markers, quest icons) on the world map. |
| [Attune_Plus](Interface/AddOns/Attune_Plus/) | Collapse Attune's side list and resize its window narrower. |
| [GearQuest_Plus](Interface/AddOns/GearQuest_Plus/) | Level look-ahead and a Stamina-weighted spec switch for GearQuest. |
| [Prepped_Plus](Interface/AddOns/Prepped_Plus/) | Prepped's slot panel as a narrow `H: item name` list, coloured by source (wearing, rep, quest, AH). |

New addon: create `Interface/AddOns/<Name>/` and add it to `.gitignore`'s allow list (both the `!/Interface/AddOns/<Name>/` lines and the `!Interface/AddOns/<Name>/` line), or git will ignore it. More detail in [ADDON-DEV.md](ADDON-DEV.md).

## Notes
| File | Contents |
|---|---|
| [ADDONS.md](ADDONS.md) | Installed addons: keep, trial, removed, and why. |
| [gold.md](gold.md) | AH routine for the mage bank alt. |
| [hunter.md](hunter.md), [shaman.md](shaman.md), [warrior.md](warrior.md) | Class notes. |
| [deploy.md](deploy.md) | One-time Windows setup (pull only, no key needed). |
| [handoff/](handoff/) | Task briefs from Claude project threads for a local session to pick up (see [CLAUDE.md](CLAUDE.md)). |

