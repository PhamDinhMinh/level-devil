# Localization Plan

Boards: **03 Typography & Localization**, **24 Language Picker** (picker, first-run modal, RTL Arabic, long-string stress test).

## Locales (16)

| Code | Native name | Script / font fallback | Direction | Ship |
|---|---|---|---|---|
| en | English | Pixelify Sans / Silkscreen / Noto Sans | LTR | Shipped in Phase 2 |
| vi | Tiếng Việt | **Noto Sans for all roles** (pixel fonts lack Vietnamese, see below) | LTR | Shipped in Phase 2 |
| es | Español | Pixel set | LTR | later |
| pt-BR | Português (Brasil) | Pixel set | LTR | later |
| fr | Français | Pixel set | LTR | later |
| de | Deutsch | Pixel set | LTR | later |
| ru | Русский | Noto Sans (Cyrillic) | LTR | later |
| ja | 日本語 | Noto Sans JP | LTR | later |
| ko | 한국어 | Noto Sans KR | LTR | later |
| zh-Hans | 简体中文 | Noto Sans SC | LTR | later |
| zh-Hant | 繁體中文 | Noto Sans TC | LTR | later |
| id | Bahasa Indonesia | Pixel set | LTR | later |
| hi | हिन्दी | Noto Sans Devanagari | LTR | later |
| ar | العربية | Noto Sans Arabic | **RTL** | later |
| th | ไทย | Noto Sans Thai | LTR | later |
| tr | Türkçe | Pixel set | LTR | later |

Release builds list only locales flagged `shipped: true` in `res://i18n/locales.json`. Dev builds show "SOON" badges.
**Phase 2 font finding:** Pixelify Sans lacks 96 Vietnamese glyphs; Silkscreen lacks 110 Vietnamese and 6 Turkish glyphs (İ ı Ş ş Ğ ğ). Mixing fonts per glyph inside a word looks broken, so a locale either uses the pixel fonts for everything or switches every role (display, pixel, body) to Noto Sans. This is the `pixel_fonts` flag in `locales.json`: true for en, es, pt-BR, fr, de, id; false for vi, tr and the non-Latin scripts. Language buttons draw each native name in its own locale's font. Test: `fonts_cover_shipped_strings` checks every character of every shipped string against the fonts in use.

## Device language

- "Use device language" (default ON) resolves `OS.get_locale()` to the closest supported locale.
- If unsupported, the first-run modal picker is shown (2 × 8 grid, no scrolling at 844 × 390).
- Selection applies instantly via `TranslationServer.set_locale()`.

## Keys

- Format: `domain.screen.item`, for example `menu.play`, `settings.audio.music_volume`, `dialog.reset_progress.title`, `result.level_clear`, `world.w01.name`, `world.locked.hint`, `coming_soon.title`.
- In Pencil, text nodes carry their key in the layer name, for example `Title (pause.title)`, and setting rows show their key in mono.
- Plurals use `tr_n()`. Numbers and level IDs are formatted per locale but stay LTR.
- The game name is **not** a translation key. It comes from `res://config/app_info.tres` (`app_name`).

## Text expansion

- Budget = English length × 1.4.
- Labels wrap to 2 lines with a minimum of 13 pt. Buttons grow to 320 pt, then wrap. Use ellipsis only for user data.
- A pseudo-locale `[!!! Ŀöñĝ !!!]` runs in CI. Stress samples (DE / RU / PT-BR) are on board 24.

## RTL (Arabic)

- Set `Control.layout_direction = RTL` on the UI root. The rail moves right, back arrows flip, text is right-aligned and toggles mirror.
- Numbers, level IDs and gameplay are **not** mirrored.

## Pipeline (as implemented in Phase 2)

- String tables are JSON (`res://i18n/<code>.json`, 74 keys) loaded by the `Locale` autoload into `Translation` objects registered with `TranslationServer`. `tr()` and auto-translated Labels work as usual.
- `res://i18n/locales.json` lists all 16 locales with `native`, `rtl`, `pixel_fonts`, `font` and `shipped`. Only locales with `shipped: true` **and** a strings file are offered (`Locale.available` = en, vi).
- "Use device language" resolves `OS.get_locale()` (exact match, then language match, then en).
- Tests check: identical key sets in en/vi, matching `%` placeholders, live switching, full font coverage.
- Later: CSV/PO import for translators, pseudo-locale and over-budget checks in CI.

## Phase 3 additions

- **153 keys** per locale. New domains: `menu.*`, `dialog.quit.*`, `world.number`, `world.wNN.name` (10 world names), `worlds.*`, `map.*`, `card.*`, `result.map`, `language.*`, `settings.tab.*`, `settings.section.*`, `settings.reset_settings.*`, `world_complete.*`. `pause.exit` is now "EXIT TO MAP" / "VỀ BẢN ĐỒ".
- **Language picker** (`ui/overlays/language_picker.gd`): one button per locale in `Locale.available`, drawn in that locale's own font, plus Skip. On first run, when the device language is not supported, it opens once and records the answer in the internal setting `meta/language_picked` (kept by Reset Settings).
- **Live switching on every screen:** Main Menu, World Overview, Adventure Map HUD and Level Card, and Settings rebuild their text on `Locale.locale_changed` through method callables, so a freed screen never reacts.
- Tests: `test_16::test_phase3_keys_translated_with_diacritics` (sample Phase 3 keys and all 10 world names present in VI, diacritics kept), `test_main_menu_live_locale_and_no_hardcoded_text`, `test_15::test_locale_switch_rebuilds_hud_live`, plus the existing key-set, placeholder and font-coverage checks.
