# Neutral WPF Desktop Design System

Use this reference for quiet engineering, analysis, measurement, and operational desktop tools. Adapt dimensions to content while preserving the visual hierarchy.

## Visual Direction

Build a white and light-gray interface with moderate text contrast. Avoid pure black fills, strong blue-gray themes, gradients, decorative blobs, oversized headings, and card-heavy marketing layouts.

Recommended palette:

| Role | Color |
|---|---|
| Window canvas | `#F6F6F6` |
| Main panels and controls | `#FFFFFF` |
| Primary text | `#303030` |
| Body text | `#4A4A4A` |
| Muted text | `#6E6E6E` |
| Control text/accent | `#707070` |
| Border | `#D8D8D8` |
| Divider/grid | `#EDEDED` |
| Hover fill | `#F5F5F5` |
| Selected fill | `#ECECEC` |

Use a supplied brand logo at its real colors. Do not spread the logo color through the controls unless explicitly requested.

## Typography

- Use `Microsoft YaHei UI` for Chinese interfaces.
- Use 18-21 px only for application or dialog titles.
- Use 15 px semibold for section headings.
- Use 12-13 px for labels, buttons, and body copy.
- Use 11 px for supporting labels and metadata.
- Use `Consolas` only for equations, identifiers, or code-like output.
- Keep letter spacing at zero and allow text wrapping where content can vary.

## Layout

Use these as reliable starting values:

- default window: `1280 x 820`;
- minimum window: about `1040 x 680` after testing;
- app header: 60-64 px high;
- left settings rail: 300-340 px wide;
- main content margin: 20-24 px;
- panel gap: 12-16 px;
- control height: 34-44 px.

Keep a visible header with logo, literal application name, a short workflow subtitle, and a compact help button. Use the rest of the first screen for the actual tool.

Use a sidebar for repeated settings and exports. Keep it compact enough that the default window does not show a vertical scrollbar. Place related short fields, such as major/minor values or ranges, in one row. Retain a scrollbar as a fallback for smaller windows and high DPI.

Use unframed page layout for major regions. Use bordered panels only for cohesive tools, result groups, dialogs, and repeated records. Do not place cards inside cards.

## Shape And Borders

- Buttons: white fill, 1 px gray outline, 4-5 px radius.
- Text inputs: white fill, 1 px outline, 8 px radius.
- Dropdowns: white fill, 1 px outline, 8-10 px radius; use a soft popup shadow.
- Main panels: white fill, 1 px outline, 5 px radius.
- File drop/selection area: light gray or white, 4-8 px radius, fully clickable.

Do not use pill-shaped controls unless the semantic element is a tag or status.

## Controls And States

Use familiar controls for the value type:

- icon or icon+text button for clear commands;
- toggle button or checkbox for persistent binary view state;
- combo box for mutually exclusive option sets;
- text box with a visible unit suffix for numeric entry;
- tabs for alternate views;
- slider/stepper only when continuous or incremental adjustment is useful.

Make hover, keyboard focus, checked, and disabled states visible without introducing strong colors. Checked tool buttons may use `#ECECEC` and a darker border. Disabled controls may use 45% opacity.

Keep command buttons wide enough for Chinese labels. Do not stretch a small secondary command across an entire section unless it is the primary action.

## Dropdown Style

Use a modern WPF dropdown with:

- rounded white selection field;
- gray chevron that rotates when open;
- popup aligned to the control width;
- 8-12 px popup radius and subtle gray shadow;
- 40-44 px rows;
- light-gray highlighted row;
- slightly darker selected row with a checkmark.

Reuse `assets/NeutralWpfStyles.xaml` as a starting point.

## Data And Result Presentation

Display high-value results in one horizontal row when width permits. Use a small muted label above a larger semibold value. Reserve enough height for long formulas and wrap them instead of clipping.

Keep units adjacent to values. Preserve numeric precision appropriate to the instrument and export more precision than the compact UI when justified.

## Plotting Experience

Treat the plot as the primary analysis surface:

- preserve equal X/Y scale for geometry;
- draw light minor grids, clearer major grids, and darker axes;
- offer standard, detailed, and fine grid density when close inspection matters;
- zoom at the mouse pointer and pan with left drag;
- cache thousands of points in `StreamGeometry` or another retained geometry;
- change only transforms and grid calculations during zoom/pan;
- reset with a visible button, double click, and `0` key when appropriate;
- put persistent view toggles beside reset in the plot toolbar;
- put a full-screen/exit-full-screen command at the lower-right of the plot;
- support `Esc` to leave full screen;
- keep a fixed screen-space legend that identifies raw data, fit, and references.

Reference geometry should use a gray dashed line so it remains distinct in grayscale. View alignment, reference circles, and similar comparison tools must not alter the underlying calculation or export values.

## Full Screen

For plot full screen, hide header, sidebar, results, status, and outer margins; maximize the window and preserve the previous `WindowState`, `WindowStyle`, and `ResizeMode`. Restore every property on exit and reset or re-fit the plot after layout settles.

## Accessibility And DPI

- Test at the machine's actual DPI and at least one smaller window.
- Ensure keyboard focus borders are visible.
- Keep text from overlapping units, icons, and adjacent controls.
- Give unfamiliar icons tooltips and accessible names.
- Use `SnapsToDevicePixels` for thin borders and plot grids.
- Avoid fixed pixel assumptions for dynamic text and formulas.
