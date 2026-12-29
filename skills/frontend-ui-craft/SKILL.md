---
name: frontend-ui-craft
description: >-
  Craft polished, high-aesthetic, responsive, and accessible user interfaces for
  Web (HTML, modern CSS, Tailwind, JavaScript/TypeScript, React, Next.js, Vue)
  and Flutter. Activate whenever creating, redesigning, styling, or refining
  frontend pages, dashboards, components, forms, or mobile/desktop screens.
---

# Frontend & Flutter UI Craft

Follow this workflow whenever building or upgrading any user interface so the visual and interactive quality reaches production studio standards.

## 1. Establish Visual Direction & Tokens Before Layout

1. **Inspect Existing Design System:** Check the repo for CSS variables, `tailwind.config`, theme files, `DESIGN.md`, or Flutter `ThemeData`. Reuse and extend existing tokens rather than hardcoding magic hex values.
2. **Surface & Color Architecture:**
   - Build depth with 3 distinct surface tiers (`bg-canvas`, `bg-surface`, `bg-elevated`) separated by subtle hairlines (`1px` low-opacity border) rather than heavy drop shadows everywhere.
   - Pair 1 primary brand accent with semantic `success`, `warning`, `danger`, and `info` tokens (both foreground and soft tinted background variants).
   - Ensure WCAG AA contrast (`>= 4.5:1` for body text, `>= 3:1` for UI controls).
3. **Typography & Rhythm:**
   - Establish clear typographic contrast: crisp display/section headings (`tracking-tight`, `text-wrap: balance`), readable body copy (`15px–16px`, `1.5–1.6` line-height, `65ch` max measure), and muted metadata labels.
   - Enable `font-variant-numeric: tabular-nums` (`FontFeature.tabularFigures()` in Flutter) on KPIs, prices, timers, and data tables.
   - Lock all padding, gaps, and margins to a consistent `4px` / `8px` spatial scale.

## 2. Component & Interaction Completeness

Every screen or component must account for all real-world states:

- **Micro-interactions:** Smooth `150ms–220ms` cubic-bezier transitions on hover, focus-visible ring, active press (`scale(0.98)` or ink ripple), and state switches.
- **Data States:** Never assume happy-path static arrays only — implement:
  1. **Loading:** Shimmer skeletons or non-blocking inline spinners preserving layout height (zero CLS).
  2. **Empty:** Clear illustration/icon, concise explanation, and primary CTA button.
  3. **Error:** Specific human-readable message with a retry action (inline `:user-invalid` validation on forms only after interaction).
  4. **Overflow:** Long names, numbers, and translations handled via truncation (`text-overflow: ellipsis` / `TextOverflow.ellipsis`) and flex/grid wrapping (`min-width: 0` / `Expanded`).

## 3. Modern Web & Flutter Best Practices

- **Web Platform:** Prefer CSS Grid & Flexbox with `gap`, Container Queries (`@container`) for reusable cards, native `<dialog>` / Popover API where appropriate, `dvh` for mobile viewports, and `prefers-reduced-motion` media queries.
- **Flutter:** Use `const` widgets aggressively, `Sliver` lists / `ListView.builder` for scrollable collections, `LayoutBuilder` / `MediaQuery.sizeOf(context)` for adaptive breakpoints, `SafeArea`, and custom `ThemeExtension` tokens.

## 4. Visual & Functional Verification

1. Run the static analyzer / build (`npm run build` / `tsc` or `flutter analyze`).
2. When a dev server or preview is available, verify desktop (`1280px+`) and mobile (`375px`) viewports, keyboard focus order, and console cleanliness (zero runtime errors or missing assets).

## References

- [design-tokens.css](references/design-tokens.css) — light/dark CSS token starter (surfaces, text, accent, semantic states, spacing, motion, focus, reduced motion).
- [flutter_theme.dart](references/flutter_theme.dart) — Material 3 `ThemeData` with spacing/radius scales, semantic `ThemeExtension`, and tabular figures.
