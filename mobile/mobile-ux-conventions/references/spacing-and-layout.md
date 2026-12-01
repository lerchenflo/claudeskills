### 9. Spacing and layout
**8 dp grid for components, 4 dp for type and icons.** *(M3 grids and spacing)*

**Margins:** 16 dp on compact windows (<600 dp), 24 dp on medium (600-839 dp). Window size classes: compact <600, medium 600-839, expanded 840-1199, large 1200-1599, extra-large 1600+ dp. *(M3 applying layout, Android window size classes)*

**Align elements to make them easier to scan.** *(HIG layout)*

**Don't hide inputs behind the keyboard** - move them up while it is shown. *(Android layout basics)*

**Adapt to size classes** instead of stretching phone layouts across tablets, foldables and landscape. Use readable-width content on wide screens. *(HIG layout, Android window size classes)*

**Don't lock orientation** unless essential to the function. *(WCAG 1.3.4 AA)*

**Android edge-to-edge** is enforced when targeting SDK 35; predictive back animations are on by default when targeting SDK 36 - draw behind system bars and handle insets. *(Android 15/16 behavior changes)*

