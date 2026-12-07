# Localization Plan

Boards: **03 Typography & Localization**, **24 Language Picker** (picker, first-run modal, RTL Arabic, long-string stress test).

## Locales (16)

| Code | Native name | Script / font fallback | Direction | Ship |
|---|---|---|---|---|
| en | English | Pixelify Sans / Silkscreen / Noto Sans | LTR | Phase 1 content |
| vi | Tiếng Việt | Pixelify (Vietnamese) / Noto Sans | LTR | Phase 1 content |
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
Pixelify Sans / Silkscreen glyph coverage for every Latin locale, especially Vietnamese diacritics and Turkish İ/ı, **must be verified in Phase 2**. Fallback is Noto Sans.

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

## Pipeline (Phase 2)

Use gettext `.po` files in `res://i18n/`, a CSV import for translators, and a CI check for missing keys and over-budget strings.
