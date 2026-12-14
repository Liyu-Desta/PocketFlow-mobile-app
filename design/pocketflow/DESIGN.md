---
name: PocketFlow
colors:
  surface: '#f9f9ff'
  surface-dim: '#cfdaf2'
  surface-bright: '#f9f9ff'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#f0f3ff'
  surface-container: '#e7eeff'
  surface-container-high: '#dee8ff'
  surface-container-highest: '#d8e3fb'
  on-surface: '#111c2d'
  on-surface-variant: '#464555'
  inverse-surface: '#263143'
  inverse-on-surface: '#ecf1ff'
  outline: '#777587'
  outline-variant: '#c7c4d8'
  surface-tint: '#4d44e3'
  primary: '#3525cd'
  on-primary: '#ffffff'
  primary-container: '#4f46e5'
  on-primary-container: '#dad7ff'
  inverse-primary: '#c3c0ff'
  secondary: '#006c49'
  on-secondary: '#ffffff'
  secondary-container: '#6cf8bb'
  on-secondary-container: '#00714d'
  tertiary: '#7b3300'
  on-tertiary: '#ffffff'
  tertiary-container: '#a04500'
  on-tertiary-container: '#ffd2bd'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#e2dfff'
  primary-fixed-dim: '#c3c0ff'
  on-primary-fixed: '#0f0069'
  on-primary-fixed-variant: '#3323cc'
  secondary-fixed: '#6ffbbe'
  secondary-fixed-dim: '#4edea3'
  on-secondary-fixed: '#002113'
  on-secondary-fixed-variant: '#005236'
  tertiary-fixed: '#ffdbca'
  tertiary-fixed-dim: '#ffb690'
  on-tertiary-fixed: '#341100'
  on-tertiary-fixed-variant: '#783200'
  background: '#f9f9ff'
  on-background: '#111c2d'
  surface-variant: '#d8e3fb'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 57px
    fontWeight: '700'
    lineHeight: 64px
    letterSpacing: -0.02em
  headline-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 40px
    letterSpacing: -0.01em
  headline-lg-mobile:
    fontFamily: Inter
    fontSize: 28px
    fontWeight: '600'
    lineHeight: 36px
  title-lg:
    fontFamily: Inter
    fontSize: 22px
    fontWeight: '500'
    lineHeight: 28px
  body-lg:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '400'
    lineHeight: 24px
  body-md:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 20px
  label-lg:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 16px
    letterSpacing: 0.1px
  label-md:
    fontFamily: Inter
    fontSize: 11px
    fontWeight: '500'
    lineHeight: 16px
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  base: 4px
  xs: 4px
  sm: 8px
  md: 16px
  lg: 24px
  xl: 32px
  container-padding: 20px
  gutter: 16px
---

## Brand & Style
The design system for this product is rooted in **Corporate Modernism** with a focus on high-end financial utility. It targets individuals seeking a disciplined yet effortless approach to wealth management. The UI must evoke a sense of calm, precision, and institutional trust.

The aesthetic leverages high whitespace, refined elevation, and a systematic approach to density. It adheres to the core principles of Material 3—dynamic color, expressive motion, and adaptive layout—while introducing a "Premium Layer" through softer shadows and more generous padding than standard enterprise applications.

## Colors
The palette is engineered for financial clarity. The neutral foundation uses **Deep Navy/Charcoal** (`#1E293B`) to provide a grounded, professional environment. 

- **Primary (Indigo):** Used for brand expression, active states, and overall balance.
- **Income (Emerald):** A high-confidence green used exclusively for positive cash flow and growth.
- **Expense (Coral/Orange):** A vibrant, high-visibility orange used for debits and spending alerts.
- **Neutral:** A scale of cool greys ensures legibility and provides a clean canvas for data-heavy views.

In Dark Mode, surface levels are distinguished by subtle lightening of the charcoal base rather than pure black, maintaining a premium "ink" feel.

## Typography
This design system utilizes **Inter** for its exceptional legibility in data-dense environments. 

- **Numerical Data:** For transaction amounts and balances, use `Medium` or `SemiBold` weights to ensure immediate recognition.
- **Hierarchy:** Display styles are reserved for account totals. Headlines use tighter letter spacing to maintain a modern, "tight" editorial feel.
- **Accessibility:** Line heights are set generously to avoid visual clutter in transaction lists.

## Layout & Spacing
The system follows an **8px grid** rhythm for consistent alignment. 

- **Mobile:** Uses a 4-column fluid grid with 20px outside margins. 
- **Desktop:** Transitions to a 12-column fixed grid (max-width 1280px) to prevent data spanning too wide.
- **Vertical Spacing:** Use `lg` (24px) spacing between distinct card sections to maintain a "high whitespace" atmosphere. 
- **Touch Targets:** Minimum touch target size is 48x48px, regardless of the visual size of the icon or label.

## Elevation & Depth
Depth is communicated through **Tonal Layering** and **Ambient Shadows**. 

1. **Level 0 (Background):** Flat, the primary surface color.
2. **Level 1 (Cards/Sheet):** A very soft, diffused shadow (`0px 4px 20px rgba(0,0,0,0.05)`) with a 1px subtle border in light mode.
3. **Level 2 (Dropdowns/FAB):** A more pronounced shadow to indicate interactivity and floating state.

In Dark Mode, elevation is depicted primarily through surface tint overlays (adding a 5-12% primary color opacity to the surface) rather than heavy shadows, ensuring the UI feels "glowing" and modern rather than muddy.

## Shapes
The shape language is approachable and soft. 

- **Cards:** Defined by a signature **20px corner radius**, creating a friendly, container-first layout.
- **Interactive Elements:** Buttons and Input fields use a slightly tighter **12px radius** to differentiate them from the structural card containers.
- **FAB:** Uses the Material 3 standard squared-circle (16px) to maintain a distinct "action" profile.

## Components

### Buttons & Navigation
- **Primary FAB:** Located at the bottom right. Use a large icon + optional label (Extended FAB). Background should always be the Primary Indigo or the Balance Indigo.
- **Segmented Buttons:** Used for toggling timeframes (Day/Week/Month). These should be flat with a subtle background fill on the active segment.
- **Bottom Navigation:** Fixed at the bottom. Icons use a "Pill" container for active states, following M3 spec.

### Data Display
- **Progress Bars:** Use a thick (8px) height with fully rounded caps. Background track should be low-contrast (10% opacity of the fill color).
- **Cards:** Every major dashboard module (Recent Transactions, Net Worth, Budget) must be wrapped in a 20px rounded card. Cards should have `md` (16px) internal padding.

### Inputs & Selection
- **Input Fields:** Outlined style with a 1px border. On focus, the border thickens to 2px and uses the Primary color.
- **Chips:** Used for categories (e.g., "Food", "Rent"). They should be removable and use a `sm` (8px) radius.

### Financial Indicators
- **Transaction List:** Every item should feature a leading icon with a circular background tint matching the category color, and a trailing amount using the Income or Expense color.