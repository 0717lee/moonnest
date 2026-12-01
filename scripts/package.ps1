param([string]$OutputDir = "dist")
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
if (-not [System.IO.Path]::IsPathRooted($OutputDir)) {
  $OutputDir = Join-Path $root $OutputDir
}
$version = (Get-Content (Join-Path $root "VERSION") -Raw).Trim()
$exe = Join-Path $root "_build/native/release/build/cmd/moonnest/moonnest.exe"
if (-not (Test-Path $exe)) {
  throw "Native release executable not found. Run moon build cmd/moonnest --target native --release first."
}
$stage = Join-Path $OutputDir "moonnest-$version-windows-x86_64"
if (Test-Path $stage) {
  Remove-Item -Recurse -Force $stage
}
New-Item -ItemType Directory -Force -Path $stage | Out-Null
Copy-Item $exe (Join-Path $stage "moonnest.exe")
Copy-Item (Join-Path $root "README.mbt.md") (Join-Path $stage "README.md")
Copy-Item (Join-Path $root "README.zh-CN.mbt.md") (Join-Path $stage "README.zh-CN.md")
$utf8 = New-Object System.Text.UTF8Encoding($false)
$enReadme = Join-Path $stage "README.md"
$zhReadme = Join-Path $stage "README.zh-CN.md"
$enText = [System.IO.File]::ReadAllText($enReadme)
$zhText = [System.IO.File]::ReadAllText($zhReadme)
[System.IO.File]::WriteAllText($enReadme, $enText.Replace("README.zh-CN.mbt.md", "README.zh-CN.md"), $utf8)
[System.IO.File]::WriteAllText($zhReadme, $zhText.Replace("README.mbt.md", "README.md"), $utf8)
Copy-Item (Join-Path $root "CHANGELOG.md") (Join-Path $stage "CHANGELOG.md")
Copy-Item (Join-Path $root "VERSION") (Join-Path $stage "VERSION")
Copy-Item (Join-Path $root "LICENSE") (Join-Path $stage "LICENSE")
Copy-Item (Join-Path $root "THIRD_PARTY_NOTICES.txt") (Join-Path $stage "THIRD_PARTY_NOTICES.txt")
Copy-Item (Join-Path $root "examples") (Join-Path $stage "examples") -Recurse
& (Join-Path $stage "moonnest.exe") version
if ($LASTEXITCODE -ne 0) {
  throw "Packaged CLI version check failed."
}
$archive = Join-Path $OutputDir "moonnest-$version-windows-x86_64.zip"
if (Test-Path $archive) {
  Remove-Item -Force $archive
}
Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $archive
Write-Output $archive
