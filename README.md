# WPF Desktop App Builder

[![CI](https://github.com/yc5991/wpf-desktop-app-builder/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yc5991/wpf-desktop-app-builder/actions/workflows/ci.yml)

An agent skill for building, redesigning, testing, packaging, and publishing production-ready Windows desktop applications with C#/.NET and WPF.

## What it helps with

- New and existing WPF desktop applications
- XAML and MVVM architecture
- Chinese business and engineering software interfaces
- Data import, validation, calculation, charts, and export
- DPI-aware layouts, zoom, pan, navigation, settings, and help pages
- Application branding, icons, version metadata, and release packaging
- Framework-dependent and self-contained Windows releases

## When to use it

Use this skill when an agent is asked to:

- create a WPF application or Windows desktop GUI;
- convert a script or engineering workflow into a C#/.NET desktop application;
- redesign or repair an existing WPF interface;
- add data processing, visualization, import/export, or desktop workflow features;
- validate, publish, or package a WPF application as an EXE.

This skill is intended to be the default route for WPF work. It is not a WinUI, WinForms, MAUI, or web application skill.

## Included workflow

1. Establish the product contract and inspect the existing workspace.
2. Create or inspect the WPF project.
3. Separate parsing, calculations, plotting, export, and UI orchestration.
4. Build a clear, responsive, DPI-aware interface.
5. Harden inputs and outputs.
6. Apply product metadata and branding.
7. Build and verify the application with representative data.
8. Publish framework-dependent and self-contained variants.

## Package contents

- `SKILL.md` — agent instructions
- `agents/openai.yaml` — display metadata and default invocation prompt
- `references/` — design and release-quality guidance
- `assets/` — reusable neutral WPF styles
- `scripts/` — deterministic publishing helper
- `tests/` — parameter guard tests for the publishing helper (`pwsh -File tests/publish.tests.ps1`)
- `.github/workflows/ci.yml` — parse, analyzer, and publish smoke test

## Install for Codex

After placing this repository on GitHub, install it with the Codex skill installer:

```powershell
python $env:USERPROFILE\.codex\skills\.system\skill-installer\scripts\install-skill-from-github.py `
  --repo yc5991/wpf-desktop-app-builder `
  --path . `
  --name wpf-desktop-app-builder
```

Then invoke it explicitly with:

```text
$wpf-desktop-app-builder
```

The skill can also be selected automatically when the request clearly involves building or modifying a WPF desktop application.

## Publishing helper

For a project-scoped installation, clone this repository into the corresponding skill folder. Keep `SKILL.md`, `references/`, `assets/`, and `scripts/` together.

- Claude Code uses `.claude/skills/wpf-desktop-app-builder/`. [Claude Code skills](https://code.claude.com/docs/en/skills)
- Antigravity uses `.agents/skills/wpf-desktop-app-builder/`. [Antigravity skills](https://antigravity.google/docs/skills)

Try the checked-in sample on Windows with the .NET 8 SDK installed.

```powershell
./scripts/publish.ps1 -Project samples/PublishDemo/PublishDemo.csproj -OutputRoot ./release -VersionTag 0.1.0 -VerifyStartup
```

The Windows CI job builds this same sample and starts both published programs.

`scripts/publish.ps1` produces both release variants in one run:

```powershell
.\scripts\publish.ps1 `
  -Project C:\work\MyApp\MyApp.csproj `
  -OutputRoot C:\work\MyApp\release `
  -VersionTag 1.2.0 `
  -VerifyStartup
```

| Parameter | Default | Notes |
|---|---|---|
| `-Project` | required | absolute or relative path to a `.csproj` |
| `-OutputRoot` | `<project parent>\release` | receives a `v<version>` subdirectory |
| `-VersionTag` | csproj `Version`, else `1.0.0` | MSBuild expressions and `Directory.Build.props` are resolved; a numeric tag (`1.2.3`, `1.2.3-beta`) is stamped into the binaries, and an explicit `FileVersion` in the csproj is overridden only when this parameter is passed |
| `-Runtime` | `win-x64` | RID of the self-contained variant |
| `-Configuration` | `Release` | passed to `dotnet publish` |
| `-NuGetConfig` | none | explicit `nuget.config` for restricted feeds |
| `-Overwrite` | off | deletes the existing version directory |
| `-VerifyStartup` | off | launches both EXEs and checks the main window title |

Expect exactly two artifacts: `framework-dependent\` (EXE + DLL + JSON, needs the .NET 8 Desktop Runtime) and `win-x64\` (one self-contained EXE). PDB files are stripped and the SHA-256 of both EXEs is reported.

If Windows blocks the script with an execution-policy error after downloading the repository as a ZIP, clear the zone marker and run it for the current process only:

```powershell
Get-ChildItem -Recurse scripts\*.ps1 | Unblock-File
pwsh -ExecutionPolicy Bypass -File .\scripts\publish.ps1 -Project <project.csproj> -VersionTag 1.2.0
```

Do not lower the machine-wide policy to run this script.

## Design direction

The default visual direction is restrained and practical: white, light gray, dark gray, clear labels, stable layouts, and restrained accent color. Adapt the included styles when appropriate; preserve an established application theme when one already exists.

## Quality bar

Successful compilation is not treated as complete verification. The workflow expects a real representative input, functional controls, error paths, exports, published artifacts, and an actual startup check before claiming completion.

## License

This project is released under the [PolyForm Noncommercial License 1.0.0](LICENSE).

You may copy, modify, and distribute the project for noncommercial purposes, subject to the license terms. Commercial use is not permitted without separate permission from the licensor.

This project is **not** released under the MIT License. MIT permits commercial use, while this project intentionally does not.
