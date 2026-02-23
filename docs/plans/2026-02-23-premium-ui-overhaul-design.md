# Mac Cleaner Pro - Premium UI Overhaul Design

**Date**: 2026-02-23
**Status**: Approved
**Approach**: Full Premium Overhaul (Approach 1)

## Summary

Transform Mac Cleaner Pro from a functional utility into a premium, polished product rivaling CleanMyMac X. Custom SwiftUI-drawn graphics replace all SF Symbol icons. Smart recommendations and scan history tracking add intelligence. Responsive layout adapts to all window sizes.

## 1. Custom SwiftUI Graphics System

### 1.1 Category Icons (8 custom views)

Each category gets a dedicated SwiftUI `View` built with `Path`, `Shape`, and gradients:

| Category     | Design                                              | Gradient       |
|-------------|------------------------------------------------------|----------------|
| Caches      | Stacked layers/plates with depth shadows             | Blue-Cyan      |
| Downloads   | Arrow on cloud with motion lines                     | Green           |
| Trash       | Stylized trash can, lid ajar, items peeking          | Gray-Red        |
| Large Files | Document with magnifying glass, "GB" label           | Orange          |
| Duplicates  | Two overlapping documents with "=" symbol            | Purple          |
| Unused Apps | App grid with clock/cobweb overlay                   | Warm Gray       |
| Mail        | Open envelope, attachment floating above              | Blue-Indigo     |
| Browser     | Globe with data stream particles                     | Teal            |

**Behavior**: Icons pulse/glow when their category is actively scanning. Scale: 20pt-60pt depending on context.

### 1.2 Dashboard Hero Graphic

- Stylized MacBook outline (SwiftUI paths)
- Animated particles floating upward (freed space metaphor)
- Shield/sparkle icon for "clean" state
- State transitions: cluttered (pre-scan) -> scanning (progress ring) -> clean (sparkle burst)

### 1.3 Design System (`DesignSystem` struct)

Centralized design tokens:
- **Colors**: Named gradients per category, background tints, semantic colors
- **Typography**: `.heroNumber` (72pt heavy), `.sectionTitle` (20pt bold), `.bodyText` (14pt), `.caption` (11pt)
- **Spacing**: 4/8/12/16/24/32/48 scale
- **Corner Radii**: `small: 6`, `medium: 12`, `large: 16`, `xl: 20`
- **Shadows**: Light/dark mode presets with category-tinted variants

### 1.4 App Logo

Custom SwiftUI-drawn shield/broom icon for sidebar header, replacing the current gradient circle.

## 2. Dashboard Redesign

### 2.1 Hero Section (redesigned)

- Custom MacBook illustration centered
- Animated counting effect on cleanable size number
- Scan state machine: Idle -> Scanning (progress ring around Mac) -> Complete (sparkle burst)
- Premium gradient action buttons with hover effects

### 2.2 Smart Recommendations Bar (NEW)

Horizontal scrolling cards appearing after scan:
- Icon + message + action button per card
- Examples: "2.1 GB of old downloads (30+ days)" -> "Review"
- Colored left border matching category
- Glass-morphism card background
- Max 3 cards, sorted by size impact
- Animated slide-in on scan complete

### 2.3 Scan History Widget (NEW)

Compact card with cleaning trends:
- Mini bar chart: last 7 cleanings (date + size)
- "Total recovered: X GB this month" summary
- Data model: `CleaningRecord` stored in UserDefaults

### 2.4 Category Grid (redesigned)

- Custom SwiftUI icons replace SF Symbols
- Scan progress indicator (thin line at bottom of each card)
- Hover state: card lifts with shadow, icon animates
- Item count badge when results available

## 3. Sidebar Improvements

- Custom logo at top
- Category rows: custom icon + name + size badge (pill, color-coded)
- Active category: animated gradient highlight bar (left edge)
- Scan progress: thin animated line per category during scan
- Bottom: version + settings gear with hover

## 4. ScanResultsView Improvements

- Large custom animated icon in category header
- Alternating row backgrounds for readability
- Visual file size hierarchy: green (<100MB), orange (<1GB), red (>1GB)
- "Show in Finder" -> icon-only with tooltip
- Glass-morphism sticky action bar + animated count
- Safety warning banner (yellow) for system-critical items
- Smooth list selection animations

## 5. Responsiveness

- Min window: 800x500
- Sidebar: collapses to icon-only below 900px width
- Dashboard grid: 4 -> 3 -> 2 columns based on width
- Hero: scales proportionally
- Text: truncates with ellipsis
- Cards: reflow in adaptive grid

## 6. Performance Requirements

- `LazyVStack` with stable `id` for smooth scrolling
- `@StateObject` lifecycle (no unnecessary redraws)
- `task {}` for async loading
- Debounced selection updates (bulk select/deselect)
- `Canvas` for complex graphics (GPU-accelerated)
- Animation frame rate management

## 7. Data Models (NEW)

### CleaningRecord
```
- id: UUID
- date: Date
- totalCleaned: Int64
- categoryCounts: [CleanerCategory: Int64]
```

### Recommendation
```
- id: UUID
- category: CleanerCategory
- message: String
- actionLabel: String
- impactSize: Int64
```

## 8. File Structure (NEW files)

```
MacCleaner/
  Graphics/
    CategoryIcons/
      CacheIcon.swift
      DownloadsIcon.swift
      TrashIcon.swift
      LargeFilesIcon.swift
      DuplicatesIcon.swift
      UnusedAppsIcon.swift
      MailIcon.swift
      BrowserIcon.swift
    HeroIllustration.swift
    AppLogo.swift
    ConfettiView.swift (moved from SuccessView)
  Theme/
    DesignSystem.swift
  Models/
    CleaningRecord.swift
    Recommendation.swift
  Services/
    CleaningHistoryService.swift
    RecommendationEngine.swift
  Views/ (existing, modified)
    MainView.swift
    DashboardView.swift
    ScanResultsView.swift
    SettingsView.swift
    SuccessView.swift
  ViewModels/ (existing, modified)
    CleanerViewModel.swift
```
