# WPF Desktop App Builder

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

## Install for Codex

After placing this repository on GitHub, install it with the Codex skill installer:

```powershell
python $env:USERPROFILE\.codex\skills\.system\skill-installer\scripts\install-skill-from-github.py `
  --repo YOUR-GITHUB-NAME/wpf-desktop-app-builder `
  --path . `
  --name wpf-desktop-app-builder
```

Then invoke it explicitly with:

```text
$wpf-desktop-app-builder
```

The skill can also be selected automatically when the request clearly involves building or modifying a WPF desktop application.

## Design direction

The default visual direction is restrained and practical: white, light gray, dark gray, clear labels, stable layouts, and restrained accent color. Adapt the included styles when appropriate; preserve an established application theme when one already exists.

## Quality bar

Successful compilation is not treated as complete verification. The workflow expects a real representative input, functional controls, error paths, exports, published artifacts, and an actual startup check before claiming completion.

## License

This project is released under the [PolyForm Noncommercial License 1.0.0](LICENSE).

You may copy, modify, and distribute the project for noncommercial purposes, subject to the license terms. Commercial use is not permitted without separate permission from the licensor.

This project is **not** released under the MIT License. MIT permits commercial use, while this project intentionally does not.
