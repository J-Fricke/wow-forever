# Addons

Third-party addons come from **CurseForge**, organized in groups:
- **Live**: the set running on the PC (snapshot).
- **Ungrouped**: newly installed, waiting for a decision.
- **Gather**, **OSX**, **Disabled**: under evaluation, Mac-only, or tabled.

Our own addons live in this repo and update with `git pull`.
Last synced with CurseForge groups: 2026-12-04.

## Our addons (this repo)
| Addon | What it does |
|---|---|
| **AudioToggle** | `/at` switches between the headset and TV audio devices. |
| **GrimlightAuctions_Plus** | Footer buttons for Auctionator, Disenchantry and CraftShuffle tabs in Grimlight's AH window. Sends Grimlight's scan prices to Auctionator. Chat warning when the AH closes mid-scan. `/gaplus` shows status. |
| **ForeverHunterPets_Plus** | Keeps your Beast Training filters after Forever Hunter Pets briefly switches them all on to read the list. Snapshots your filters as the window opens and puts them back 2.5 s later. |
| **GuildOnline** | Left-click EllesmereUI's minimap Friends Online button to pin a list of online guild members (level, name, zone; hover for rank and notes). Click again or move away for 30 s to close. Right-click opens the Friends window. Click the header to collapse it to the header bar and again to open it; right-click the header to sort by location, level, class or rank. Drag to move it (it reopens there; `/gol reset` puts it back by the button). `/gol auto <s>` sets the delay (0 keeps it open). |
| **ShortStats** | Item tooltips show Equip: and Set: bonuses as short stats ("+12 Spell Power", "+1% Hit"). Hold Alt for the full wording; `/shortstats` toggles it. |
| **Disenchantry_Plus** | Solid backing under Disenchantry's windows so they read clearly. `/dplus <0-100>` sets the opacity (default 90). |
| **CompareKeeper** | Keeps the game's item comparison (with stat changes) up for item tooltips in addon windows: GearQuest, the AH, the dungeon journal. Moves the comparison out from under the cursor (Prepped's pick menu). `/ck` toggles. |
| **PartyOnTop** | Party and raid member dots stay on top of addon markers (EllesmereUI Map Markers: dungeons, raids, flight points; quest icons) on the world map. |
| **Attune_Plus** | A `<<` button beside Attune's List/Icons toggle collapses the side list, with a dropdown of the same list while collapsed; the window resizes down to 520 wide (Attune's own minimum is 1010) to sit beside the map. |
| **GearQuest_Plus** | Beside GearQuest's spec picker: `[-] Lv [+]` previews the hunt list at other levels (Shift: 5; right-click the level to return), and **Sta+** switches to a "+Sta" copy of your spec with Stamina ×1.5 (`/gqp sta <1-3>` changes it). |
| **Prepped_Plus** | Prepped's slot panel as a narrow list, one row per slot: `H: item name`, `N: item name`… The name's colour is its source (green wearing, blue rep, yellow quest, orange AH, white drop); the level in red before the name when above yours. A bar at each row's left ranks the upgrades in rarity colours (orange biggest, then purple, blue, green, white; grey none; below 60 from Prepped's item scores; `/pplus bars` lists the figures). Under the list, a one-line key for the bar colours, then one for the name colours. Everything else on the panel is gone (`/prep equip` still works). `/pplus <160-340>` sets the narrowest width. |

