# WoW: Forever — Elemental Shaman Leveling & Keybind Guide

A streamlined, mana-sustainable Elemental Shaman setup built around high-mobility Shock kiting, Clearcasting (`Elemental Focus`) procs, and minimal-bloat keybinds (`1–5` + 2 Mouse Buttons + `Shift` modifiers).
[takents build](https://wowforevertalent.com/shaman/#b=1~beta-20261105-c929bf89~shaman~60~5505311001001351-054000000000000000-0532000010000000)
---

## 1. Core Mechanics & Downranking Rules

### Lightning Bolt: Max Rank vs. Rank 2
* **Always open/nuke with Max Rank** when stationary: No combination of Crit, Haste, or `Lightning Overload` lets a lower rank beat your highest rank on raw DPS.
* **Use Rank 2 (`Shift + 2`) as your fast filler:** With 3/3 `Elemental Alacrity` (`-0.5s` cast time), **Rank 2** (learned at Level 8) drops to a **1.5s cast time**, aligning cleanly with the 1.5s Global Cooldown (GCD) at 0% Haste.
  * Rank 1 drops to a 1.0s cast, wasting 0.5s waiting on the GCD and suffering earlier downranking spell-power penalties.
  * Use **Rank 2** to finish low-HP mobs without overkilling, squeeze in a cast before moving, or fish cheaply for `Elemental Focus` (Clearcasting) and `Lightning Overload` procs.
* **Scaling Rule as You Level:** Spells keep 100% spell power scaling for **16–17 levels** after they are learned (`-5%` per level after). As you level past 25–30, step your downranked filler up to the lowest rank learned within ~16 levels of your character (e.g., Rank 3 at lvl 31+, Rank 8 at lvl 60).

### Healing: Lesser Healing Wave vs. Healing Wave
* **Lesser Healing Wave (`5`):** 1.5s cast. Best **mid-fight** while taking melee hits (minimal spell pushback) or for small top-offs without overhealing.
* **Healing Wave (`Shift + 5`):** 2.5–3.0s cast. Best **out of combat** or while a mob is slowed/rooted—delivers ~25–35% more healing per mana and only triggers the 5-second Spirit regen pause once instead of twice.

### Totems: Only Drop What Pays Back
Skip dropping 4 totems every pull; use only what saves mana or prevents deaths:
* **Earthbind Totem (`MB2`):** Instant AoE slow for kiting or multi-mob pulls.
* **Searing Totem (`Shift + MB2`):** Cheap single-target fire turret for high-HP mobs, elites, and bosses.
* **Healing Stream Totem (Side Bar / `Call of the Elements`):** Costs 40 mana (Rank 1) and heals 5 HP every 2s for 5 minutes. Drop it when camping 3–4 mobs within 30 yards; skip it when moving constantly between quests.
* **Stoneclaw Totem (Side Bar):** Emergency AoE taunt when you accidentally overpull.

---

## 2. Pull & Mana-Sustain Rotation

1. **Open at Max Range (`2` → `3`):** Cast **Max-Rank Lightning Bolt** (`2`), immediately follow with **Flame Shock** (`3`), and drop **Searing Totem** (`Shift + MB2`) if it is a tough mob.
2. **Kite or Coast (`MB1` / `MB2` → `Shift + 2`):**
   * **High-Mobility Kite:** Slow the mob with **Frost Shock (Rank 1)** (`MB1`) or **Earthbind Totem** (`MB2`), gain distance, and weave **Rank 2** (`Shift + 2`) or **Max-Rank** (`2`) Lightning Bolts.
   * **Mana-Positive Grind (5-Second Rule):** Front-load your opener, then stop casting around ~30–40% mob HP (unless Clearcasting procs) so your weapon imbue + **Lightning Shield** finish the kill while your Spirit mana regen ticks uninterrupted.
3. **Spend Clearcasting (`Elemental Focus`):** Use free Clearcasting procs on **Chain Lightning** (`Shift + 3`, lvl 32+) or a **Max-Rank Shock** while moving.
4. **Recover (`Shift + 5`):** Wait until the mob dies (or is safely slowed), then cast one big **Healing Wave** (`Shift + 5`) so you only pause Spirit regen once.

---

## 3. Keybind Layout (`1–5` + 2 Mouse Buttons)

Prioritizes high-frequency mash keys on `2`, `3`, `4`, and Mouse Buttons, keeping shields/utility on `1` and heals on `5`.

| Keybind | Normal Press | `Shift + Press` | Purpose |
| :--- | :--- | :--- | :--- |
| **`2`** *(Primary Mash)* | **Lightning Bolt (Max)** | **Lightning Bolt (Rank 2)** | Main nuke (`2`) + 1.5s finisher/proc filler (`Shift+2`) |
| **`3`** *(2nd Mash)* | **Flame Shock** | **Chain Lightning** *(Lvl 32+)* | Mobile DoT opener (`3`) + Clearcasting burst/cleave (`Shift+3`) |
| **`4`** *(3rd Mash)* | **Earth Shock (Max)** | **Earth Shock (Rank 1)** | Instant burst (`4`) + cheap spell interrupt (`Shift+4`) |
| **`Mouse 1`** | **Frost Shock (Rank 1)** | **Frost Shock (Max)** | Low-mana 8s kiting slow (`MB1`) + full-damage slow (`Shift+MB1`) |
| **`Mouse 2`** | **Earthbind Totem** | **Searing Totem** | Instant AoE kite slow (`MB2`) + passive boss/elite DPS (`Shift+MB2`) |
| **`1`** *(Low Priority)* | **Lightning Shield** *(or Water Shield)* | **Cure Poison / Disease** | Refresh shield between pulls (`1`) + cleanse (`Shift+1`) |
| **`5`** *(Healing)* | **Lesser Healing Wave** | **Healing Wave (Max)** | Fast mid-fight heal (`5`) + efficient out-of-combat heal (`Shift+5`) |
| **`0`** *(Travel)* | **Ghost Wolf** | — | Travel between quest hubs |
| **Side Bar** | **Healing Stream Totem** | **Call of the Elements** | Click when grinding a stationary multi-mob camp |

---

## 4. Copy-Paste Macros (`/macro`)

### Key `1` — Shield & Cleanse
```text
#showtooltip
/cast [mod:shift] Cure Poison; Lightning Shield
```
*(Replace `Lightning Shield` with `Water Shield` once acquired/preferred.)*

### Key `2` — Lightning Bolt (Max / Rank 2)
```text
#showtooltip
/cast [mod:shift] Lightning Bolt(Rank 2); Lightning Bolt
```

### Key `3` — Flame Shock / Chain Lightning
```text
#showtooltip
/cast [mod:shift] Chain Lightning; Flame Shock
```

### Key `4` — Earth Shock (Max / Rank 1 Interrupt)
```text
#showtooltip
/cast [mod:shift] Earth Shock(Rank 1); Earth Shock
```

### Key `5` — Lesser Healing Wave / Healing Wave
```text
#showtooltip
/cast [mod:shift] Healing Wave; Lesser Healing Wave
```

### Mouse Button 1 — Frost Shock (Rank 1 Slow / Max Rank)
```text
#showtooltip
/cast [mod:shift] Frost Shock; Frost Shock(Rank 1)
```

### Mouse Button 2 — Earthbind Totem / Searing Totem
```text
#showtooltip
/cast [mod:shift] Searing Totem; Earthbind Totem
```

---

## 5. In-Game Setup Checklist
1. Open **Options → Keybindings → Action Bar** and **unbind `Shift + 1` through `Shift + 5`** (default binds swap action pages and will block `Shift` macros).
2. Bind your two mouse side buttons to unused action bar keys (e.g., `F1` / `F2` or `-` / `=`) so `Shift + Mouse` triggers properly.
3. Configure **Call of the Elements** with **Healing Stream Totem** + **Searing Totem** and place it on a clickable side bar for camp grinding.
