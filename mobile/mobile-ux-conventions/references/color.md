### 7. Color
**Use semantic color roles, never hard-coded values.** M3 color roles (primary, surface, error, ...); HIG: "Avoid using hard-coded color values or colors that don't adapt." Dark mode, contrast modes and rebranding then happen in one place. *(M3 color roles, HIG dark mode)*

**Pair every container color with its "on" color** for text and icons on top of it (onPrimary on primary, onSurface on surface). *(M3 color roles)*

**Keep accent color scarce.** A 60-30-10 split (60 % dominant neutral, 30 % secondary, 10 % accent reserved for the primary call to action) is a useful guide. *(NN/g color-enhance-design)*

**One prominent (filled) button per screen.** M3: "Each screen should contain a single prominent button". HIG: keep prominent buttons to one or two per view. *(M3 buttons, HIG buttons)*

**One color, one meaning.** Don't use the same color to mean different things; M3 reserves the error role for urgency. Remember that color meanings vary by culture. *(HIG color, M3 color roles)*

**Contrast minimums:** text at least 4.5:1; large text (at least 18 pt, or 14 pt bold) at least 3:1; icons, field borders and other meaningful non-text UI at least 3:1. Disabled controls are exempt. Check contrast in both light and dark appearance; aim for 7:1 for small text in custom colors. *(WCAG 1.4.3 AA, 1.4.11 AA; HIG accessibility)*

**Never convey information by color alone** - add text, an icon or a shape. *(WCAG 1.4.1 A, HIG accessibility)*

**Support increased-contrast settings** (iOS Increase Contrast). *(HIG accessibility)*

**Dark theme:** use dark grey surfaces rather than pure black (M3 baseline #121212 historically; M3 now uses tone-based surface roles). Elevated surfaces are lighter than the base background. Use less saturated, lighter accent tones (around tone 200) on dark backgrounds. *(M3 dark-theme blog, M3 color roles, HIG dark mode)*

**Follow the system appearance;** avoid an app-specific light/dark setting. *(HIG dark mode)*

**Disabled state:** content at 38 % opacity, filled container at 10 %. *(M3 Compose FilledButtonTokens)*

