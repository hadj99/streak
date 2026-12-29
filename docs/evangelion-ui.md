# Evangelion-UI (EVA-UI) themes

Streak ships three switchable Evangelion variants, ported from the EVA-UI
shadcn registry block [`eva-all`](https://www.ff.bio/r/eva-all.json).
Pick yours in **Settings → Color theme → EVANGELION-UI**:

| Variant | Id | Look |
|---|---|---|
| EVA-01 · NERV | `eva_nerv` (default for new installs) | Deep violet ground, acid-green accent, orange monitor frame |
| EVA-02 · Combat | `eva_02` | Black ground, signal red/orange accent |
| MAGI · Original | `eva_magi` | The registry palette as-is: `#060405` ground, `#F08724` frame, `#F4E8DC` ink, `#5EE39B` mint, `#E31C18` alert |

Each variant has light and dark palettes, so it follows the system theme
setting like any other color theme. The classic themes (Catppuccin, Tokyo
Night, Nord, Gruvbox, Rosé Pine) are still listed under **CLASSIC THEMES**,
and a color theme stored as `''` (the old default) is still honoured — only
a first run with nothing stored defaults to EVA-01.

## Why not `pnpm dlx shadcn add …`?

That command scaffolds **React** components into a web project. Streak is a
Flutter app (no `package.json`), so the registry was ported instead: same
tokens, same component anatomy, native Dart widgets. The mapping:

| Registry (`eva-all.json` deps) | Flutter port |
|---|---|
| `eva-ui` + `eva-sync-styles` (tokens: frame orange, cream ink, mint band, alert red) | `lib/app/theme/eva_theme.dart` (`EvaTokens`) + palettes in `lib/app/theme/color_themes.dart` |
| `eva-sync-block` / `eva-sync-model` | `EvaPanel` + `EvaSyncPanel` in `lib/core/eva/eva_kit.dart` (Today's sync-rate hero) |
| `eva-status-plate` | `EvaStatusPlate` (STANDBY / NOMINAL / WARNING / ALERT) |
| `eva-meter`, `eva-level-bars`, `eva-progress` | `EvaMeter` (segmented blocks, drift/out colours) |
| `eva-emergency`, `eva-alert-flash` | `EvaEmergencyStrip` |
| `eva-hex-field`, `eva-offset-strips` (monitor grid/scanlines) | `EvaGridPainter`, painted by `AppBackground` in Eva themes |

## Fonts

Eva themes bundle three faces (declared in `pubspec.yaml`, files in
`fonts/`): **Barlow Condensed** (telop/headings/body), **League Gothic**
(display numerals and titles) and **Roboto Mono** (meta readouts).
They are Latin-only, so every Eva text style falls back to the app
style's own font — Arabic, CJK and other scripts keep their familiar
glyphs while Latin text goes full monitor.

## Notes section

The shell gains a **Notes tab** (after Settings, `notebookPen` icon)
showing `AllNotesPage` embedded — search, habit filters, day groups.
It follows the existing `notesEnabled` setting: turn notes off and
the tab disappears. (The minimal phone layout keeps its in-page
notes button instead of tabs.)

## What changes when an Eva variant is on

* **Surfaces**: square corners (4px) with a 2px frame border on cards,
  dialogs, sheets, snackbars and text fields (`AppTheme._build` / `_express`),
  plus square chips, tabs, segmented buttons, menus, FABs, icon buttons,
  checkboxes, switches, date pickers, tooltips and a 2px frame rule under
  app bars (`AppTheme._evaWrap`).
* **Background**: faint monitor grid + scanlines over the flat themed ground.
* **Today**: the progress ring/wave hero becomes the sync monitor — SYNC
  RATE / DONE / STREAK readouts, status plate, segmented meter. Localized
  copy is unchanged; Eva adds only its Latin telop codes.
* **Branding**: rail and onboarding show the hybrid `STREAK × NERV` marks.
* **Navigation**: classic/express nav pills go square with a frame border.

Everything else — features, flows, data, the three app styles
(classic/minimal/express) — is untouched. Switching back to any classic
theme restores the original look exactly.

## Android release

Version `2.16.0+27` (Eva fonts/shapes + Notes tab; `2.15.0` added the variants). The `Build & Release` workflow (`.github/workflows/build-apk.yml`)
builds split APKs per ABI: the PR job uploads release-mode **and** debug
test APKs as artifacts, and a manual dispatch with tag `v2.16.0` publishes
the signed release APKs (plus debug APKs) on a GitHub release.

> **Signing secrets required:** the signed release job needs
> `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_PASSWORD` and `KEY_ALIAS`
> in Settings → Secrets → Actions. Without them the job fails fast with a
> clear annotation instead of a Gradle keystore error. The PR artifacts
> are signed with the debug key and install fine for testing, but they
> are not the production-signed release.
