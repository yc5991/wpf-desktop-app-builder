---
name: wpf-desktop-app-builder
description: Build, design, debug, test, package, and publish production-ready Windows desktop applications with C#/.NET and WPF (XAML, MVVM). Use this as the primary skill when Codex is asked to create or modify a WPF desktop app, turn a script or engineering workflow into a Windows GUI, implement data import, charts, forms, navigation, settings, export, help, branding, DPI-aware responsive layouts, or produce framework-dependent and self-contained Windows releases. Covers new and existing projects, especially .NET 8 WPF applications.
---

# WPF Desktop App Builder

Build an actual usable WPF Windows desktop application, carry it through realistic verification, and deliver reproducible release packages.

Use this Skill as the default route for WPF desktop application work. Do not route WPF requests to WinUI, WinForms, MAUI, or web UI guidance unless the user explicitly asks to change frameworks.

## Load Resources

- Read [references/design-system.md](references/design-system.md) completely before designing or changing a UI.
- Read [references/release-quality.md](references/release-quality.md) completely before release-level verification or publishing.
- Reuse [assets/NeutralWpfStyles.xaml](assets/NeutralWpfStyles.xaml) when the requested visual direction matches it. Copy and adapt it; do not overwrite an established application theme blindly.
- Use [scripts/publish.ps1](scripts/publish.ps1) to create both release variants after validation.

## Execute The Workflow

### 1. Establish The Product Contract

Inspect the workspace first. Resolve these facts from existing files and conversation before asking:

- users and primary workflow;
- input formats, exact sample counts, units, headers, encodings, and malformed-data behavior;
- manual versus automatic inputs;
- required calculations and invariants;
- screen language, exports, help/about content, author, logo, and icon;
- offline operation and target Windows/runtime constraints.

Ask only for choices that materially alter the product. If the user explicitly requests questions before implementation, group a compact numbered requirements questionnaire and wait.

### 2. Inspect Or Create The Project

Run `dotnet --info` and inspect the target folder. Preserve overlapping user changes.

For a new app, prefer:

```powershell
dotnet new wpf -f net8.0 -n <ProjectName>
```

Keep dependencies minimal. Use built-in WPF drawing for ordinary 2D engineering plots. Introduce a plotting library only when it removes substantial domain complexity or the user requires its features.

### 3. Separate Responsibilities

Keep parsing, calculations, plotting, export, and UI orchestration in separate classes. Make calculations testable without opening a window. Preserve raw source values and calculated values separately.

Treat display transforms such as rotation, zoom, pan, reference overlays, and axis alignment as view state. Do not silently change analysis results or exported measurements.

### 4. Build The User Interface

Follow `references/design-system.md`. Show the working application as the first screen. Use Chinese UI text when requested and `Microsoft YaHei UI` for Chinese desktop applications.

Use stable dimensions and responsive grid tracks. Keep the default window free of scrollbars at the intended DPI. Put related short inputs on one row when space allows. Use clear labels and units.

For plots, cache data geometry and apply view transforms during rendering. Implement wheel zoom around the pointer, drag pan, reset, selectable grid density, fixed legends, and full-screen analysis when relevant. Avoid rebuilding thousands of points for every mouse event.

### 5. Harden Inputs And Outputs

Validate extensions in both file dialogs and drag/drop. Parse structured markers before falling back to numeric extraction. Require exact counts when the instrument contract requires them. Decode UTF-8 first and fall back to the known Windows encoding only when needed.

Make exports reflect current intentional view options. Render PNG through a local `DrawingVisual` or equivalent so parent offsets do not create transparent margins. Write CSV with explicit UTF-8 encoding and invariant numeric formatting.

### 6. Apply Product Metadata

Set `Version`, `FileVersion`, `InformationalVersion`, `AssemblyTitle`, `Product`, and `ApplicationIcon`. Update visible titles, dialogs, export defaults, help text, and author consistently. Use a multi-resolution 32-bit ICO and visually inspect the icon extracted from the built EXE if color fidelity matters.

### 7. Verify Before Publishing

Follow `references/release-quality.md`. At minimum:

- build Release with zero errors and address warnings;
- analyze a real representative file and verify key numeric invariants;
- exercise every control, disabled state, drag/drop path, error path, zoom, pan, reset, and full-screen restoration;
- export and inspect PNG pixels and CSV content;
- confirm the default window has no unwanted scrollbar or clipped text;
- launch both final EXEs and confirm title, icon, version, and help file.

Do not treat successful compilation as product verification.

### 8. Publish Both Variants

Run:

```powershell
& <skill-dir>\scripts\publish.ps1 `
  -Project <absolute-csproj-path> `
  -OutputRoot <absolute-release-root> `
  -VersionTag <version> `
  -VerifyStartup
```

Use `-Overwrite` only after resolving and confirming the exact version directory. Deliver:

- `framework-dependent`: smaller, requires .NET 8 Desktop Runtime, keep adjacent DLL and JSON files;
- `win-x64`: self-contained single EXE plus intentional documentation, larger but runtime-independent.

Report direct paths, package sizes, runtime requirement, verification performed, and anything not tested.

## Preserve These Standards

- Keep the app domain-specific and operational, not a marketing page.
- Keep edits scoped and retain user assets and unrelated work.
- Prefer deterministic calculations and structured parsing.
- Maintain equal X/Y plot scale unless distortion is explicitly requested.
- Keep color restrained; use white, gray, and dark gray for the neutral style, with brand color limited to provided assets.
- Never release from a stale output directory.
- Never claim a single-file or runtime-independent build without inspecting and launching the published artifact.
