#requires -Version 5.1
<#
    publish.ps1 参数护栏测试。
    只验证发布校验逻辑。前 6 例不触发真实的 dotnet publish（版本解析用例除外，
    它使用一个必然编译失败的项目，靠输出目录名观察解析结果）；最后一例真实发布
    一个最小控制台工程，核对 -VersionTag 是否写进了产物 FileVersion。

    用法：pwsh -File tests/publish.tests.ps1
#>
[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"
$scriptPath = Join-Path (Split-Path -Parent $PSScriptRoot) "scripts/publish.ps1"

if (-not (Test-Path -LiteralPath $scriptPath)) {
    throw "publish.ps1 not found: $scriptPath"
}

$script:passed = 0
$script:failed = 0
$workRoot = Join-Path ([IO.Path]::GetTempPath()) ("publish-tests-" + [Guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $workRoot -Force | Out-Null

function Assert-Throws {
    param([string]$Name, [scriptblock]$Action, [string]$ExpectPattern)

    try {
        & $Action 2>&1 | Out-Null
    }
    catch {
        if ($_.Exception.Message -match $ExpectPattern) {
            $script:passed++
            Write-Host "PASS  $Name"
        }
        else {
            $script:failed++
            Write-Host "FAIL  $Name (unexpected message: $($_.Exception.Message))"
        }
        return
    }

    $script:failed++
    Write-Host "FAIL  $Name (no error was thrown)"
}

function New-FakeProject {
    param([string]$Directory, [string]$Name = "Probe.csproj", [string]$ExtraProperty = "")

    New-Item -ItemType Directory -Path $Directory -Force | Out-Null
    $csproj = @"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>WinExe</OutputType>
    <TargetFramework>net8.0-windows</TargetFramework>
    <UseWPF>true</UseWPF>
    $ExtraProperty
  </PropertyGroup>
</Project>
"@
    $path = Join-Path $Directory $Name
    Set-Content -LiteralPath $path -Value $csproj -Encoding UTF8
    Set-Content -LiteralPath (Join-Path $Directory "Program.cs") -Value "this is not valid csharp" -Encoding UTF8
    return $path
}

try {
    # 1. 项目不存在
    Assert-Throws -Name "missing project is rejected" -ExpectPattern "找不到路径|Cannot find path|does not exist" -Action {
        & $scriptPath -Project (Join-Path $workRoot "nope.csproj")
    }

    # 2. 指向非 .csproj 文件
    $notProject = Join-Path $workRoot "README.md"
    Set-Content -LiteralPath $notProject -Value "not a project"
    Assert-Throws -Name "non-csproj target is rejected" -ExpectPattern "\.csproj" -Action {
        & $scriptPath -Project $notProject
    }

    $projectPath = New-FakeProject -Directory (Join-Path $workRoot "proj")

    # 3. VersionTag 目录穿越
    Assert-Throws -Name "version tag traversal is rejected" -ExpectPattern "VersionTag" -Action {
        & $scriptPath -Project $projectPath -OutputRoot (Join-Path $workRoot "out") -VersionTag "../../evil"
    }

    # 4. Runtime 目录穿越
    Assert-Throws -Name "runtime traversal is rejected" -ExpectPattern "Runtime" -Action {
        & $scriptPath -Project $projectPath -OutputRoot (Join-Path $workRoot "out") -VersionTag "1.0.0" -Runtime "..\..\escaped"
    }

    # 5. 目标版本目录已存在且未指定 -Overwrite
    $existingTag = Join-Path (Join-Path $workRoot "out") "v1.0.0"
    New-Item -ItemType Directory -Path $existingTag -Force | Out-Null
    Assert-Throws -Name "existing release directory requires -Overwrite" -ExpectPattern "Overwrite" -Action {
        & $scriptPath -Project $projectPath -OutputRoot (Join-Path $workRoot "out") -VersionTag "1.0.0"
    }

    # 6. 未显式给 VersionTag 时，从 csproj 读取版本（无 Version 元素也不应崩溃）
    $versionlessProject = New-FakeProject -Directory (Join-Path $workRoot "versionless")
    try {
        & $scriptPath -Project $versionlessProject -OutputRoot (Join-Path $workRoot "out2") -Runtime "win-x64" 2>&1 | Out-Null
    }
    catch {
        # 预期在 dotnet publish 阶段失败（项目内容非法），此处只关心版本目录名
        Write-Verbose "expected publish failure: $($_.Exception.Message)"
    }
    if (Test-Path -LiteralPath (Join-Path (Join-Path $workRoot "out2") "v1.0.0")) {
        $script:passed++
        Write-Host "PASS  version falls back to 1.0.0 without crashing"
    }
    else {
        $script:failed++
        Write-Host "FAIL  version fallback did not produce v1.0.0"
    }

    # 7. 非数值 VersionTag 发布前被拒绝（它必须能写进产物版本）
    Assert-Throws -Name "non numeric version tag is rejected" -ExpectPattern "numeric version" -Action {
        & $scriptPath -Project $projectPath -OutputRoot (Join-Path $workRoot "out3") -VersionTag "nightly"
    }

    # 8. P0-3：-VersionTag 必须落到产物（目录名 v9.9.9 与两个 EXE 的 FileVersion 9.9.9.0 一致）
    $realDirectory = Join-Path $workRoot "real"
    New-Item -ItemType Directory -Path $realDirectory -Force | Out-Null
    @"
<Project Sdk="Microsoft.NET.Sdk">
  <PropertyGroup>
    <OutputType>Exe</OutputType>
    <TargetFramework>net8.0</TargetFramework>
  </PropertyGroup>
</Project>
"@ | Set-Content -LiteralPath (Join-Path $realDirectory "Real.csproj") -Encoding UTF8
    Set-Content -LiteralPath (Join-Path $realDirectory "Program.cs") -Value 'System.Console.WriteLine("ok");' -Encoding UTF8

    $realOutputRoot = Join-Path $workRoot "realout"
    $realFailure = $null
    try {
        & $scriptPath -Project (Join-Path $realDirectory "Real.csproj") -OutputRoot $realOutputRoot -VersionTag "9.9.9" 2>&1 | Out-Null
    }
    catch {
        $realFailure = $_.Exception.Message
    }

    if ($null -ne $realFailure) {
        $script:failed++
        Write-Host "FAIL  version tag is stamped into published binaries ($realFailure)"
    }
    else {
        $expectedFileVersion = "9.9.9.0"
        $mismatches = @()
        foreach ($relative in @("v9.9.9\framework-dependent\Real.exe", "v9.9.9\win-x64\Real.exe")) {
            $executable = Join-Path $realOutputRoot $relative
            if (-not (Test-Path -LiteralPath $executable)) {
                $mismatches += "missing $relative"
                continue
            }
            $reportedVersion = [Diagnostics.FileVersionInfo]::GetVersionInfo($executable).FileVersion
            if ($reportedVersion -ne $expectedFileVersion) {
                $mismatches += "$relative reports FileVersion $reportedVersion"
            }
        }
        if ($mismatches.Count -eq 0) {
            $script:passed++
            Write-Host "PASS  version tag is stamped into published binaries"
        }
        else {
            $script:failed++
            Write-Host "FAIL  version tag is stamped into published binaries ($($mismatches -join '; '))"
        }
    }

    # 9. P0-1 回归：工程无 <Version> 且不传 -VersionTag 时，仍应发布为 v1.0.0 / FileVersion 1.0.0.0
    $fallbackOutputRoot = Join-Path $workRoot "realout2"
    $fallbackFailure = $null
    try {
        & $scriptPath -Project (Join-Path $realDirectory "Real.csproj") -OutputRoot $fallbackOutputRoot 2>&1 | Out-Null
    }
    catch {
        $fallbackFailure = $_.Exception.Message
    }
    $fallbackExecutable = Join-Path $fallbackOutputRoot "v1.0.0\framework-dependent\Real.exe"
    if ($null -ne $fallbackFailure) {
        $script:failed++
        Write-Host "FAIL  project without <Version> still publishes as v1.0.0 ($fallbackFailure)"
    }
    elseif (-not (Test-Path -LiteralPath $fallbackExecutable)) {
        $script:failed++
        Write-Host "FAIL  project without <Version> still publishes as v1.0.0 (v1.0.0 directory missing)"
    }
    elseif ([Diagnostics.FileVersionInfo]::GetVersionInfo($fallbackExecutable).FileVersion -ne "1.0.0.0") {
        $script:failed++
        Write-Host "FAIL  project without <Version> still publishes as v1.0.0 (FileVersion is $([Diagnostics.FileVersionInfo]::GetVersionInfo($fallbackExecutable).FileVersion))"
    }
    else {
        $script:passed++
        Write-Host "PASS  project without <Version> still publishes as v1.0.0"
    }
}
finally {
    Remove-Item -LiteralPath $workRoot -Recurse -Force -ErrorAction SilentlyContinue
}

Write-Host ""
Write-Host "Passed: $script:passed  Failed: $script:failed"
if ($script:failed -gt 0) { exit 1 }
exit 0
