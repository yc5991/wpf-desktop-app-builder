[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Project,

    [string]$OutputRoot,
    [string]$VersionTag,
    [string]$Runtime = "win-x64",
    [string]$Configuration = "Release",
    [string]$NuGetConfig,
    [switch]$Overwrite,
    [switch]$VerifyStartup
)

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

function Get-AbsolutePath {
    param([string]$Path, [string]$BasePath)

    if ([IO.Path]::IsPathRooted($Path)) {
        return [IO.Path]::GetFullPath($Path)
    }

    return [IO.Path]::GetFullPath((Join-Path $BasePath $Path))
}

function Invoke-DotNet {
    param([string[]]$Arguments)

    & dotnet @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "dotnet failed with exit code $LASTEXITCODE."
    }
}

function Test-PublishedApp {
    param([string]$Executable, [int]$WaitSeconds)

    $process = Start-Process -FilePath $Executable -WorkingDirectory (Split-Path -Parent $Executable) -PassThru
    try {
        Start-Sleep -Seconds $WaitSeconds
        $process.Refresh()
        if ($process.HasExited) {
            throw "Published application exited during startup verification: $Executable"
        }

        if ([string]::IsNullOrWhiteSpace($process.MainWindowTitle)) {
            throw "Published application did not create a titled main window: $Executable"
        }

        return $process.MainWindowTitle
    }
    finally {
        if (-not $process.HasExited) {
            Stop-Process -Id $process.Id
        }
    }
}

$projectPath = (Resolve-Path -LiteralPath $Project).Path
if ([IO.Path]::GetExtension($projectPath) -ne ".csproj") {
    throw "Project must point to a .csproj file."
}

$projectDirectory = Split-Path -Parent $projectPath
if ([string]::IsNullOrWhiteSpace($OutputRoot)) {
    $OutputRoot = Join-Path (Split-Path -Parent $projectDirectory) "release"
}
$outputRootPath = Get-AbsolutePath -Path $OutputRoot -BasePath (Get-Location).Path

if ([string]::IsNullOrWhiteSpace($VersionTag)) {
    [xml]$projectXml = Get-Content -LiteralPath $projectPath -Raw
    $declaredVersion = @($projectXml.Project.PropertyGroup.Version) | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | Select-Object -First 1
    $VersionTag = if ($null -eq $declaredVersion) { "1.0.0" } else { [string]$declaredVersion }
}

$safeTag = $VersionTag.Trim()
if ($safeTag -notmatch "^[A-Za-z0-9][A-Za-z0-9._-]*$") {
    throw "VersionTag contains unsupported path characters: $VersionTag"
}
if (-not $safeTag.StartsWith("v", [StringComparison]::OrdinalIgnoreCase)) {
    $safeTag = "v$safeTag"
}

$releaseDirectory = [IO.Path]::GetFullPath((Join-Path $outputRootPath $safeTag))
$rootPrefix = $outputRootPath.TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar) + [IO.Path]::DirectorySeparatorChar
if (-not $releaseDirectory.StartsWith($rootPrefix, [StringComparison]::OrdinalIgnoreCase)) {
    throw "Resolved release directory is outside OutputRoot: $releaseDirectory"
}

if ([IO.Directory]::Exists($releaseDirectory)) {
    if (-not $Overwrite) {
        throw "Release directory already exists. Use a new version or pass -Overwrite after confirming the target: $releaseDirectory"
    }
    [IO.Directory]::Delete($releaseDirectory, $true)
}

$frameworkDirectory = Join-Path $releaseDirectory "framework-dependent"
$standaloneDirectory = Join-Path $releaseDirectory $Runtime
[IO.Directory]::CreateDirectory($frameworkDirectory) | Out-Null
[IO.Directory]::CreateDirectory($standaloneDirectory) | Out-Null

$baseArguments = @("publish", $projectPath, "-c", $Configuration, "-r", $Runtime)
if (-not [string]::IsNullOrWhiteSpace($NuGetConfig)) {
    $nugetPath = (Resolve-Path -LiteralPath $NuGetConfig).Path
    $baseArguments += @("--configfile", $nugetPath)
}

Write-Host "Publishing framework-dependent release..."
Invoke-DotNet -Arguments ($baseArguments + @(
    "--self-contained", "false",
    "-p:DebugType=None",
    "-p:DebugSymbols=false",
    "-o", $frameworkDirectory
))

Write-Host "Publishing self-contained single-file release..."
Invoke-DotNet -Arguments ($baseArguments + @(
    "--self-contained", "true",
    "-p:PublishSingleFile=true",
    "-p:IncludeNativeLibrariesForSelfExtract=true",
    "-p:DebugType=None",
    "-p:DebugSymbols=false",
    "-o", $standaloneDirectory
))

Get-ChildItem -LiteralPath $releaseDirectory -Recurse -Filter *.pdb -File | ForEach-Object {
    [IO.File]::Delete($_.FullName)
}

$frameworkExecutables = @(Get-ChildItem -LiteralPath $frameworkDirectory -Filter *.exe -File)
$standaloneExecutables = @(Get-ChildItem -LiteralPath $standaloneDirectory -Filter *.exe -File)
if ($frameworkExecutables.Count -ne 1) {
    throw "Expected exactly one framework-dependent EXE, found $($frameworkExecutables.Count)."
}
if ($standaloneExecutables.Count -ne 1) {
    throw "Expected exactly one standalone EXE, found $($standaloneExecutables.Count)."
}

$looseStandaloneLibraries = @(Get-ChildItem -LiteralPath $standaloneDirectory -Filter *.dll -File)
if ($looseStandaloneLibraries.Count -gt 0) {
    throw "Standalone output contains loose DLL files and is not a clean single-file release."
}

$startupTitles = @{}
if ($VerifyStartup) {
    $startupTitles["framework-dependent"] = Test-PublishedApp -Executable $frameworkExecutables[0].FullName -WaitSeconds 2
    $startupTitles[$Runtime] = Test-PublishedApp -Executable $standaloneExecutables[0].FullName -WaitSeconds 5
}

$artifacts = @(
    [PSCustomObject]@{
        Edition = "framework-dependent"
        Executable = $frameworkExecutables[0].FullName
        Bytes = $frameworkExecutables[0].Length
        FileVersion = [Diagnostics.FileVersionInfo]::GetVersionInfo($frameworkExecutables[0].FullName).FileVersion
        SHA256 = (Get-FileHash -LiteralPath $frameworkExecutables[0].FullName -Algorithm SHA256).Hash
        StartupTitle = $startupTitles["framework-dependent"]
    },
    [PSCustomObject]@{
        Edition = $Runtime
        Executable = $standaloneExecutables[0].FullName
        Bytes = $standaloneExecutables[0].Length
        FileVersion = [Diagnostics.FileVersionInfo]::GetVersionInfo($standaloneExecutables[0].FullName).FileVersion
        SHA256 = (Get-FileHash -LiteralPath $standaloneExecutables[0].FullName -Algorithm SHA256).Hash
        StartupTitle = $startupTitles[$Runtime]
    }
)

Write-Host "Release completed: $releaseDirectory"
$artifacts | Format-List
