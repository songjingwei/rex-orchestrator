#Requires -Version 5.1
param(
  [switch]$Copy,
  [switch]$Symlink,
  [switch]$Uninstall
)

$ErrorActionPreference = 'Stop'

$Root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$RexConfigDir = if ($env:REX_CONFIG_DIR) { $env:REX_CONFIG_DIR } elseif ($env:APPDATA) { Join-Path $env:APPDATA 'rex' } else { Join-Path $env:USERPROFILE '.config\rex' }
$OrchSrc = Join-Path $Root 'rex\orchestrator'
$OrchDst = Join-Path $RexConfigDir 'orchestrator'
$Init = Join-Path $RexConfigDir 'init.lua'
$MarkerBegin = '=== rex-orchestrator (BEGIN) ==='
$MarkerEnd = '=== rex-orchestrator (END) ==='

$UserCfgDir = if ($env:ORCHESTRATOR_CONFIG_DIR) { $env:ORCHESTRATOR_CONFIG_DIR } else { Join-Path $env:USERPROFILE '.config\rex-orchestrator' }
$RegistryDir = if ($env:REGISTRY_DIR) { $env:REGISTRY_DIR } elseif ($env:LOCALAPPDATA) { Join-Path $env:LOCALAPPDATA 'rex-orchestrator\registries' } else { Join-Path $env:USERPROFILE '.local\share\rex-orchestrator\registries' }

function Remove-OrchestratorInstall {
  if (Test-Path $OrchDst) {
    Remove-Item -Recurse -Force $OrchDst
    Write-Host "Removed $OrchDst"
  }
  if (Test-Path $Init) {
    $text = Get-Content $Init -Raw
    if ($text -match [regex]::Escape($MarkerBegin)) {
      $start = $text.IndexOf($MarkerBegin)
      $end = $text.IndexOf($MarkerEnd, $start) + $MarkerEnd.Length
      $new = ($text.Substring(0, $start) + $text.Substring($end)).Trim()
      Set-Content -Path $Init -Value ($new + "`n") -NoNewline
      Write-Host "Removed orchestrator block from $Init"
    }
  }
}

if ($Uninstall) { Remove-OrchestratorInstall; exit 0 }

$useSymlink = $Symlink -or (-not $Copy)

New-Item -ItemType Directory -Force -Path $RexConfigDir | Out-Null
New-Item -ItemType Directory -Force -Path $RegistryDir | Out-Null
New-Item -ItemType Directory -Force -Path $UserCfgDir | Out-Null

$UserJson = Join-Path $UserCfgDir 'user.json'
$Example = Join-Path $Root 'templates\user.json.example'
if (-not (Test-Path $UserJson) -and (Test-Path $Example)) {
  Copy-Item $Example $UserJson
  Write-Host "Created $UserJson"
}

if (-not (Test-Path $OrchSrc)) { throw "Missing $OrchSrc" }

if (Test-Path $OrchDst) { Remove-Item -Recurse -Force $OrchDst }

if ($useSymlink) {
  try {
    New-Item -ItemType SymbolicLink -Path $OrchDst -Target $OrchSrc | Out-Null
    Write-Host "Symlinked $OrchDst -> $OrchSrc"
  } catch {
    Write-Warning "Symlink failed (use -Copy or enable Developer Mode): $_"
    Copy-Item -Recurse $OrchSrc $OrchDst
    Write-Host "Copied to $OrchDst"
  }
} else {
  Copy-Item -Recurse $OrchSrc $OrchDst
  Write-Host "Copied to $OrchDst"
}

$LocalLua = Join-Path $OrchDst 'local.lua'
$LocalExample = Join-Path $Root 'templates\local.lua.example'
if (-not (Test-Path $LocalLua) -and (Test-Path $LocalExample)) {
  Copy-Item $LocalExample $LocalLua
}

$Snippet = Join-Path $Root 'rex\init-snippet.lua'
if (-not (Test-Path $Init)) { New-Item -ItemType File -Path $Init | Out-Null }
$content = Get-Content $Init -Raw -ErrorAction SilentlyContinue
if ($null -eq $content) { $content = '' }
if ($content -notmatch [regex]::Escape($MarkerBegin)) {
  Add-Content $Init "`n$(Get-Content $Snippet -Raw)"
  Write-Host "Appended orchestrator block to $Init"
}

Write-Host "Done. Run: rex config reload"
