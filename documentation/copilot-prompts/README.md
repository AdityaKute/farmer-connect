# Farmer Connect — Flutter Copilot Prompts

34 focused prompts (FC-P00 to FC-P33) for migrating Farmer Connect to Flutter.

## Run order

| Phase | Prompts | Priority |
|---|---|---|
| 1. Foundation | FC-P00 → FC-P01 → FC-P02 → FC-P03 → FC-P04 | P0 |
| 2. Navigation | FC-P05 → FC-P06 → FC-P07 | P0 |
| 3. Farmer experience | FC-P10 → FC-P11 → FC-P13 → FC-P27 → FC-P28 → FC-P08 | P1 |
| 4. Farm AI | FC-P14 → FC-P15 → FC-P16 | P1→P2 |
| 5. ShetSahakari | FC-P20 → FC-P17 → FC-P19 → FC-P09 → FC-P18 | P1→P2 |
| 6. Polling | FC-P21 → FC-P22 | P1→P2 |
| 7. Fundraising | FC-P23 → FC-P24 | P1→P2 |
| 8. Admin | FC-P26 → FC-P25 | P1→P2 |
| 9. Optional charts | FC-P12 | P2 |
| 10. Hardening | FC-P29 → FC-P30 | P0/P1 |
| 11. Polish | FC-P31, FC-P32, FC-P33 | P3 |

Run FC-P29 (accessibility) and FC-P30 (performance) after EACH phase and at the end.

## How to use

1. Copy `.github/copilot-instructions.md` into your Flutter repo
2. Place this `documentation/` folder next to `mobile/` (the Flutter project)
3. Paste each prompt into GitHub Copilot Chat in order
4. After each prompt: run `flutter analyze` + `flutter test` before proceeding
