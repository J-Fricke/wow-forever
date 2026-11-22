# WoW: Forever — Protection Warrior Leveling & Keybind Guide

A zero-stance-dance Protection Warrior setup built around **Defensive Stance** permanence, off-GCD **Shield Block** macros, and a streamlined `1–5` + 2 Mouse Button (`Shift` modifier) keybind layout.
[talents ](https://wowforevertalent.com/warrior/?wft-order=212212212212212223223223224224232232221221221242234234234231252221221211211263263263263263272113113113113113123123123123123133133133132134134134134142134#b=1~beta-20261105-c929bf89~warrior~60~00000000000000000-050501350100000000-250532120301001051)
---

## 1. Core Mechanics & Rage Priority Rules

### Stay in Defensive Stance 100% of the Time
* In *WoW: Forever*, **Thunder Clap** works natively in Defensive Stance, and the **Vanguard** talent lets you **Charge** directly in Defensive Stance.
* Before unlocking Vanguard, the **Charge macro** (`Mouse 1`) automatically swaps to Battle Stance out of combat to Charge, then returns you to Defensive Stance in combat.

### The Heroic Strike Trap (Why It’s on `Shift + 4`)
* **Never spam Heroic Strike while leveling:** Heroic Strike replaces your next white main-hand swing, meaning you pay its Rage cost **plus** lose all the Rage that white swing would have generated (~20–25 real Rage lost).
* **Prioritize Mitigation & High-Efficiency Attacks:** Keep your Rage for **Shield Block** (10 Rage, generates +5 Rage per block with Shield Specialization and triggers **Revenge**), **Revenge** (5 Rage, highest damage-per-Rage button), **Demoralizing Shout** (10 Rage), and **Thunder Clap** (20 Rage).
* **Only press Heroic Strike (`Shift + 4`)** when you are overflowing at **50+ Rage** (e.g., tanking a hard-hitting dungeon boss) so you don't cap at 100 Rage.

### Zero-Downtime Chain Pulling
* Use **Victory Rush** (`Shift + Mouse 1`) immediately after killing a mob for a free instant heal and damage—and press it between pulls to trigger **Bloodrage** for starter Rage.

---

## 2. Pull & Combat Rotation

1. **Pull (`Mouse 1` or `Shift + 1`):**
   * **Open Area:** **Charge** (`Mouse 1`) directly into the pack.
   * **Tight Dungeon Pack:** **Throw / Shoot** (`Shift + 1`) to pull safely around corners (Line of Sight).
2. **Establish Mitigation & Debuffs (`3` → `4`):**
   * Tap **Thunder Clap + Shield Block** (`3`) for AoE snap-threat and attack-speed slow.
   * Tap **Demoralizing Shout** (`4`) to cut incoming melee damage across all nearby enemies.
3. **Core Mash (`2`):**
   * Mash **Key `2`** to fire **Shield Block** (off-GCD) alongside **Shield Slam** and **Revenge** on cooldown.
   * Use **Sunder Armor** (`Shift + 2`) on tough targets/bosses when Shield Slam and Revenge are on cooldown, or **Cleave** (`Shift + 3`) on AoE packs when above 50+ Rage.
4. **Control & Sustain (`Mouse 2` / `Shift + Mouse 1`):**
   * Interrupt enemy casts immediately with **Shield Bash** (`Mouse 2`).
   * Grab loose dungeon mobs with **Taunt** (`Shift + Mouse 2`).
   * Finish/recover after every kill with **Victory Rush** (`Shift + Mouse 1`).

---

## 3. Keybind Layout (`1–5` + 2 Mouse Buttons)

| Keybind | Normal Press | `Shift + Press` | Purpose |
| :--- | :--- | :--- | :--- |
| **`2`** *(Primary Mash)* | **Shield Block + Revenge + Shield Slam** | **Sunder Armor + Shield Block** | Core single-target mitigation, damage & threat mash |
| **`3`** *(2nd Mash)* | **Thunder Clap + Shield Block** | **Cleave** | AoE threat + attack-speed slow (`3`); AoE Rage dump (`Shift+3`) |
| **`4`** *(3rd Mash)* | **Demoralizing Shout** | **Heroic Strike** | Cuts enemy melee damage (`4`); 50+ Rage overflow dump (`Shift+4`) |
| **`Mouse 1`** | **Charge / Intercept** *(Auto-Stance)* | **Victory Rush + Bloodrage** | Gap closer (`MB1`); post-kill heal & pull Rage starter (`Shift+MB1`) |
| **`Mouse 2`** | **Shield Bash** *(Interrupt)* | **Taunt** *(or Rend)* | Instant caster interrupt (`MB2`); dungeon Taunt (`Shift+MB2`) |
| **`1`** *(Low Priority)* | **Battle Shout** | **Throw / Shoot** | 2-minute AP buff (`1`); ranged LoS pull (`Shift+1`) |
| **`5`** *(Emergency)* | **Last Stand** | **Shield Wall** | Emergency HP boost (`5`); 60% damage reduction (`Shift+5`) |
| **Side Bar** *(Click)* | **Defensive Stance** / **Battle Stance** | **Challenging Shout** / **Retaliation** | Rarely needed once in Defensive Stance |

---

## 4. Copy-Paste Macros (`/macro`)

### Key `1` — Battle Shout / Ranged Pull
```text
#showtooltip
/cast [mod:shift] Throw; Battle Shout
```
*(Swap `Throw` to `Shoot` if you have a bow, gun, or crossbow equipped.)*

### Key `2` — Core Single-Target Mash (Shield Block + Revenge + Shield Slam)
```text
#showtooltip
/cast [mod:shift] Shield Block
/cast [mod:shift] Sunder Armor; Shield Block
/castsequence [nomod] reset=4 Revenge, Shield Slam, Sunder Armor
```
*(Note: Before unlocking `Shield Slam`, remove `, Shield Slam` from the sequence line so it cycles `Revenge, Sunder Armor` cleanly.)*

### Key `3` — AoE Slow & Threat (Thunder Clap + Shield Block / Cleave)
```text
#showtooltip
/cast [mod:shift] Cleave; Shield Block
/cast [nomod] Thunder Clap
```

### Key `4` — Damage Reduction & Overflow Dump (Demo Shout / Heroic Strike)
```text
#showtooltip
/cast [mod:shift] Heroic Strike; Demoralizing Shout
```

### Key `5` — Emergency Cooldowns (Last Stand / Shield Wall)
```text
#showtooltip
/cast [mod:shift] Shield Wall; Last Stand
```

### Mouse Button 1 — Smart Charge / Victory Rush + Bloodrage
```text
#showtooltip
/cast [mod:shift] Victory Rush
/cast [mod:shift,combat] Bloodrage
/cast [nomod,nocombat] Battle Stance
/cast [nomod,nocombat] Charge
/cast [nomod,combat] Defensive Stance
```
*(Note: Once you unlock **Vanguard** so Charge works directly in Defensive Stance, simplify the `[nomod]` lines to `/cast [nomod] Charge`.)*

### Mouse Button 2 — Interrupt & Taunt (Shield Bash / Taunt)
```text
#showtooltip
/cast [mod:shift] Taunt; Shield Bash
```
*(For pure solo questing where Taunt isn't needed, swap `Taunt` to `Rend`.)*

---

## 5. In-Game Setup Checklist
1. Open **Options → Keybindings → Action Bar** and **unbind `Shift + 1` through `Shift + 5`** so `Shift` modifiers trigger macros instead of swapping action bar pages.
2. Bind your two mouse side buttons to unused action bar keys (e.g., `F1` / `F2` or `-` / `=`) so `Shift + Mouse` works reliably.
3. Keep **Defensive Stance** on a clickable side bar slot in case you ever resurrect or get swapped out of stance.
