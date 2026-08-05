# .NET 8 WPF Release Quality

Use this checklist for release-level work. Verify with representative real data, not only synthetic happy paths.

## Project Metadata

Set these properties in the project file:

```xml
<TargetFramework>net8.0-windows</TargetFramework>
<UseWPF>true</UseWPF>
<Nullable>enable</Nullable>
<ImplicitUsings>enable</ImplicitUsings>
<Version>1.2.0</Version>
<FileVersion>1.2.0.0</FileVersion>
<InformationalVersion>1.2.0</InformationalVersion>
<AssemblyTitle>Visible product name</AssemblyTitle>
<Product>Visible product name</Product>
<ApplicationIcon>Assets\app.ico</ApplicationIcon>
```

Increment the version for release-level changes. Keep product name consistent across window titles, message boxes, about/help content, export defaults, and file metadata.

## Assets And Text

- Include logos and ICO files as WPF `Resource` items.
- Use a multi-resolution 32-bit ICO containing at least 16, 24, 32, 48, 64, 128, and 256 px images.
- Extract and visually inspect the icon from the built EXE when source conversion can shift colors.
- Keep source XAML/C# and help files in UTF-8.
- Test Chinese text in the built application, dialogs, generated CSV, and published help file.
- Copy only intentional documentation to output and publish directories.

## Input Verification

Test:

- every declared file extension in the chooser filter;
- drag/drop extension validation;
- uppercase/lowercase extensions;
- UTF-8 with and without BOM;
- expected Chinese Windows fallback encoding;
- optional textual headers and markers;
- exact expected numeric count;
- too few, too many, nonnumeric, NaN, and infinite values;
- invalid units, zero/negative values, and cross-field constraints.

Do not use broad numeric regex extraction before respecting structured section markers; metadata numbers can be mistaken for measurements.

## Calculation Verification

Place domain calculations outside `MainWindow`. Check:

- known synthetic cases with expected values;
- real sample data;
- finite outputs;
- ordering and sign invariants;
- units and radial/diameter conversion;
- angle conventions and modulo range;
- integration or approximation tolerance;
- behavior when display rotation or reference overlays are enabled.

View state must not mutate the analysis result.

## UI Verification

Inspect the running app, preferably with UI Automation and screenshots:

- initial title, icon, and help/about page;
- default window without unwanted scrollbars;
- minimum window without clipped or overlapping text;
- clickable file area and chooser;
- primary and secondary button sizing;
- rounded inputs and dropdown popup states;
- disabled exports before analysis and enabled exports after success;
- error messages and status updates;
- plot wheel zoom, pan, reset, grid densities, toggles, and legend;
- full-screen entry, `Esc`, button exit, and exact state restoration;
- high-DPI rendering.

For performance-sensitive plots, interact rapidly while observing responsiveness. Verify that geometry is cached and mouse movement does not rebuild the data set.

## Export Verification

For PNG:

- export the current view options;
- inspect dimensions and file size;
- inspect the top-left pixel alpha and color;
- confirm there is no parent-layout offset or transparent band;
- visually inspect labels, legend, lines, and clipping.

Render through a local visual when exporting a nested WPF element:

```csharp
var exportVisual = new DrawingVisual();
using (var dc = exportVisual.RenderOpen())
{
    dc.DrawRectangle(Brushes.White, null, new Rect(0, 0, width, height));
    dc.DrawRectangle(new VisualBrush(plot), null, new Rect(0, 0, width, height));
}
bitmap.Render(exportVisual);
```

For CSV:

- write UTF-8 explicitly;
- use invariant numeric formatting;
- quote fields containing commas, quotes, or newlines;
- open and inspect the header and first data record;
- preserve original analysis values even when the plot is rotated.

## Build And Publish

Run a Release build and address warnings:

```powershell
dotnet build <project> -c Release
```

Use `scripts/publish.ps1` for deterministic dual publishing. Publish into a new version directory, or pass `-Overwrite` only after confirming the exact target.

Expected outputs:

- framework-dependent: EXE, DLL, `.deps.json`, `.runtimeconfig.json`, and intentional docs; no PDB;
- win-x64: one self-contained EXE and intentional docs; no PDB or loose runtime DLLs.

## Artifact Verification

For each release EXE:

- inspect `FileVersion`, `ProductName`, size, and SHA-256;
- launch from the release directory rather than `bin`;
- confirm it remains running and shows the expected main window title;
- close the exact process started for verification;
- test the framework-dependent build on a machine with .NET 8 Desktop Runtime when possible;
- test the self-contained build on a clean Windows environment when possible.

Report which environment-dependent checks were not possible. A launch on the development machine does not prove clean-machine compatibility.
