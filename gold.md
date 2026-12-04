# WoW: Forever — Mage Bank Alt AH Routine

Daily routine for the **Gnome Mage bank alt parked in Ironforge** (level 10, **Tailoring ~120**, **Enchanting 150**, Cooking in progress).
Budget: **1–1.5 hours a day max**, keep a gold reserve. Everything here runs on **AH and vendor purchases only**: mail from the mains is a bonus, never a requirement.

> Recipe skill levels and mats below are from Classic. Confirm them at the trainer and in the recipe tooltip before buying in bulk.

---

## 0. Ground Rules (Apply to Every Flip and Craft)
* **Profit = sale price − 5% faction AH cut − mat cost − deposits lost on expiries.** A craft only counts if it clears this using **AH prices for the mats**, not "free" mats.
* **Deposits are lost on expiry or cancel.** Prefer items that sell within one or two 24h listings; drop anything that expires twice.
* **Never spend below the reserve.** Pick a floor (e.g. 5g) and stop buying when you reach it.
* **Seller gold arrives by mail ~60 min after a sale.** Check the mailbox at the start of each session.

---

## 1. One-Time Checks
1. **Stacks or per-unit?** In the Buy tab, search `Wool Cloth`.
   * One row per price with a total quantity → **per-unit commodity market**. Restacking does nothing; skip §3 "Restack".
   * Separate listings like `x5`, `x20` → stack sizes matter; restacking (§3) still works.
2. **Recipe check:** at the Enchanting and Tailoring trainers, note which **wands**, **bags** and cheap **leveling enchants** you can learn now, and what each needs.
3. **Auctionator shopping list** `IF-Mage-Crafts` (adjust to the recipes you actually have):
   ```text
   "Simple Wood"
   "Strange Dust"
   "Lesser Magic Essence"
   "Greater Magic Essence"
   "Soul Dust"
   "Lesser Astral Essence"
   "Wool Cloth"
   "Silk Cloth"
   "Bolt of Woolen Cloth"
   "Bolt of Silk Cloth"
   "Coarse Thread"
   "Fine Thread"
   ```
4. **Selling watch list** `IF-Mage-Sell`: the wands, bags and DE mats you make, so one search shows current undercuts.

---

## 2. Daily Loop (~45–75 min)

### Step 1: Mail & Scan (5 min)
* Collect mail (sales gold, expired items).
* **Full Scan** in Auctionator so tooltips, CraftProfit and Disenchantry values are current.

### Step 2: Relist & Cancel (5–10 min)
* Relist expired items only if they're still above your margin after another deposit.
* Cancel only when an undercut is big and the item is cheap to repost.

### Step 3: Buy Mats Under Value (10–15 min)
* Run `IF-Mage-Crafts`. Buy mats only where the **finished craft** still clears §0 at today's prices (check CraftProfit / CraftShuffle).
* **Disenchant arbitrage:** buy low-level BoE greens priced below their disenchant value (Disenchantry tab), disenchant. The dust and essences now feed wands instead of being sold for small coin.

### Step 4: Craft (10–20 min)
Priority order, best margin first:
1. **Enchanter wands** (Lesser/Greater Magic Wand, then Lesser/Greater Mystic Wand as skill allows). Leveling casters buy these steadily, and the mats come from Step 3.
2. **Bags** (Woolen Bag now; Small Silk Pack around 150 Tailoring). Steady demand; buy cloth only when bag price minus cloth/thread cost is clearly positive.
3. **Skill-ups that sell:** when picking a recipe to level Tailoring/Enchanting, choose the one whose output you can list at or above mat cost.

### Step 5: Post (5–10 min)
* Post crafts in small batches (2–5 of each) to test how fast they sell before making more.
* Post evenings (US) when buyers are online, 24h duration.

### Step 6: Enchanting Tips While You Work (optional, passive)
* While the AH loop runs, offer cheap leveling enchants in Trade: e.g. `LF enchants? Bracer/chest/cloak leveling enchants, your mats or mine, tips welcome. /w`
* Charge mats at AH price plus a tip. Enchants with no scroll can't be sold on the AH, so this is the only way to earn from them.

---

## 3. Small Flips (Fill the Gaps, Low Budget)
* **Vendor arbitrage:** Ironforge vendor items players skip (Leaded/Empty Vials, Fine/Silken Thread, Weak/Strong Flux, Simple Wood). Test 1–2 lots of each; keep only what sells.
* **Limited-stock vendor recipes/patterns:** buy from city vendors when in stock and list them; recheck vendors each session.
* **Restack** (only if §1 showed stack listings): buy singles/odd stacks of cloth, bars and herbs under ~70% of normal price, relist as 10s or 20s.

---

## 4. Weekly Review (10 min)
* For each item type (wands, bags, DE mats, vendor flips), compare what sold vs what expired.
* Drop anything that lost deposits two weeks running; make more of what sold out.
* Note skill-ups: new wand/bag recipes change the Step 4 priority list.

---

## 5. Cross-Faction Run (Weekly or Occasional)
Uses the **level 10 Horde Paladin** on the same realm. Capital AHs are faction-only; goods cross factions only through a **neutral AH** (Booty Bay, Gadgetzan, Everlook).

* **Costs:** neutral AH keeps **15%** (vs 5%) and charges **5× the deposit**. Only move items whose price gap clears both, plus travel time.
* **Find gaps first (on the Paladin):** scan the Orgrimmar AH and note items far pricier on one side than the other. Best candidates:
  * **Faction-only vendor recipes/patterns** (Ironforge/Stormwind vendors → Horde buyers, and Orgrimmar/Undercity vendors → Alliance buyers).
  * Anything scarce on one faction's AH (check bags, wands, DE mats too).
* **The handoff:** both characters at the same neutral AH. The seller lists the item for the buyer at an agreed price; the buyer buys it right away. Price the handoff low to keep the 15% cut and deposit small (the cut is on the sale price).
* **Sell** on the receiving faction's capital AH at the normal 5% cut.
* **Batch it:** collect a bag of gap items over the week, then do one trip. Skip the run if the batch's total gap is small.

---

## 6. Later Upgrades
* **Level 20:** teleports (Ironforge/Stormwind) make vendor and trainer runs quick and are the first step to **portals at 40** (portal tips).
* **Bonus mail from mains:** BoE greens, cloth, Light Feathers, Small Flame Sacs, Spider's Silk. Use them when they show up, but never plan crafts around them.
