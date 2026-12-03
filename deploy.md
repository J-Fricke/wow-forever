# WoW: Forever — Windows 11 Setup Runbook

One-time setup so the Windows gaming PC can `git pull` addon updates from this repo. Updating afterwards is just `git pull` + `/reload` (or relaunch).

The WoW client folder itself is the repo. The `*` rule in `.gitignore` keeps game files (including `WTF/`) out of git. The PC only **pulls**; nothing is pushed from it.

---

## 1. Generate a Repo-Scoped SSH Key (on the PC)
Open **PowerShell** in the WoW: Forever client folder (where `Wow.exe` is) and run:

```powershell
ssh-keygen -t ed25519 -f ~/.ssh/wow_sync -N ""
Get-Content ~/.ssh/wow_sync.pub
ssh-keygen -lf ~/.ssh/wow_sync.pub
```

The first `Get-Content` prints the **public** key (`ssh-ed25519 AAAA...`). The last command prints its `SHA256:...` fingerprint.

## 2. Add the Deploy Key (on the iPhone)
The PC has no way to copy data out, so move the public key by camera (it is not secret):

1. Photograph the PowerShell window and use **Live Text** to copy the `ssh-ed25519 ...` line.
2. GitHub → **`wow-forever`** → **Settings** → **Deploy keys** → **Add deploy key**.
3. Name it `Win11-Gaming`, paste the key, leave **Allow write access unchecked** (read-only).
4. **Verify:** the `SHA256:...` fingerprint GitHub shows must match the one printed on the PC. If not (OCR misread, e.g. `l`/`I`, `0`/`O`), delete the key and retry.

## 3. Link the Folder (on the PC)
In the same PowerShell window:

```powershell
git init
git branch -M main
git config core.autocrlf false
git config core.sshCommand "ssh -i ~/.ssh/wow_sync"
git remote add origin git@github.com:J-Fricke/wow-forever.git
git pull origin main
```

- `core.autocrlf false` — keep files byte-identical to the Mac (no CRLF conversion / phantom diffs).
- `core.sshCommand` — use the `wow_sync` deploy key for this repo only.

## 4. Daily Use
```powershell
git pull
```
Then `/reload` in game (or relaunch).

> ⚠️ `sync.ps1` is **stale** (reads the deleted `addons.json`, has a placeholder URL). Don't use it as a launch shortcut until it's rewritten.

---

## Optional Manual Addons (CurseForge-Only)
Third-party addons are installed manually into `Interface/AddOns/` and are ignored by git:
* **Attune** — Dungeon quest chain & key flowchart (`/attune`).
* **OlympusMute** — Blocks auto-invite spam on high-pop realms.
* **WhereYouAt** — Shows party/group-finder applicant locations.
