[Talents](://wowforevertalent.com/hunter/#b=1~beta-20261105-c929bf89~)

# Beast Mastery Hunter — WoW Forever Keybind & Macro Optimization (31/16/4)

**Build:** [31/16/4 Beast Mastery](https://wowforevertalent.com)  
**Control Philosophy:** Hunter rotation and utility live on `1`–`5`, `Mouse 4/5`, and `Shift` modifiers; all active pet commands stay separated on `Ctrl+1`–`Ctrl+0`.

---

## 1. Main Action Bar Mapping (`1`–`5`, `Mouse 4/5`, `Shift`)

Shared-cooldown abilities are paired on the same key (`Base` vs. `Shift + Key`) so you track one cooldown timer per finger.

| Keybind | Priority Tier | Base Ability | `Shift` + Keybind | Level 27 Status & Notes |
| :--- | :--- | :--- | :--- | :--- |
| **`2`** | **#1 (Most Mashed)** | **Summon Hawk** *(+ Auto Shot)* | **Arcane Shot** | **Active at 27** *(if BM-first)*. Shares 6s CD; Hawk has no deadzone and scales with *Unleashed Fury* & *Ferocity*. |
| **`3`** | **#2 (Core Rotation)** | **Serpent Sting** | **Multi-Shot** | **Active at 27**. Keep Sting up before mobs die to proc *Rapid Killing* (+20% next Shot). |
| **`Mouse 4`** | **#2 (High Reflex)** | **Aimed Shot** *(2s cast)* | **Concussive Shot** | **Active at 27**. Aimed Shot is trainable at Lv 20 and shares a 6s CD with Multi-Shot. |
| **`4`** | **#3 (Cooldowns)** | **Bestial Wrath** *(Lv 40)* | **Rapid Fire** *(Lv 26)* | Put **Rapid Fire** on base `4` until Lv 40, then slide it to `Shift + 4`. |
| **`Mouse 5`** | **#3 (Movement/Aspect)** | **Aspect of the Hawk / Cheetah** | **Feign Death** *(Lv 30)* | Use **Freezing Trap** on `Shift + Mouse 5` until Feign Death unlocks at Lv 30. |
| **`1`** | **#4 (Opener / Pet Care)** | **Hunter's Mark** | **Smart Pet Care** *(Call/Revive/Mend)* | **Active at 27**. Clean opener on base `1` (no forced pet pull); pet maintenance on `Shift + 1`. |
| **`5`** | **#4 (Control / Melee)** | **Intimidation** *(Lv 30)* | **Melee Strip / Trap** | Put **Wing Clip + Raptor Strike** on base `5` until Intimidation unlocks at Lv 30. |

---

## 2. Pet Bar Optimization (`Ctrl+1` – `Ctrl+0`)

WoW Forever pets have **4 active ability slots** (`Ctrl+4` to `Ctrl+7`) alongside the 3 command slots (`Ctrl+1` to `Ctrl+3`) and 3 stance slots (`Ctrl+8` to `Ctrl+0`). Because `Ctrl+1` through `Ctrl+5` are the easiest to reach without looking, reorder your pet's trained abilities in the spellbook/pet bar as follows:

| Keybind | Pet Bar Slot | Recommended Assignment | Auto-Cast Setting & Usage |
| :--- | :--- | :--- | :--- |
| **`Ctrl + 1`** | Command 1 | **Attack** | **Manual.** Primary send-in command; pair with `1` (Hunter's Mark) to pull cleanly. |
| **`Ctrl + 2`** | Command 2 | **Follow** | **Manual.** Instant recall to pull your pet out of AoE, patrol aggro, or before Feign Death. |
| **`Ctrl + 3`** | Command 3 | **Stay** | **Manual.** Hold pet at choke points or off-tank position. |
| **`Ctrl + 4`** | Ability 1 | **Growl** *(Taunt)* | **Auto-Cast ON** solo / **OFF** in dungeons. Keeping Growl on `Ctrl+4` lets you force-taunt loose mobs off yourself immediately. |
| **`Ctrl + 5`** | Ability 2 | **Dash / Dive** *(or Charge)* | **Auto-Cast OFF.** Trigger manually when swapping targets or opening on a distant mob so your pet doesn't waste the cooldown on trivial steps. |
| **`Ctrl + 6`** | Ability 3 | **Family Special / Utility** | **Situational.** e.g., *Demoralizing Screech*, *Swipe*, *Furious Howl*, *Trickster's Dance*, or *Cower* (Auto-Cast ON for DPS/threat reduction, OFF for CC/situational). |
| **`Ctrl + 7`** | Ability 4 | **Bite / Claw** *(Focus Dump)* | **Auto-Cast ON.** Leave on auto-cast so your pet continuously dumps regenerating Focus without requiring manual spam. |
| **`Ctrl + 8`** | Stance 1 | **Aggressive** | Avoid in dungeons. |
| **`Ctrl + 9`** | Stance 2 | **Defensive** | Default solo leveling stance. |
| **`Ctrl + 0`** | Stance 3 | **Passive** | Default dungeon/raid stance (pet only moves on `Ctrl+1` / `Ctrl+2`). |

> **WoW Forever Focus Tip:** Unlike Classic's tick-based Focus, WoW Forever pet Focus regenerates continuously, and pets scale directly with your gear stats (crit and Expertise). Leaving **Bite/Claw** on auto-cast (`Ctrl+7`) works smoothly, while keeping **Dash/Dive** (`Ctrl+5`) manual ensures your pet always has gap-closer speed ready when you send it with `Ctrl+1`.

---

## 3. Core Optimization Macros

None of the rotational macros below contain `/petattack`, preserving full manual control via `Ctrl+1` and `Ctrl+2`.

### 1. Main Spammer: Summon Hawk / Arcane Shot (`2`)
Starts `!Auto Shot` without toggling it off when mashed, and casts **Summon Hawk** (or **Arcane Shot** with `Shift`).
```text
#showtooltip
/cast !Auto Shot
/cast [mod:shift] Arcane Shot; Summon Hawk
```

### 2. Sting & Cleave Pair: Serpent Sting / Multi-Shot (`3`)
Applies **Serpent Sting** (feeding *Rapid Killing* procs) on base press, or fires **Multi-Shot** when holding `Shift` (shares the 6s cooldown with Aimed Shot).
```text
#showtooltip
/cast !Auto Shot
/cast [mod:shift] Multi-Shot; Serpent Sting
```

### 3. Heavy Shot & Kite Pair: Aimed Shot / Concussive Shot (`Mouse 4`)
Casts **Aimed Shot** on base press, or slows an approaching target with **Concussive Shot** on `Shift`.
```text
#showtooltip
/cast [mod:shift] Concussive Shot; Aimed Shot
```

### 4. Major Cooldowns: Bestial Wrath / Rapid Fire (`4`)
Triggers **Bestial Wrath** (Lv 40) on base press and **Rapid Fire** (Lv 26) on `Shift`. *(Swap the order until Lv 40 so Rapid Fire is on base `4`).*
```text
#showtooltip
/cast [mod:shift] Rapid Fire; Bestial Wrath
```

### 5. Aspect Weaver & Feign Trap (`Mouse 5`)
Alternates **Aspect of the Hawk** and **Aspect of the Cheetah** on base press. Holding `Shift` drops combat with **Feign Death** (Lv 30) in combat and drops **Freezing Trap** once out of combat. *(Remember to tap `Ctrl+2` Follow before Feigning so your pet doesn't keep you in combat).*
```text
#showtooltip
/cast [mod:shift,combat] Feign Death; [mod:shift,nocombat] Freezing Trap
/castsequence [nomod] Aspect of the Hawk, Aspect of the Cheetah
```

### 6. Opener & Smart Pet Care (`1`)
Base `1` applies **Hunter's Mark** cleanly so you can time your `Ctrl+1` pet send. `Shift + 1` handles your entire pet lifecycle: summons if missing, revives if dead, or heals with **Mend Pet** if alive.
```text
#showtooltip
/cast [mod:shift,nopet] Call Pet; [mod:shift,@pet,dead] Revive Pet; [mod:shift] Mend Pet
/stopmacro [mod:shift]
/cast Hunter's Mark
```

### 7. Pet Stun & Deadzone Defense (`5`)
Base `5` triggers **Intimidation** (Lv 30 stun + 100% crit + high threat). `Shift + 5` handles melee deadzone defense: **Aspect of the Monkey** (+50% dodge shared with your pet via *Improved Aspect of the Monkey*), **Wing Clip**, and **Raptor Strike**.
```text
#showtooltip
/cast [nomod] Intimidation
/cast [mod:shift] !Aspect of the Monkey
/cast [mod:shift] Wing Clip
/cast [mod:shift] Raptor Strike
```
