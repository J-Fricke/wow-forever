$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

git pull --rebase

$manifest = Get-Content ".\addons.json" | ConvertFrom-Json
$addonsDir = ".\Interface\AddOns"
$stateFile = ".\.addon_versions.json"
$installed = if (Test-Path $stateFile) { Get-Content $stateFile | ConvertFrom-Json -AsHashtable } else { @{} }

foreach ($addon in $manifest.addons) {
    if ($addon.source -eq "github") {
        $release = Invoke-RestMethod -Uri "https://github.com" -Headers @{"User-Agent"="WoWSync"}
        $tag = $release.tag_name
        if ($installed[$addon.name] -ne $tag) {
            $asset = $release.assets | Where-Object { $_.name -match $addon.asset_match } | Select-Object -First 1
            if ($asset) {
                $zipPath = "$env:TEMP\$($addon.name).zip"
                Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zipPath
                Expand-Archive -Path $zipPath -DestinationPath $addonsDir -Force
                Remove-Item $zipPath
                $installed[$addon.name] = $tag
            }
        }
    }
}

$installed | ConvertTo-Json | Set-Content $stateFile

$proc = Start-Process -FilePath ".\Wow.exe" -PassThru
$proc.WaitForExit()

git add WTF/ addons.json sync.ps1 .gitignore
if (git status --porcelain) {
    git commit -m "Auto-sync WTF $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    git push
}
