# Fonts

| File | Family | Licence | Source |
|---|---|---|---|
| PixelifySans.ttf | Pixelify Sans (variable wght) | SIL OFL 1.1 (`OFL_PixelifySans.txt`) | github.com/google/fonts `ofl/pixelifysans` |
| Silkscreen-Regular.ttf / -Bold.ttf | Silkscreen | SIL OFL 1.1 (`OFL_Silkscreen.txt`) | github.com/google/fonts `ofl/silkscreen` |
| PixelifySansLD-Bold.ttf | Pixelify Sans LD (static Bold, derived) | SIL OFL 1.1 (`OFL_PixelifySans.txt`; no Reserved Font Name, renamed family) | `tools/fonts/make_pixelify_ld.py`: Pixelify Sans at wght 700 with a flat-topped 5 (its 5 read as S; owner 2026-12-18). The UI "display" role uses it |
| NotoSans.ttf | Noto Sans (variable wdth, wght) | SIL OFL 1.1 (`OFL_NotoSans.txt`) | github.com/google/fonts `ofl/notosans` |

The notices are shown in the app (Settings → General → Licences, `ui/overlays/licences_screen.gd`); a new font needs its entry there.

Glyph coverage (checked with fontTools, see docs/PHASE_2_IMPLEMENTATION_REPORT.md):
Pixelify Sans lacks 96 Vietnamese glyphs (ơ ư ả ạ ằ…), Silkscreen lacks 110 Vietnamese + 6 Turkish.
Noto Sans covers all. The UI therefore switches whole roles to Noto Sans for `vi`
(no per-glyph mixing inside a word); pixel fonts keep Noto Sans as a fallback for other locales.
