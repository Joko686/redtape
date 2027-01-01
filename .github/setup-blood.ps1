# Installs the pinned Blood release on a Windows runner. Clang and the Visual Studio
# build tools are already on the image.
$ErrorActionPreference = 'Stop'
$version = '0.0.30'
$sha256 = 'cd2afe5aeeb4a63d72cf7800b27bb349a99b069ddbae7592852778dbf9fddbec'

$archive = Join-Path $env:RUNNER_TEMP 'blood.zip'
$root = Join-Path $env:RUNNER_TEMP 'blood'
Invoke-WebRequest "https://github.com/anomalyco/blood/releases/download/v$version/blood-$version-windows-x86_64.zip" -OutFile $archive
$actual = (Get-FileHash $archive -Algorithm SHA256).Hash
if ($actual -ne $sha256) { throw "blood.zip has SHA-256 $actual, expected $sha256" }
Expand-Archive $archive $root

$llvm = 'C:\Program Files\LLVM\bin'
"$root\bin", $llvm | Out-File $env:GITHUB_PATH -Append
"BLOOD_CC=$llvm\clang.exe" | Out-File $env:GITHUB_ENV -Append
& "$llvm\clang.exe" --version
& "$root\bin\blood.exe" --version
