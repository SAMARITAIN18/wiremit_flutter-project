# Palette contrast spot-check

Ratios below were calculated from the sRGB token values using the WCAG relative-luminance formula. A ratio of 4.5:1 is the minimum for normal text; 3:1 is the minimum for large text and meaningful non-text UI graphics.

| Foreground | Background | Contrast | Result for normal text |
|---|---|---:|---|
| `#17211B` light text | `#F5F7F5` light background | 15.0:1 | Pass |
| `#59665E` muted light text | `#F5F7F5` light background | 5.59:1 | Pass |
| `#0E6337` light primary/success | `#F5F7F5` light background | 6.82:1 | Pass |
| `#9A6500` warning | `#F5F7F5` light background | 4.61:1 | Pass |
| `#B3261E` error | `#F5F7F5` light background | 6.07:1 | Pass |
| `#F2F6F3` dark text | `#1B2620` dark surface | 14.3:1 | Pass |
| `#B3C0B7` muted dark text | `#1B2620` dark surface | 8.28:1 | Pass |
| `#62D694` dark primary | `#1B2620` dark surface | 8.60:1 | Pass |

This is a token-pair spot-check, not a complete WCAG certification. Translucent status-chip backgrounds, disabled states, focus indicators, borders, imagery and every component composition still need automated/manual review in both themes. Re-run the audit if any token changes.
