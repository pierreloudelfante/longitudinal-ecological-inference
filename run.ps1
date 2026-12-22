# Run the original v2.6 scripts in a separate, extracted portable kit.
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$Kit,
    [ValidateSet('Plan', 'Download', 'Check', 'Run')] [string]$Action = 'Plan',
    [string]$DataPath,
    [string]$Rscript
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $Kit).ProviderPath
$scripts = @{
    'REPRODUIRE_TOUT.ps1' = '4a2c4bdfeadc20222ce65fddb381d3b40eb9498dbb151264d7441b74387079c1'
    'TELECHARGER_DONNEES_BRUTES.ps1' = '1fb878ba78ffc870edebd65d49ead04b4fc1640c5ec223ea61e9317799e21d05'
}
foreach ($name in $scripts.Keys) {
    $path = Join-Path $root $name
    if (!(Test-Path -LiteralPath $path -PathType Leaf) -or
        (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash -ne $scripts[$name]) {
        throw "Missing or modified $name. Set -Kit to the extracted v2.6 portable kit."
    }
}

# Resolve paths before the kit changes its working directory.
if ($DataPath) {
    if ($Action -eq 'Plan') { throw 'Use -DataPath with Download, Check or Run.' }
    $DataPath = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($DataPath)
    # A final backslash can escape the closing quote of a path with spaces in Windows PowerShell.
    if ($DataPath -ne [IO.Path]::GetPathRoot($DataPath)) { $DataPath = $DataPath.TrimEnd('\') }
}
if ($Rscript -and $Action -notin 'Check', 'Run') { throw 'Use -Rscript with Check or Run.' }

$scriptPath = Join-Path $root 'REPRODUIRE_TOUT.ps1'
$options = @()
if ($Action -eq 'Plan') {
    $options += '-PlanSeulement'
} elseif ($Action -eq 'Download') {
    $scriptPath = Join-Path $root 'TELECHARGER_DONNEES_BRUTES.ps1'
    if ($DataPath) { $options += @('-DossierDestination', $DataPath) }
} else {
    $options += @('-ExigerRessourcesRecommandees', '-MinimumFreeDiskGB', '50', '-MinimumAvailableMemoryGB', '5')
    if ($Action -eq 'Check') { $options += '-PreflightSeulement' }
    if ($DataPath) { $options += @('-DossierDonneesBrutes', $DataPath) }
    if ($Rscript) { $options += @('-RscriptExe', (Resolve-Path -LiteralPath $Rscript).ProviderPath) }
}

& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $scriptPath @options
exit $LASTEXITCODE
