### 8. Typography
**Use the platform type scale** - M3's 15 type styles, iOS built-in text styles - instead of ad-hoc sizes. *(M3 typography, HIG typography)*

**Body sizes:** M3 body 16 / 14 / 12 sp (large / medium / small). iOS default body 17 pt, minimum 11 pt. *(M3 typography, HIG typography)*

**Avoid light weights** (Ultralight, Thin, Light) for UI text. *(HIG typography)*

**Hierarchy through weight, size and color** together. *(HIG typography)*

**Line length about 40-60 characters** (up to ~120 on large screens); body line height about 1.5x. *(M3 applying type)*

**Text must scale to 200 %.** Support Dynamic Type / Android font scaling (Android 14 scales nonlinearly up to 200 %). At large sizes stack horizontally adjacent views vertically, let rows grow, and minimize truncation. Never use sp for padding or fixed heights. *(WCAG 1.4.4 AA, HIG accessibility, HIG layout, Android 14 features)*

**Content must survive increased text spacing:** line height 1.5x, paragraph spacing 2x, letter spacing 0.12x. *(WCAG 1.4.12 AA)*

**Capitalization differs per platform.** M3: sentence case everywhere, no title case. HIG: alert buttons use title-style capitalization; generally pick a style per element type and apply it consistently. *(M3 content style guide, HIG alerts, HIG writing)*

