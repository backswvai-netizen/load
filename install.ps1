# install.ps1 - one-shot installer: C:\aria2, C:\yt-dlp, aria2.conf, PATH, profile
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# 1. 
New-Item -ItemType Directory -Force C:\aria2, C:\yt-dlp, (Split-Path $PROFILE) | Out-Null
Write-Host "[1/6] folders ok" -ForegroundColor Green

# 2. aria2
if (!(Test-Path C:\aria2\aria2c.exe)) {
    $rel = Invoke-RestMethod "https://api.github.com/repos/aria2/aria2/releases/latest"
    $url = ($rel.assets | Where-Object name -match "win-64bit.*\.zip$").browser_download_url
    Invoke-WebRequest $url -OutFile "$env:TEMP\aria2.zip"
    Expand-Archive "$env:TEMP\aria2.zip" "$env:TEMP\aria2" -Force
    Copy-Item (Get-ChildItem "$env:TEMP\aria2" -Recurse -Filter aria2c.exe).FullName C:\aria2\ -Force
}
Write-Host "[2/6] aria2 ok" -ForegroundColor Green

# 3. aria2.conf ()
if (!(Test-Path C:\aria2\aria2.conf)) {
    @"
split=16
max-connection-per-server=16
min-split-size=1M
continue=true
max-tries=5
retry-wait=3
auto-file-renaming=false
allow-overwrite=false
"@ | Set-Content C:\aria2\aria2.conf -Encoding ASCII
}
Write-Host "[3/6] aria2.conf ok" -ForegroundColor Green

# 4. yt-dlp + ffmpeg
Invoke-WebRequest "https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe" -OutFile C:\yt-dlp\yt-dlp.exe
if (!(Test-Path C:\yt-dlp\ffmpeg.exe)) {
    Invoke-WebRequest "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip" -OutFile "$env:TEMP\ffmpeg.zip"
    Expand-Archive "$env:TEMP\ffmpeg.zip" "$env:TEMP\ffmpeg" -Force
    Copy-Item (Get-ChildItem "$env:TEMP\ffmpeg" -Recurse -Filter ffmpeg.exe).FullName C:\yt-dlp\ -Force
}
Write-Host "[4/6] yt-dlp + ffmpeg ok" -ForegroundColor Green

# 5. PATH ( )
$userPath = [Environment]::GetEnvironmentVariable("Path", "User")
foreach ($p in "C:\aria2\", "C:\yt-dlp\") {
    if ($userPath -notlike "*$p*") { $userPath = "$userPath;$p" }
    if ($env:Path -notlike "*$p*") { $env:Path = "$env:Path;$p" }
}
[Environment]::SetEnvironmentVariable("Path", $userPath, "User")
Write-Host "[5/6] PATH ok" -ForegroundColor Green

# 6. profile +  + 
Invoke-WebRequest "https://raw.githubusercontent.com/backswvai-netizen/load/main/Microsoft.PowerShell_profile.ps1" -OutFile $PROFILE
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
# fix encoding: NBSP -> space, write UTF-8 with BOM (PS 5.1 needs BOM for Thai)
$c = [IO.File]::ReadAllText($PROFILE, [Text.Encoding]::UTF8) -replace [char]160, ' '
[IO.File]::WriteAllText($PROFILE, $c, (New-Object Text.UTF8Encoding $true))
Unblock-File $PROFILE
. $PROFILE
Write-Host "[6/6] done, try: load <url>" -ForegroundColor Green
Write-Host "edit $base in $PROFILE to your ComfyUI models folder" -ForegroundColor Yellow
