# Handoff: "Today's buy/sell list" tool for the mage bank alt

**Status:** open

For the local Claude session (VS Code / CLI) that can read the WoW: Forever folder. See `handoff/README.md`.

## Context
- Repo: J-Fricke/wow-forever. Done so far:
  - `gold.md`: AH-only daily routine for the level 10 Gnome Mage bank alt in Ironforge (Tailoring ~120, Enchanting 150). Crafts are priced from AH/vendor mats; mail from mains is a bonus only.
  - GoldLedger (removed before merge; code is in commit `55264c4` if needed): prototype mail ledger + sell-through report. It **mostly duplicates Grimlight Auctions' own ledger**, and its name and `/gl` clash with an existing CurseForge addon. Likely to be dropped or folded into GrimlightAuctions_Plus. Pending: does `/ga dashboard` show expired/cancelled auctions? If not, keep only expiry counting + sell-through.
- Installed AH addons: Grimlight Auctions (ledger, price history, resale research, `/ga shop` mat lists, DE estimates), Auctionator, Disenchantry, CraftProfit, CraftShuffle, Postal, Baganator. Joshua's own GrimlightAuctions_Plus adds footer tabs to Grimlight's AH frame.
- Joshua's limits: 1 to 1.5 hours a day, keep a gold reserve, no automation of buying/posting (each action is a click).

## Goal
One button / command in **GrimlightAuctions_Plus** that produces today's plan:
1. **Craft:** the top ~3 recipes the mage knows, ranked by (AH sell price − AH mat cost − 5% cut), ideally weighted by how well they've sold (sell-through).
2. **Buy:** the mats for those crafts with a max price for each, plus Grimlight's resale shortlist and Disenchantry's under-DE greens.
3. **Sell:** what's in the bags, with target price, flagging items that keep expiring.

## First steps
1. Read `WTF/Account/<account>/SavedVariables/GrimlightAuctions.lua` and `CraftProfit.lua` (and Disenchantry's if present) to learn how prices, ledger entries, recipes and resale picks are stored, and whether each addon exposes a Lua API at runtime.
2. Prefer runtime APIs (e.g. `Auctionator.API.v1`) over reading another addon's SavedVariables tables, since those can change between versions.
3. Propose the design to Joshua before building; ask before pushing or opening a PR.
