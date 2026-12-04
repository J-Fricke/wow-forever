# Addons

Installed through **CurseForge** on both machines, except our own addons (in this repo, updated with `git pull`).
Last reviewed: 2026-12-04, from the Mac install. The PC also has raid and nice-to-have addons not listed here.

## Our addons (this repo)
| Addon | What it does |
|---|---|
| **AudioToggle** | `/at` switches between the headset and TV audio devices. |
| **GrimlightAuctions_Plus** | Footer buttons for Auctionator, Disenchantry and CraftShuffle tabs in Grimlight's AH window. Sends Grimlight's scan prices to Auctionator. Warns when the AH is closed mid-scan. `/gaplus` shows status. |

## Keep
| Addon | Role | Notes |
|---|---|---|
| **EllesmereUI** (suite) | Main UI | Set up on the PC. On the Mac it still shows the first-run module picker. |
| **Forever Suite** | Extras EllesmereUI doesn't cover | Turn off its bag modules (CombinedBags, BagSort, Inventory) and **Audio sync** (it overrides AudioToggle). |
| **Grimlight Auctions** | AH: scanning, selling, ledger, Resell (flips), Disenchant tab | **The only scanner.** Its scan light sits beside Close: green = done, yellow = busy or needs attention (hover for details), red = error. |
| **Auctionator** | Shared price source for other addons | Prices come from Grimlight through GA Plus. **Don't use its Full Scan.** |
| **CraftProfit** | Craft cost and profit in the profession window | Uses Auctionator's prices, so Grimlight's. Its own Scan button isn't needed. |
| **CraftShuffle** | Which recipes to craft or disenchant, plus a shopping tab | Requires CraftProfit. |
| **Disenchantry** | One-click disenchant, item safeguards | The only addon with a disenchant button. Prices come through Auctionator. |
| **KeepOrToss** | Shows what items are used for, marks vendor junk | Labels only, doesn't sell. |
| **NodeSight** | Finds herb and ore nodes: sparkles, compass, next-node arrow | Replaces GatherWise for node farming (trial). |
| **BetterFishingForever** | One-key fishing | Forever-specific version. |
| **ForeverDungeonJournal** | Dungeon boss, loot and quest journal | |
| **ForeverRangeTracker** | Hunter range and auto-shot tracking | |
| **Forever++** | Small default-UI additions | Check against EllesmereUI QoL for duplicates. |
| **GuildPilot** | Guild roster, attendance, raid night | |
| **WhereYouAt** | Leader's zone in the group finder | |

## Trial (disabled; remove if not missed)
| Addon | Replaced by |
|---|---|
| GatherWise, GatherWise_Databank | NodeSight. In EllesmereUI's GatherSkill settings, turn on skinning levels for the Hunter. |

## Disabled
| Addon | Why |
|---|---|
| AutoSellJunk (ours, not in this repo) | Junk selling is built into other addons. |

## Removed
| Addon | Why |
|---|---|
| Baganator, Syndicator | EllesmereUI Bags handles bags. Syndicator only supported Baganator. |
| BetterFishing | Duplicate of BetterFishingForever. |

## Rules of thumb
- **One scanner:** Grimlight scans, everything else reads its prices through Auctionator. Wait for Grimlight's green light before closing the AH.
- **One addon per job:** when a suite and a standalone addon do the same thing, turn one off.
