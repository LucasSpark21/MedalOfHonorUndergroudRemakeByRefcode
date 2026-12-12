<#
.SYNOPSIS
    Ce script ne sert qu'uniquement à créer les archives pk3.
.DESCRIPTION
    Utilise l'outil mohbuilder pour compiler les .map en .bsp et génère les archives.
.PARAMETER Version
    Numéro de version de release à ajouter en suffixe (ex: v1.0.0).
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$Version = ""
)

$Languages = @("fr-FR", "en-US")
$ModName = "zzz_monmod"

# Utilisation de $PSScriptRoot pour garantir des chemins absolus fiables
$RootDir = $PSScriptRoot
$DistDir = Join-Path $RootDir "dist"
$SrcCoreDir = Join-Path $RootDir "src_core"
$LocDir = Join-Path $RootDir "loc"
$TemplatesDir = Join-Path $RootDir "templates"

# Nettoyage et création du dossier de sortie
if (Test-Path $DistDir) { Remove-Item $DistDir -Recurse -Force }
New-Item -ItemType Directory -Path $DistDir | Out-Null

$AnsiEncoding = [System.Text.Encoding]::GetEncoding(1252)

foreach ($Lang in $Languages) {
    Write-Host "Compilation de la version : $Lang..." -ForegroundColor Cyan
    $TempBuild = Join-Path $DistDir "temp_$Lang"
    New-Item -ItemType Directory -Path $TempBuild | Out-Null

    # 1. Charger les traductions
    $Translations = @{}
    $StringsFile = Join-Path $LocDir "$Lang\strings.txt"
    
    Get-Content $StringsFile -Encoding UTF8 | ForEach-Object {
        if ($_ -match '^\s*([^#;=\s]+)\s*=\s*"(.*)"\s*$') {
            $Translations[$matches[1]] = $matches[2]
        }
    }

    # 2. Copier src_core
    if (Test-Path "$SrcCoreDir\*") {
        Copy-Item -Path "$SrcCoreDir\*" -Destination $TempBuild -Recurse -Force
    }

    # 3. Copier les assets spécifiques à la langue
    Get-ChildItem -Path (Join-Path $LocDir $Lang) -Exclude "strings.txt" | ForEach-Object {
        Copy-Item -Path $_.FullName -Destination $TempBuild -Recurse -Force
    }

    # 4. Traiter les templates (.scr)
    Get-ChildItem -Path $TemplatesDir -Recurse -File | ForEach-Object {
        $RelativePath = $_.FullName.Substring($TemplatesDir.Length).TrimStart('\')
        $DestFile = Join-Path $TempBuild $RelativePath
        
        New-Item -ItemType Directory -Path (Split-Path $DestFile) -Force | Out-Null
        $Content = Get-Content $_.FullName -Raw -Encoding UTF8

        foreach ($Key in $Translations.Keys) {
            $SafeValue = $Translations[$Key] -replace '"', '\"'
            $Content = $Content.Replace("[$Key]", $SafeValue)
        }

        [System.IO.File]::WriteAllText($DestFile, $Content, $AnsiEncoding)
    }

    # 5. Créer le .pk3 (avec gestion du suffixe de version si présent)
    $VersionSuffix = if (-not [string]::IsNullOrEmpty($Version)) { "_$Version" } else { "" }
    $ZipPath = Join-Path $DistDir "${ModName}_${Lang}${VersionSuffix}.zip"
    $Pk3Path = Join-Path $DistDir "${ModName}_${Lang}${VersionSuffix}.pk3"
    
    Compress-Archive -Path "$TempBuild\*" -DestinationPath $ZipPath -Force
    Move-Item -Path $ZipPath -Destination $Pk3Path -Force

    Remove-Item $TempBuild -Recurse -Force
    Write-Host "Généré : $Pk3Path" -ForegroundColor Green
}