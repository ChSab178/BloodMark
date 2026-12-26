$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
$target = "$PWD/build/windows-x86_64"
$src = Join-Path "$PWD/build" ("win-src-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Force $target,"$src/app" | Out-Null
function Invoke-BloodBuildCommand {
    & blood @args
    if ($LASTEXITCODE -ne 0) { throw "Blood command failed with exit code $LASTEXITCODE" }
}
$tar = "vendor/blood-0.0.23-src.tar.gz"
if ((Get-FileHash $tar).Hash -ne ((Get-Content vendor/SHA256SUMS -TotalCount 1) -split ' ')[0]) { throw 'Bad archive checksum' }
try {
    tar -C $src -xzf $tar
    if ($LASTEXITCODE) { throw 'Extraction failed' }
    Copy-Item -Recurse -Path src,tests -Destination "$src/app/"
    (Get-Content package.blood -Raw).Replace(', source: .Blood','').Replace(', allow_callbacks: ["blood_ui_live_relayout_cb"]','') | Set-Content "$src/app/package.blood" -Encoding utf8NoBOM
    Push-Location "$src/app"
    try {
        Invoke-BloodBuildCommand test --engine native --show-output
        Invoke-BloodBuildCommand build bloodmark.main --release -o "$target/bloodmark.exe"
    } finally { Pop-Location }
} finally {
    Remove-Item -LiteralPath $src -Recurse -Force
}
Copy-Item -Recurse -Force assets,licenses -Destination $target
Compress-Archive -Force "$target/*" 'build/Bloodmark-windows-x86_64.zip'
$iscc = Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'
if (Test-Path $iscc) {
    & $iscc packaging/windows.iss
    if ($LASTEXITCODE) { throw 'Inno Setup failed' }
}
