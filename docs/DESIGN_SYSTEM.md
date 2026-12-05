# Ward (وِرد) Design System & Responsive Specification

This document is the permanent visual and responsive specification for the **Ward (وِرد)** Flutter application, ported faithfully from `reference_web/style.css` (`:root` and `body.dark`).

---

## 1. Color Tokens (`lib/core/theme/ward_colors.dart`)

All colors are defined once in `WardColors` (`ThemeExtension<WardColors>`) and mapped to Material 3 `ColorScheme`. No `Color(0x...)` or `Colors.*` literals are permitted anywhere else in the codebase.

### Core Brand & Surface Tokens

| Token | Light Hex | Dark Hex | Usage |
|---|---|---|---|
| `paper` | `#F7F4EC` | `#0E1915` | Scaffold / page background (`--paper`) |
| `surface` | `#FFFDF8` | `#15241E` | Elevated cards, sheets, dialogs (`--surface`) |
| `surfaceAlt` | `#EFEADC` | `#1B2D25` | Secondary containers, pills, chips (`--surface-alt`) |
| `ink` | `#1E2E27` | `#E4ECE6` | Primary body text (`--ink`) |
| `muted` | `#5A6A61` | `#9EB0A5` | Secondary text, captions, placeholders (`--muted`) |
| `line` | `#E4DCC8` | `#2A3E34` | Subtle dividers and card borders (`--line`) |
| `heading` | `#0E2821` | `#EDF2EB` | Headings and emphasis (`--heading`) |
| `gold` | `#C6A15B` | `#C6A15B` | Brand accent, highlights, active gold controls (`--gold`) |
| `goldDeep` | `#9D7A37` | `#DFC080` | Deep gold accent & interactive border/icon accent (`--gold-deep`) |
| `goldLight` | `#ECD9AC` | `#ECD9AC` | Soft gold highlights, dark-mode Mushaf accents (`--gold-light`) |
| `forest` | `#0E2821` | `#0E2821` | Deep forest primary brand surface (`--forest-bg`) |
| `forest2` | `#163A30` | `#163A30` | Forest gradient mid-tone (`--forest-2`) |
| `forest3` | `#1F4D3F` | `#1F4D3F` | Forest hover/active tone (`--forest-3`) |
| `appBarBg` | `#0E2821` (94%) | `#091410` (94%) | App bar / top header background |

### Mushaf Page Tokens (`.mushaf-*`)

| Token | Light Hex | Dark Hex |
|---|---|---|
| `mushafFrameBg` | `#F3EAD4` | `#1D2922` |
| `mushafFrameBorder` | `#CBB584` | `#463D28` |
| `mushafPageTop` | `#FFFDF7` | `#17231D` |
| `mushafPageBottom` | `#FAF5E8` | `#14201A` |
| `mushafPageBorder` | `#D9CFB7` | `#36473D` |
| `mushafPageInsetRing` | `#F1EAD8` | `#1E2D25` |
| `mushafText` | `#203328` | `#EDE6D4` |
| `mushafHeaderText` | `#775F35` | `#ECD9AC` |
| `mushafSurahHeading` | `#846635` | `#ECD9AC` |
| `mushafSurahHeadingBorder` | `#D6C295` | `#4F442C` |
| `mushafPageBadgeBg` | `#FFFAF0` | `#1E2D25` |
| `mushafAyahNumber` | `#886A34` | `#ECD9AC` |
| `mushafAyahHighlight` | `#C6A15B` (28%) | `#C6A15B` (28%) |

### Status Tokens

| Token | Light Hex | Dark Hex |
|---|---|---|
| `success` / `onSuccess` | `#1B6B45` / `#FFFFFF` | `#6EE7A8` / `#0E1915` |
| `warning` / `onWarning` | `#9A5B00` / `#FFFFFF` | `#F7C36A` / `#0E1915` |
| `error` / `onError` | `#B42318` / `#FFFFFF` | `#F29B91` / `#0E1915` |

---

## 2. Verified Contrast Matrix (WCAG 2.1)

Requirements: **≥ 4.5:1** for normal text, **≥ 3.0:1** for icons, interactive borders, and large text.

### Light Theme Pairs

