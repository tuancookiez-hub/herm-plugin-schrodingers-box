param(
  [Parameter(Mandatory)][string]$HermSrc
)
$Root = Split-Path $PSScriptRoot -Parent
if (-not (Test-Path "$HermSrc\plugins\bundled")) {
  throw "Not found: $HermSrc\plugins\bundled"
}
Copy-Item "$Root\plugin\schrodingers-box.tsx" "$HermSrc\plugins\bundled\schrodingers-box.tsx" -Force
New-Item -ItemType Directory -Force -Path "$HermSrc\utils" | Out-Null
Copy-Item "$Root\plugin\utils\schrodinger-*.ts" "$HermSrc\utils\" -Force
Write-Host "Copied plugin + utils into $HermSrc"
$internal = "$HermSrc\plugins\internal.ts"
if (-not (Select-String -Path $internal -Pattern "schrodingerBox" -Quiet -ErrorAction SilentlyContinue)) {
  Write-Host @"

Add to $internal`:
  import schrodingerBox from "./bundled/schrodingers-box"
  // append schrodingerBox to INTERNAL array
"@
}
Write-Host "Next: cd (Split-Path $HermSrc -Parent); bun run build"