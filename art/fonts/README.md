# Fonts

| File | Family | Licence | Source |
|---|---|---|---|
| PixelifySans.ttf | Pixelify Sans (variable wght) | SIL OFL 1.1 (`OFL_PixelifySans.txt`) | github.com/google/fonts `ofl/pixelifysans` |
| Silkscreen-Regular.ttf / -Bold.ttf | Silkscreen | SIL OFL 1.1 (`OFL_Silkscreen.txt`) | github.com/google/fonts `ofl/silkscreen` |
| NotoSans.ttf | Noto Sans (variable wdth, wght) | SIL OFL 1.1 (`OFL_NotoSans.txt`) | github.com/google/fonts `ofl/notosans` |

Glyph coverage (checked with fontTools, see docs/PHASE_2_IMPLEMENTATION_REPORT.md):
Pixelify Sans lacks 96 Vietnamese glyphs (ơ ư ả ạ ằ…), Silkscreen lacks 110 Vietnamese + 6 Turkish.
Noto Sans covers all. The UI therefore switches whole roles to Noto Sans for `vi`
(no per-glyph mixing inside a word); pixel fonts keep Noto Sans as a fallback for other locales.