| Foreground | Background | Ratio | Requirement | Status |
|---|---|---|---|---|
| `ink` (`#1E2E27`) | `paper` (`#F7F4EC`) | **12.95:1** | ≥ 4.5:1 text | Pass |
| `ink` (`#1E2E27`) | `surface` (`#FFFDF8`) | **14.00:1** | ≥ 4.5:1 text | Pass |
| `ink` (`#1E2E27`) | `surfaceAlt` (`#EFEADC`) | **11.84:1** | ≥ 4.5:1 text | Pass |
| `heading` (`#0E2821`) | `paper` (`#F7F4EC`) | **14.21:1** | ≥ 4.5:1 text | Pass |
| `heading` (`#0E2821`) | `surface` (`#FFFDF8`) | **15.37:1** | ≥ 4.5:1 text | Pass |
| `muted` (`#5A6A61`) | `paper` (`#F7F4EC`) | **5.21:1** | ≥ 4.5:1 text | Pass |
| `muted` (`#5A6A61`) | `surface` (`#FFFDF8`) | **5.63:1** | ≥ 4.5:1 text | Pass |
| `muted` (`#5A6A61`) | `surfaceAlt` (`#EFEADC`) | **4.76:1** | ≥ 4.5:1 text | Pass |
| `goldDeep` (`#9D7A37`) | `paper` (`#F7F4EC`) | **3.62:1** | ≥ 3.0:1 icons / interactive borders / large text | Pass |
| `goldDeep` (`#9D7A37`) | `surface` (`#FFFDF8`) | **3.92:1** | ≥ 3.0:1 icons / interactive borders / large text | Pass |
| `gold` (`#C6A15B`) | `forest` (`#0E2821`) | **6.44:1** | ≥ 4.5:1 text & icons | Pass |
| `goldLight` (`#ECD9AC`) | `forest` (`#0E2821`) | **11.22:1** | ≥ 4.5:1 text | Pass |
| `appBarFg` (`#FFFFFF`) | `forest` (`#0E2821`) | **15.62:1** | ≥ 4.5:1 text | Pass |
| `forest` (`#0E2821`) | `gold` (`#C6A15B`) | **6.44:1** | ≥ 4.5:1 text | Pass |
| `mushafText` (`#203328`) | `mushafPageTop` (`#FFFDF7`) | **13.19:1** | ≥ 4.5:1 text | Pass |
| `mushafSurahHeading` (`#846635`) | `mushafPageTop` (`#FFFDF7`) | **5.25:1** | ≥ 4.5:1 text | Pass |
| `success` (`#1B6B45`) | `surface` (`#FFFDF8`) | **6.38:1** | ≥ 4.5:1 text | Pass |
| `warning` (`#9A5B00`) | `surface` (`#FFFDF8`) | **5.34:1** | ≥ 4.5:1 text | Pass |
| `error` (`#B42318`) | `surface` (`#FFFDF8`) | **6.47:1** | ≥ 4.5:1 text | Pass |

*Note on Light `line` (`#E4DCC8`) & `gold` (`#C6A15B`) on light backgrounds:* `line` (`1.24:1`–`1.34:1`) is reserved strictly for subtle decorative card dividers (`outlineVariant`); interactive outlines (fields, switches, focus rings, icons) use `goldDeep` (`#9D7A37`, `3.62:1`–`3.92:1`) or `muted` (`5.21:1`–`5.63:1`) to satisfy ≥ 3:1 contrast. Small gold-tinted text on light backgrounds uses `mushafHeaderText` / `mushafSurahHeading` / `heading` instead of `gold`.

### Dark Theme Pairs

| Foreground | Background | Ratio | Requirement | Status |
|---|---|---|---|---|
| `ink` (`#E4ECE6`) | `paper` (`#0E1915`) | **14.92:1** | ≥ 4.5:1 text | Pass |
| `ink` (`#E4ECE6`) | `surface` (`#15241E`) | **13.38:1** | ≥ 4.5:1 text | Pass |
| `ink` (`#E4ECE6`) | `surfaceAlt` (`#1B2D25`) | **12.04:1** | ≥ 4.5:1 text | Pass |
| `heading` (`#EDF2EB`) | `paper` (`#0E1915`) | **15.83:1** | ≥ 4.5:1 text | Pass |
| `heading` (`#EDF2EB`) | `surface` (`#15241E`) | **14.20:1** | ≥ 4.5:1 text | Pass |
| `muted` (`#9EB0A5`) | `paper` (`#0E1915`) | **7.88:1** | ≥ 4.5:1 text | Pass |
| `muted` (`#9EB0A5`) | `surface` (`#15241E`) | **7.07:1** | ≥ 4.5:1 text | Pass |
| `muted` (`#9EB0A5`) | `surfaceAlt` (`#1B2D25`) | **6.36:1** | ≥ 4.5:1 text | Pass |
| `goldDeep` (`#DFC080`) | `paper` (`#0E1915`) | **10.26:1** | ≥ 4.5:1 text | Pass |
| `goldDeep` (`#DFC080`) | `surface` (`#15241E`) | **9.20:1** | ≥ 4.5:1 text | Pass |
| `gold` (`#C6A15B`) | `paper` (`#0E1915`) | **7.40:1** | ≥ 4.5:1 text & icons | Pass |
| `gold` (`#C6A15B`) | `surface` (`#15241E`) | **6.64:1** | ≥ 4.5:1 text & icons | Pass |
| `mushafText` (`#EDE6D4`) | `mushafPageTop` (`#17231D`) | **13.03:1** | ≥ 4.5:1 text | Pass |
| `mushafText` (`#EDE6D4`) | `mushafPageBottom` (`#14201A`) | **13.48:1** | ≥ 4.5:1 text | Pass |
| `mushafSurahHeading` (`#ECD9AC`) | `mushafPageTop` (`#17231D`) | **11.65:1** | ≥ 4.5:1 text | Pass |
| `success` (`#6EE7A8`) | `surface` (`#15241E`) | **10.48:1** | ≥ 4.5:1 text | Pass |
| `warning` (`#F7C36A`) | `surface` (`#15241E`) | **9.95:1** | ≥ 4.5:1 text | Pass |
| `error` (`#F29B91`) | `surface` (`#15241E`) | **7.58:1** | ≥ 4.5:1 text | Pass |

