<#
.SYNOPSIS
    Ce script sert à créer les archives .pk3 et les .zip de distribution par langue.
.DESCRIPTION
    Utilise l'outil mohbuilder pour compiler les .map en .bsp, génère les archives .pk3 
    et les combine avec le dossier assets/ dans un fichier .zip final.
.PARAMETER Version
    Numéro de version de release à ajouter en suffixe (ex: v1.0.0).
#>
[CmdletBinding()]
param (
    [Parameter(Mandatory = $false)]
    [string]$Version = ""
)

$Languages = @("fr-FR", "en-US")
$ModName = "zzz_mohu_remake"

# Utilisation de $PSScriptRoot pour garantir des chemins absolus fiables
$RootDir = $PSScriptRoot
$DistDir = Join-Path $RootDir "dist"
$SrcCoreDir = Join-Path $RootDir "src_core"
$LocDir = Join-Path $RootDir "loc"
$TemplatesDir = Join-Path $RootDir "templates"
$AssetsDir = Join-Path $RootDir "assets"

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
    
    if (Test-Path $StringsFile) {
        Get-Content $StringsFile -Encoding UTF8 | ForEach-Object {
            if ($_ -match '^\s*([^#;=\s]+)\s*=\s*"(.*)"\s*$') {
                $Translations[$matches[1]] = $matches[2]
            }
        }
    }

    # 2. Copier src_core
    if (Test-Path "$SrcCoreDir\*") {
        Copy-Item -Path "$SrcCoreDir\*" -Destination $TempBuild -Recurse -Force
    }

    # 3. Copier les assets spécifiques à la langue
    $LangSpecificDir = Join-Path $LocDir $Lang
    if (Test-Path $LangSpecificDir) {
        Get-ChildItem -Path $LangSpecificDir -Exclude "strings.txt" | ForEach-Object {
            Copy-Item -Path $_.FullName -Destination $TempBuild -Recurse -Force
        }
    }

    # 4. Traiter les templates (.scr)
    if (Test-Path $TemplatesDir) {
        Get-ChildItem -Path $TemplatesDir -Recurse -File | ForEach-Object {
            $RelativePath = $_.FullName.Substring($TemplatesDir.Length).TrimStart('\', '/')
            $DestFile = Join-Path $TempBuild $RelativePath
            
            New-Item -ItemType Directory -Path (Split-Path $DestFile) -Force | Out-Null
            $Content = Get-Content $_.FullName -Raw -Encoding UTF8

            foreach ($Key in $Translations.Keys) {
                $SafeValue = $Translations[$Key] -replace '"', '\"'
                $Content = $Content.Replace("[$Key]", $SafeValue)
            }

            [System.IO.File]::WriteAllText($DestFile, $Content, $AnsiEncoding)
        }
    }

    # 5. Créer le fichier .pk3
    $VersionSuffix = if (-not [string]::IsNullOrEmpty($Version)) { "_$Version" } else { "" }
    $Pk3Name = "${ModName}_${Lang}${VersionSuffix}.pk3"
    $Pk3Path = Join-Path $DistDir $Pk3Name
    
    # Les PK3 sont des ZIP Deflate avec des chemins internes séparés par des /.
    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $Pk3 = [System.IO.Compression.ZipFile]::Open($Pk3Path, [System.IO.Compression.ZipArchiveMode]::Create)
    try {
        Get-ChildItem -LiteralPath $TempBuild -Recurse -ErrorAction Stop | ForEach-Object {
            $EntryName = $_.FullName.Substring($TempBuild.Length).TrimStart('\').Replace('\', '/')
            if ($_.PSIsContainer) {
                if (-not (Get-ChildItem -LiteralPath $_.FullName -ErrorAction Stop)) {
                    $Pk3.CreateEntry("$EntryName/") | Out-Null
                }
            } else {
                [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $Pk3, $_.FullName, $EntryName, [System.IO.Compression.CompressionLevel]::Optimal
                ) | Out-Null
            }
        }
    } finally {
        $Pk3.Dispose()
    }

    # 6. Créer le .zip final de distribution (contient le .pk3 + le contenu de assets/)
    $ZipStaging = Join-Path $DistDir "staging_$Lang"
    New-Item -ItemType Directory -Path $ZipStaging | Out-Null

    # Copier le .pk3 généré dans le dossier de staging
    Copy-Item -Path $Pk3Path -Destination $ZipStaging

    # Copier le contenu du dossier assets/ global (s'il existe)
    if ((Test-Path $AssetsDir) -and (Get-ChildItem -Path $AssetsDir)) {
        Copy-Item -Path "$AssetsDir\*" -Destination $ZipStaging -Recurse -Force
    }

    # Compresser le tout dans le .zip final
    $FinalZipPath = Join-Path $DistDir "${ModName}_${Lang}${VersionSuffix}.zip"
    Compress-Archive -Path "$ZipStaging\*" -DestinationPath $FinalZipPath -Force

    # Nettoyage des dossiers temporaires
    Remove-Item $TempBuild -Recurse -Force
    Remove-Item $ZipStaging -Recurse -Force

    # Suppression du .pk3 devenu inutile dans dist (puisqu'intégré dans le .zip final)
    Remove-Item -Path $Pk3Path -Force

    Write-Host "Archive ZIP générée : $FinalZipPath (contient le .pk3 et les assets)" -ForegroundColor Green
}