## Live
| Addon | Role | Setup notes |
|---|---|---|
| **EllesmereUI** (suite) | Main UI, including bags and the quest list | Quest list: EllesmereUI Quest Tracker, positioned in EllesmereUI's unlock mode. |
| **WoW Forever Suite** | Extras beyond EllesmereUI | Keep its bag modules (CombinedBags, BagSort, Inventory) and **Audio sync** switched off; AudioToggle handles audio. |
| **Grimlight Auctions** | AH: the single scanner, selling, ledger, Resell (flips), Disenchant tab | Scan light beside Close: green = done, yellow = busy or attention (hover for details), red = error. |
| **Auctionator** | Shared price source for other addons | Grimlight's prices arrive through GA Plus; Grimlight's scan keeps it current. |
| **CraftProfit Forever** | Craft cost and profit in the profession window | Reads prices through Auctionator. |
| **CraftShuffle Forever** | Which recipes to craft or disenchant, shopping tab | Requires CraftProfit. |
| **Disenchantry** | One-click disenchant, item safeguards | Reads prices through Auctionator. |
| **Questie** + QuestieDB | Quest markers on the map and minimap | In `/questie` → Tracker, set its tracker **off** so EllesmereUI's quest list shows. |
| **GearQuest Forever** | Leveling gear upgrades: pick a slot, pick a hunt, track it | |
| **GatherMate2** + GatherMate2_Data | Herb and ore nodes on the map and minimap | `/gathermate` → Import GatherMate2Data (Auto Import on). Filters per character. Its retail Storage add-ons ship with it and stay dormant. |
| **Better Fishing Forever** | One-key fishing | |
| **DungeonJournal** | Dungeon bosses, loot and quests | |
| **Attune** | Raid attunement and dungeon quest progress | |
| **Forever Range Tracker** | Hunter range and auto-shot tracking | |
| **Forever Hunter Pets** | Which beast teaches each pet ability rank, and where | |
| **GuildPilot** | Guild roster, attendance, raid night | |
| **WhereYouAt** | Leader's zone in the group finder | |
| **OlympusMute** | Hides chat and invites from listed guilds | |

For the Hunter's skinning: turn on **skinning levels** in EllesmereUI's GatherSkill settings.

## Per-Machine Setup
One-time steps on each machine (settings live in that machine's `WTF/`):
- [ ] **GatherMate2:** `/gathermate` → Import → tick GatherMate2Data, set **Auto Import** on, click Import.
- [ ] **Questie:** `/questie` → Tracker → tracker **off**.
- [ ] **Forever Suite:** bag modules (CombinedBags, BagSort, Inventory) and **Audio sync** off.
- [ ] **EllesmereUI:** GatherSkill → **skinning levels** on (Hunter).
- [ ] **Grimlight Enchanting** (+ Messages): in the AddOn list's character dropdown, enabled for the **mage** only.
- [ ] **Better Fishing Forever:** Options → Keybindings tab → AddOns → "Fish (cast, hook, lure)" = `'` (equips the pole, lures, casts, hooks). In BFF's own tab, leave the **Fish key empty**: the same key in both places stops it from equipping the pole. Simple mode; Shift-drag moves the bar.
- [ ] **Grimlight Auctions:** one complete scan (green light), then `/gaplus` shows "sent to Auctionator".

## Ungrouped (decide)
| Addon | Recommendation |
|---|---|
| **Grimlight Enchanting** | **Live** for the mage: Enchanting Powerlevel planner using Grimlight's prices, enchant-service desk, disenchant records that sharpen Grimlight's Disenchant tab. |
| **Grimlight Messages** | Optional companion to Grimlight Enchanting for customer whispers. |
| **Grimlight Gold Scanner** | Table it: estimates other players' wealth on hover. |
| **EnhancedQuestTracker** | Remove: EllesmereUI's quest list covers it. |

## Gather (evaluation)
GatherMate2 (Live) is the current pick. GatherLite, Gatherly, NodeSight and Gathering (loot tracker) wait here. Gatherly builds on GatherMate2's data if routes appeal at 60.

## OSX (Mac only)
ForeverPlusPlus, Keep or Toss: Forever.

## Disabled
Better Fishing (Better Fishing Forever replaces it), GatherWise + GatherWise Databank (GatherMate2 replaces them).

## Rules of thumb
- **One scanner:** Grimlight scans, and every other addon reads its prices through Auctionator. Wait for Grimlight's green light before closing the AH.
- **One addon per job:** when a suite and a standalone addon cover the same thing, keep one active.