---

## 3. Typography (`lib/core/theme/ward_typography.dart`)

- **UI Font:** `Cairo` (`400` Regular, `600` SemiBold, `700` Bold, `800` ExtraBold) — bundled locally in `assets/fonts/`.
- **Quran & Mushaf Font:** `Amiri` (`400` Regular, `700` Bold) — bundled locally in `assets/fonts/`.
- **Line Height:** Arabic body styles default to `1.8` line height; Quran / Mushaf styles use `2.2`–`2.55` for diacritic clarity.
- **Text Scaling:** System `textScaleFactor` / `MediaQuery.textScaler` is respected from `0.8` to `2.0` across all UI screens. Quran text size (`20`–`42`, default `29`) and Mushaf text size (`19`–`38`, default `27`) scale independently via persisted user settings.

---

## 4. Spacing, Shape & Elevation (`lib/core/theme/ward_tokens.dart`)

- **Spacing (`AppSpacing`):** `4`, `8`, `12`, `16`, `24`, `32`, `48` only (`xs`, `sm`, `md`, `lg`, `xl`, `xxl`, `xxxl`).
- **Radius (`AppRadius`):** `small = 10`, `medium = 16`, `large = 22` (`--radius: 22px`), `pill = 999`.
- **Shadows (`AppShadows`):**
  - `sm`: blur `16`, offset `(0, 4)`, opacity `0.06` light / `0.24` dark
  - `medium`: blur `48`, offset `(0, 18)`, opacity `0.09` light / `0.32` dark
  - `large`: blur `64`, offset `(0, 24)`, opacity `0.24` light / `0.36` dark

---

## 5. RTL & Locale Rules

- `Locale('ar')` and `Directionality(textDirection: TextDirection.rtl)` enforced app-wide.
- Use `EdgeInsetsDirectional`, `AlignmentDirectional`, `PositionedDirectional`, and `BorderRadiusDirectional` exclusively (never left/right).
- Directional icons (back, forward, chevrons, previous/next) mirror in RTL; media play/pause and the Qibla compass never mirror.
- Use `arNum(...)` (`lib/core/utils/arabic_numbers.dart`) to convert digits to Arabic-Indic (`٠١٢٣٤٥٦٧٨٩`) everywhere the reference web app does.

---

## 6. Responsive Breakpoints & Layout Rules (`lib/core/responsive/`)

Window size classes are derived from `LayoutBuilder` / `MediaQuery.sizeOf` width in logical pixels (never platform checks):

| Class | Width (dp) | Page Padding | Primary Navigation | Card Grid Columns |
|---|---|---|---|---|
| `WindowSize.compact` | `< 600` | `16` | Bottom `NavigationBar` | `1` column |
| `WindowSize.medium` | `600` – `839` | `24` | `NavigationRail` (collapsed) | `2` columns |
| `WindowSize.expanded` | `>= 840` | `32` | `NavigationRail` (extended) | `3` columns |

- **Max widths:** Reading content `720 dp`, dashboards `1100 dp`, modal dialogs/side sheets `560 dp`.
- **Floating mini-player:** Anchored above `NavigationBar` on `compact`; placed inside the main content region on `medium` and `expanded`.
- **Adaptive sheets (`adaptive_sheet.dart`):** Modal bottom sheet on `compact`; centered dialog / side sheet (`maxWidth: 560`) on `medium` and `expanded`.
- **Master-detail & spreads:** Quran reader shows side-by-side Surah list + reader on `expanded`, stacked navigation on `compact`/`medium`. Mushaf shows 1 centered page by default and a 2-page spread on `expanded` landscape.
- **No-overflow & accessibility:** Minimum `48 × 48 dp` interactive touch targets, Arabic `Semantics` labels on icon-only buttons, zero fixed heights on text containers, unconstrained wrapping / scrollable bodies, and keyboard-safe `viewInsets` scrolling.
