# WoW: Forever — Windows 11 Setup Runbook

One-time setup so the Windows gaming PC can `git pull` addon updates from this repo. After that, updating is `git pull` + `/reload` (or a restart for new addons or new files).

The WoW client folder itself is the repo. The `*` rule in `.gitignore` keeps game files (including `WTF/`) and CurseForge addons out of git. The PC only **pulls**; nothing is pushed from it.

---

## 1. Install Git
In **PowerShell**:

```powershell
winget install --id Git.Git -e --source winget
```

Then close PowerShell and open a new window, or reload PATH in the current one:

```powershell
$env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")
git --version
```

## 2. Link the Client Folder
`cd` into the WoW: Forever folder that **directly contains `Interface\` and `WTF\`**, then run:

```powershell
git init
git branch -M main
git config core.autocrlf false
git remote add origin https://github.com/J-Fricke/wow-forever.git
git pull origin main
```

- The repo is **public**, so pulling over HTTPS needs no key or login.
- `core.autocrlf false` keeps files identical to the Mac (no line-ending conversion or phantom diffs).

## 3. Daily Use
```powershell
git pull
```
Then `/reload` in game. Restart the game instead when an addon is new or has new files.

> ⚠️ `sync.ps1` is **stale** (it reads the deleted `addons.json` and has a placeholder URL). Don't use it.

---

## If the Repo Becomes Private
HTTPS pulls will then need credentials. Use a **read-only deploy key**:

1. On the PC: `ssh-keygen -t ed25519 -f ~/.ssh/wow_sync -N ""`, then `Get-Content ~/.ssh/wow_sync.pub` and `ssh-keygen -lf ~/.ssh/wow_sync.pub` (fingerprint).
2. The PC can't copy data out, so photograph the public key and copy it with iPhone **Live Text**. Add it on GitHub under **Settings → Deploy keys**, leaving write access **off**.
3. Check that GitHub's `SHA256:` fingerprint matches the PC's. If it doesn't (an OCR misread), delete the key and retry.
4. Switch the remote: `git config core.sshCommand "ssh -i ~/.ssh/wow_sync"` and `git remote set-url origin git@github.com:J-Fricke/wow-forever.git`.

Third-party addons are installed with **CurseForge** on each machine; see [ADDONS.md](ADDONS.md).
