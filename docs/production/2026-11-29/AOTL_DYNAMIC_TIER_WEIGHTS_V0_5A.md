# AOTL dynamic tier weighting v0.5a
Owner direction: item level controls eligibility AND probability. Higher ilvl improves expected tier; at 70, T5–7 most common collectively, T8–10 more common collectively than T1–4. Normal/magic/rare only; unique/set bypass ordinary random modifiers. Proposed tuning, not final balance.

Tier order T1 through T10. Endgame weights: 1, 2, 4, 7, 19, 23, 19, 12, 8, 5. For each eligible tier t (1–10), weight = endgame_weight[t] × exp(-0.045 × (70 - ilvl) × (10 - t)). Ineligible tiers have zero weight. Normalize per selected family; family-specific gates authoritative. Select family first, then tier, then value. This avoids increasing family weight as more tiers unlock. Never reroll existing saved stats. Example gates inherited from v0.5. The 0.045 parameter is provisional.

## Example probabilities (percent)
| ilvl | T1 | T2 | T3 | T4 | T5 | T6 | T7 | T8 | T9 | T10 |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 100.00 |
| 10 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 9.71 | 90.29 |
| 20 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 2.23 | 14.11 | 83.66 |
| 30 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 1.27 | 4.87 | 19.63 | 74.23 |
| 40 | 0.00 | 0.00 | 0.00 | 0.00 | 0.00 | 1.25 | 3.98 | 9.70 | 24.94 | 60.13 |
| 50 | 0.00 | 0.00 | 0.00 | 0.26 | 1.70 | 5.07 | 10.31 | 16.02 | 26.26 | 40.37 |
| 60 | 0.00 | 0.00 | 0.65 | 1.79 | 7.60 | 14.43 | 18.69 | 18.51 | 19.36 | 18.97 |
| 70 | 1.00 | 2.00 | 4.00 | 7.00 | 19.00 | 23.00 | 19.00 | 12.00 | 8.00 | 5.00 |

At ilvl70: T5–7 61%, T8–10 25%, T1–4 14%, T1 1%. All 70 item levels checked for normalized probability, locked tier exclusion and nonincreasing expected numerical tier. Earlier anchor interpolation rejected by monotonicity test; exponential weighting replaces it. Actual family migration and runtime NOT RUN. No paid credits.
