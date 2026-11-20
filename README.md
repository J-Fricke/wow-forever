# WoW: Forever UI, Addon & Macro Sync

Private repository to manage **WoW: Forever** addons, macros, keybinds, and `SavedVariables` across **iOS**, **macOS**, and an isolated **Windows 11** gaming PC.

---

## 📱 iOS (On-the-Go Management)
Use the **GitHub iOS App** to make changes from anywhere:
* **Add or remove addons:** Edit `addons.json` and commit directly to `main`.
* **Edit macros:** Navigate to `WTF/Account/<ACCOUNT_ID>/macros-cache.txt` (account-wide) or `WTF/Account/<ACCOUNT_ID>/<Realm>/<Character>/macros-cache.txt` (character-specific), edit, and commit.
* **Note:** Changes take effect the next time WoW is launched via `sync.ps1` on Windows 11.

---

## 💻 macOS (Admin & Heavy Editing)
Use macOS for bulk Lua/SavedVariables edits, diffing, or repository maintenance without touching the gaming PC:
```bash
git clone git@github.com:<YOUR_USERNAME>/wow-forever.git
cd wow-forever
```
* Edit `addons.json` or `WTF/` files in your preferred editor, then `git commit` and `git push`.

---

## 🖥️ Windows 11 (Isolated Gaming Rig)

### First-Time Setup
Run these commands in **PowerShell** inside your WoW: Forever client folder (where `Wow.exe` is located):

1. **Generate a repo-scoped SSH key** (keeps the gaming rig isolated from personal accounts):
   ```powershell
   ssh-keygen -t ed25519 -f ~/.ssh/wow_sync -N ""
   Get-Content ~/.ssh/wow_sync.pub
   ```
2. **Add the public key to GitHub:** Go to **Settings -> Deploy keys -> Add deploy key**, paste the output above, and check **Allow write access**.
3. **Initialize and link the WoW folder:**
   ```powershell
   git init
   git config core.autocrlf false
   git config core.sshCommand "ssh -i ~/.ssh/wow_sync"
   git remote add origin git@github.com:<YOUR_USERNAME>/wow-forever.git
   git pull origin main
   ```
4. **Push initial `WTF/` state:**
   ```powershell
   git add WTF/
   git commit -m "Initial WTF sync"
   git push -u origin main
   ```

### Daily Gameplay Launch
Run `sync.ps1` instead of `Wow.exe` (or create a desktop shortcut pointing to):
```powershell
powershell.exe -ExecutionPolicy Bypass -File "C:\Path\To\WoW\_forever_\sync.ps1"
```
**What it does automatically:**
1. Pulls latest macro and `addons.json` edits from GitHub.
2. Downloads and extracts any updated GitHub release addons into `Interface/AddOns/`.
3. Launches `Wow.exe` and waits until you exit the game.
4. Commits and pushes updated `WTF/` macros, keybinds, and `SavedVariables` back to GitHub.
