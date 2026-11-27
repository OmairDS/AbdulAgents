# One-command installer: downloads AbdulAgents into C:\AbdulAgents and sets up the 'Agents' command.
$repo = "https://github.com/OmairDS/AbdulAgents"   # <- put your GitHub repo URL here
$dest = "C:\AbdulAgents"

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force

function Find-Python {
    foreach ($c in "python", "py") {
        if (Get-Command $c -ErrorAction SilentlyContinue) {
            try {
                $v = & $c --version 2>&1
                if ($LASTEXITCODE -eq 0 -and "$v" -match "Python 3") { return $c }
            } catch {}
        }
    }
    return $null
}

# --- Python check (before downloading anything) ---
if (-not (Find-Python)) {
    Write-Host "Python 3 was not found on this computer." -ForegroundColor Yellow
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        $ans = Read-Host "Install Python now with winget? (Y/N)"
        if ($ans -match "^[Yy]") {
            winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements
            # refresh PATH for this window
            $env:Path = [Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [Environment]::GetEnvironmentVariable("Path","User")
        }
    }
    if (-not (Find-Python)) {
        Write-Host "Please install Python 3 from https://www.python.org/downloads/ (tick 'Add Python to PATH'), then run this command again." -ForegroundColor Red
        return
    }
}
Write-Host "Python found." -ForegroundColor Green

if (Get-Command git -ErrorAction SilentlyContinue) {
    if (Test-Path "$dest\.git") { git -C $dest pull }
    else { git clone "$repo.git" $dest }
} else {
    $zip = Join-Path $env:TEMP "AbdulAgents.zip"
    $tmp = Join-Path $env:TEMP "AbdulAgents-extract"
    Invoke-WebRequest "$repo/archive/refs/heads/main.zip" -OutFile $zip
    if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
    Expand-Archive $zip -DestinationPath $tmp -Force
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Copy-Item (Join-Path (Get-ChildItem $tmp -Directory | Select-Object -First 1).FullName "*") $dest -Recurse -Force
}

& "$dest\Setup.ps1"
