# WoW: Forever — Windows 11 Deployment Runbook

One-time setup guide to connect your isolated Windows 11 gaming PC (`c:/games/wowdir`) to `wow-forever` and enable automatic addon + `WTF/` sync.

---

## 1. Generate Repo-Scoped SSH Key (Windows 11)
Open **PowerShell** inside your WoW: Forever client folder (`c:\games\wowdir\<client_folder>` where `Wow.exe` is located) and run:

```powershell
ssh-keygen -t ed25519 -f ~/.ssh/wow_sync -N ""
Get-Content ~/.ssh/wow_sync.pub
```

1. Copy the output line starting with `ssh-ed25519 ...`.
2. On your iPhone or MacBook Pro, go to **`wow-forever`** on GitHub -> **Settings** -> **Deploy keys** -> **Add deploy key**.
3. Name it `Win11-Gaming`, paste the key, and check **Allow write access**.

---

## 2. Link Folder & Push Initial `WTF/` Data
Replace `<YOUR_GITHUB_USERNAME>` and run in that same PowerShell window:

```powershell
git init
git branch -M main
git config core.autocrlf false
git config core.sshCommand "ssh -i ~/.ssh/wow_sync"
git remote add origin git@github.com:<YOUR_GITHUB_USERNAME>/wow-forever.git
git pull origin main
git add WTF/
git commit -m "Initial WTF sync"
git push -u origin main
```
*(Git automatically captures `WTF/Account/<NUMERIC_ID>/`—no manual ID lookup needed.)*

---

## 3. Create Daily Launch Shortcut
Create a Windows desktop shortcut pointing to `sync.ps1` instead of `Wow.exe`:

```text
powershell.exe -ExecutionPolicy Bypass -File "C:\games\wowdir\<client_folder>\sync.ps1"
```

### What `sync.ps1` Automates Every Launch
1. Pulls your latest phone/Mac commits (`addons.txt`, `macros/*.md`, `WTF/`).
2. Updates all GitHub-hosted addons in `addons.txt` via `instawow` (`NaowhForever`, `Auctionator`, `Postal`, `Baganator`).
3. Launches `Wow.exe` and waits until you exit the game.
4. Auto-commits and pushes updated `WTF/` macros, keybinds, and Auctionator scans back to GitHub.

---

## 4. Optional Manual Addons (CurseForge-Only)
If you want any non-overlapping *WoW: Forever* addons that do not have GitHub Releases, extract them once into `Interface/AddOns/` (leave them out of `addons.txt` so `instawow` ignores them; their `SavedVariables` in `WTF/` still sync to GitHub):
* **Attune** — Dungeon quest chain & key flowchart (`/attune`).
* **OlympusMute** — Blocks auto-invite spam on high-pop realms.
* **WhereYouAt** — Shows party/group-finder applicant locations.

---

## 5. Next Step After First Launch
Open **`GOLD.md`** in the repo to import the `IF-Starter-Flip` shopping list into **Auctionator** on your level 7 Ironforge Gnome bank alt.
