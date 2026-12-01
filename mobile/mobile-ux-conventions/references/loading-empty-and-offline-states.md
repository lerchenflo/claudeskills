### 6. Loading, empty and offline states
**Response-time limits:** under 0.1 s feels instant and needs no indicator; 0.1-1 s normally needs no special feedback; 2-10 s use a spinner or progress; longer use a percent-done indicator. *(NN/g response-times)*

**Skeleton screens for full-page loads under ~10 s** where the layout is known; spinners for small, local waits. *(NN/g skeleton-screens)*

**Show something as soon as possible** instead of a blank screen. *(HIG loading)*

**Empty sections explain why they are empty.** *(HIG tab bars)*

**Offline / errors:** show cached or placeholder data plus a non-intrusive label that describes the problem, rather than an alert. *(HIG alerts)*

