# Zengravity Design System — macOS Desktop Edition

> **LOGIC:** When building a specific page/view, first check `design-system/zengravity/pages/[view-name].md`.  
> If that file exists, its rules **override** this Master file.  
> If not, strictly follow the rules below.

---

**Project:** Zengravity (Desktop Edition)  
**Product Type:** Offline-First Collaborative Travel Manager  
**Industry:** Travel & Fintech (Expense Splitting)  
**Target Audience:** Digital Nomads & Power Travelers on MacBook Air/Pro  
**Generated:** 2026-01-29  
**Tech Stack:** SwiftUI + The Composable Architecture (TCA) + AppKit Integrations  

---

## Design Philosophy

### The "Native Mac Utility" Vibe

Zengravity embodies the essence of professional macOS applications:

| Principle | Description |
|-----------|-------------|
| **High Information Density** | Maximize data on screen without overwhelming the user |
| **Keyboard-Centric** | Every action accessible via keyboard shortcuts |
| **Vibrant Materials** | Leverage macOS vibrancy for depth and context |
| **Master-Detail Layouts** | Sidebar navigation with detail panes |
| **Offline-First Visibility** | Clear sync state indicators at all times |

---

## Color Palette

### System-Aware Colors

Zengravity follows **macOS dynamic colors** that automatically adapt to Light/Dark mode and user accent color preferences.

#### Primary: Expedition Indigo

| Role | Light Mode | Dark Mode | SwiftUI |
|------|------------|-----------|---------|
| **Primary** | `#4F46E5` | `#818CF8` | `Color.accentColor` or custom |
| **Primary Hover** | `#4338CA` | `#A5B4FC` | `.opacity(0.8)` |

```swift
// SwiftUI Color Definition
extension Color {
    static let expeditionPrimary = Color("ExpeditionPrimary") // Asset Catalog
    
    // Fallback programmatic definition
    static let expeditionIndigo = Color(
        light: Color(hex: "#4F46E5"),
        dark: Color(hex: "#818CF8")
    )
}
```

#### Semantic: Sync State Colors (Critical for Offline-First)

| State | Light Mode | Dark Mode | Usage |
|-------|------------|-----------|-------|
| **Synced** | `#059669` (Emerald 600) | `#34D399` (Emerald 400) | Item fully synchronized |
| **Pending** | `#D97706` (Amber 600) | `#FBBF24` (Amber 400) | Changes queued for sync |
| **Conflict** | `#DC2626` (Red 600) | `#F87171` (Red 400) | Requires manual resolution |
| **Offline** | `#6B7280` (Gray 500) | `#9CA3AF` (Gray 400) | No network connection |

```swift
enum SyncState {
    case synced, pending, conflict, offline
    
    var color: Color {
        switch self {
        case .synced:   return .syncedGreen
        case .pending:  return .pendingAmber
        case .conflict: return .conflictRed
        case .offline:  return .offlineGray
        }
    }
    
    var symbol: String {
        switch self {
        case .synced:   return "checkmark.circle.fill"
        case .pending:  return "arrow.triangle.2.circlepath"
        case .conflict: return "exclamationmark.triangle.fill"
        case .offline:  return "wifi.slash"
        }
    }
}
```

#### Semantic: Financial Colors

| Role | Light Mode | Dark Mode | Usage |
|------|------------|-----------|-------|
| **Owed (Positive)** | `#059669` | `#34D399` | Money coming to you |
| **Owing (Negative)** | `#DC2626` | `#F87171` | Money you owe |
| **Neutral** | `#6B7280` | `#9CA3AF` | Settled/Zero balance |

#### Background Layers

| Layer | Light Mode | Dark Mode | Usage |
|-------|------------|-----------|-------|
| **Window** | `.windowBackground` | `.windowBackground` | Main window chrome |
| **Content** | `#FFFFFF` | `#1C1C1E` | Primary content areas |
| **Elevated** | `#F9FAFB` | `#2C2C2E` | Cards, popovers |
| **Sidebar** | `.ultraThinMaterial` | `.ultraThinMaterial` | Navigation sidebar |

---

## App Icon

### Squircle macOS Style

The Zengravity app icon follows Apple's macOS Big Sur+ design language:

| Element | Specification |
|---------|---------------|
| **Shape** | Squircle (continuous corner radius) |
| **Size** | 1024×1024px master, exported to all sizes |
| **Background** | Gradient: `#4F46E5` → `#7C3AED` (Indigo to Violet) |
| **Symbol** | Abstract globe + compass needle or paper airplane |
| **Depth** | Subtle inner shadow, outer glow |
| **Style** | 3D perspective with light source from top-left |

**Icon Suggestions:**
1. **Compass Globe** — A stylized globe with an integrated compass needle pointing northeast
2. **Floating Pin** — A map pin with subtle depth, floating above a circular gradient
3. **Paper Plane Trail** — Minimalist paper airplane with a dotted trail arc

```
┌─────────────────────────┐
│   ┌─────────────────┐   │
│   │    ╭───────╮    │   │
│   │   ╱ ◐     ╲   │   │  ← Globe with gradient
│   │  │   ╲│    │  │   │  ← Compass needle
│   │   ╲    ╱   │   │
│   │    ╰───────╯    │   │
│   └─────────────────┘   │
│        Squircle         │
└─────────────────────────┘
```

---

## Typography

### System Fonts (SF Family)

macOS apps should use the system font family for native feel and optimal rendering.

| Role | Font | Weight | Size | Tracking | SwiftUI |
|------|------|--------|------|----------|---------|
| **Window Title** | SF Pro | Semibold | 13pt | 0 | `.headline` |
| **Section Header** | SF Pro | Bold | 17pt | -0.41 | `.title3.bold()` |
| **Row Title** | SF Pro | Medium | 13pt | 0 | `.body.weight(.medium)` |
| **Row Subtitle** | SF Pro | Regular | 11pt | 0 | `.subheadline` |
| **Caption** | SF Pro | Regular | 10pt | 0 | `.caption` |
| **Table Header** | SF Pro | Semibold | 10pt | 0.5 | `.caption.weight(.semibold)` |

### Monospaced: Vault & Financial Data

| Role | Font | Weight | Size | SwiftUI |
|------|------|--------|------|---------|
| **Currency Amount** | SF Mono | Medium | 14pt | `.monospacedDigit()` |
| **Passport Number** | SF Mono | Regular | 12pt | `Font.system(.body, design: .monospaced)` |
| **Vault Data** | SF Mono | Regular | 11pt | `Font.system(.caption, design: .monospaced)` |

```swift
// Typography Extensions
extension Font {
    static let sectionHeader = Font.title3.bold()
    static let rowTitle = Font.body.weight(.medium)
    static let tableHeader = Font.caption.weight(.semibold)
    static let currencyAmount = Font.system(.body, design: .monospaced).monospacedDigit()
    static let vaultData = Font.system(.caption, design: .monospaced)
}
```

### Tight Tracking for Dense Tables

```swift
Text("Itinerary Item")
    .tracking(-0.2) // Tighter for dense information
```

---

## UI Effects (macOS Specific)

### Materials & Vibrancy

| Component | Material | SwiftUI |
|-----------|----------|---------|
| **Sidebar** | Ultra Thin | `.background(.ultraThinMaterial)` |
| **Toolbar** | Regular | `.background(.regularMaterial)` |
| **Popover** | Regular | `.background(.regularMaterial)` |
| **Floating Panel** | Thick | `.background(.thickMaterial)` |
| **Inspector** | Thin | `.background(.thinMaterial)` |

```swift
// Sidebar with vibrancy
NavigationSplitView {
    SidebarView()
        .background(.ultraThinMaterial)
} detail: {
    DetailView()
}
.navigationSplitViewStyle(.balanced)
```

### Window Style: Unified Title Bar

```swift
// Scene Configuration
WindowGroup {
    ContentView()
}
.windowStyle(.hiddenTitleBar) // Or use unified toolbar
.windowToolbarStyle(.unified(showsTitle: true))
```

```swift
// Unified Toolbar with Transparent Background
struct ContentView: View {
    var body: some View {
        NavigationSplitView {
            SidebarView()
        } detail: {
            DetailView()
                .toolbar {
                    ToolbarItemGroup(placement: .primaryAction) {
                        Button(action: sync) {
                            Label("Sync", systemImage: "arrow.triangle.2.circlepath")
                        }
                        .keyboardShortcut("r", modifiers: .command)
                    }
                }
        }
        .toolbarBackground(.ultraThinMaterial, for: .windowToolbar)
    }
}
```

### Animations

| Animation | Duration | Curve | Usage |
|-----------|----------|-------|-------|
| **Selection** | 0.15s | `.easeOut` | List row selection |
| **Disclosure** | 0.2s | `.easeInOut` | Expanding sections |
| **Sheet** | 0.25s | `.spring(response: 0.3)` | Modal presentation |
| **Sync Indicator** | 0.8s | `.linear.repeatForever` | Rotating sync icon |

```swift
// Respect reduced motion
@Environment(\.accessibilityReduceMotion) var reduceMotion

withAnimation(reduceMotion ? .none : .easeOut(duration: 0.15)) {
    selectedItem = item
}
```

---

## Component Styling

### Navigation: Sidebar (Split View)

```swift
struct SidebarView: View {
    @Binding var selection: NavigationItem?
    
    var body: some View {
        List(selection: $selection) {
            Section("Trips") {
                ForEach(trips) { trip in
                    NavigationLink(value: NavigationItem.trip(trip)) {
                        TripRow(trip: trip)
                    }
                }
            }
            
            Section("Quick Access") {
                NavigationLink(value: NavigationItem.vault) {
                    Label("Vault", systemImage: "lock.shield.fill")
                }
                NavigationLink(value: NavigationItem.expenses) {
                    Label("Expenses", systemImage: "creditcard.fill")
                }
            }
        }
        .listStyle(.sidebar)
        .frame(minWidth: 200, idealWidth: 250)
    }
}
```

### ItineraryTable: Density-Optimized Rows

```swift
struct ItineraryTableView: View {
    let items: [ItineraryItem]
    @State private var selection: Set<ItineraryItem.ID> = []
    
    var body: some View {
        Table(items, selection: $selection) {
            TableColumn("Time") { item in
                Text(item.startTime, style: .time)
                    .font(.system(.body, design: .monospaced))
                    .monospacedDigit()
            }
            .width(min: 60, ideal: 80)
            
            TableColumn("Activity") { item in
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(item.title)
                            .font(.body.weight(.medium))
                        SyncStateIndicator(state: item.syncState)
                    }
                    if !item.description.isEmpty {
                        Text(item.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
            }
            .width(min: 200, ideal: 300)
            
            TableColumn("Location") { item in
                if let location = item.location {
                    Label(location.name, systemImage: "mappin")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .width(min: 120, ideal: 180)
            
            TableColumn("") { item in
                HStack(spacing: 8) {
                    Button(action: { edit(item) }) {
                        Image(systemName: "pencil")
                    }
                    .buttonStyle(.borderless)
                    .keyboardShortcut(.return, modifiers: .command)
                }
            }
            .width(40)
        }
        .tableStyle(.inset(alternatesRowBackgrounds: true))
    }
}
```

### Sync State Indicator

```swift
struct SyncStateIndicator: View {
    let state: SyncState
    
    var body: some View {
        Image(systemName: state.symbol)
            .font(.caption2)
            .foregroundStyle(state.color)
            .symbolEffect(.pulse, options: .repeating, value: state == .pending)
    }
}
```

### Vault Access: TouchID Prompt Styling

```swift
struct VaultAccessView: View {
    @State private var isUnlocked = false
    @State private var isAuthenticating = false
    
    var body: some View {
        Group {
            if isUnlocked {
                VaultContentView()
            } else {
                VaultLockedView(
                    isAuthenticating: isAuthenticating,
                    onUnlock: authenticate
                )
            }
        }
    }
    
    private func authenticate() {
        isAuthenticating = true
        // LAContext authentication
    }
}

struct VaultLockedView: View {
    let isAuthenticating: Bool
    let onUnlock: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "touchid")
                .font(.system(size: 64))
                .foregroundStyle(.secondary)
                .symbolEffect(.pulse, options: .repeating, value: isAuthenticating)
            
            Text("Vault Locked")
                .font(.title2.bold())
            
            Text("Use Touch ID or enter your password to access sensitive documents.")
                .font(.body)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
            
            Button(action: onUnlock) {
                Label("Unlock with Touch ID", systemImage: "touchid")
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .keyboardShortcut(.defaultAction)
        }
        .padding(48)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.regularMaterial)
    }
}
```

### Expense Card

```swift
struct ExpenseCard: View {
    let expense: Expense
    
    var body: some View {
        HStack(spacing: 12) {
            // Category Icon
            Image(systemName: expense.category.icon)
                .font(.title3)
                .foregroundStyle(expense.category.color)
                .frame(width: 40, height: 40)
                .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
            
            // Details
            VStack(alignment: .leading, spacing: 2) {
                Text(expense.title)
                    .font(.body.weight(.medium))
                Text(expense.payer.name)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Amount + Sync State
            VStack(alignment: .trailing, spacing: 2) {
                Text(expense.amount, format: .currency(code: expense.currencyCode))
                    .font(.currencyAmount)
                    .foregroundStyle(expense.isOwed ? .syncedGreen : .primary)
                SyncStateIndicator(state: expense.syncState)
            }
        }
        .padding(12)
        .background(.background, in: RoundedRectangle(cornerRadius: 8))
    }
}
```

---

## Keyboard Shortcuts

Every major action must have a keyboard shortcut.

| Action | Shortcut | Context |
|--------|----------|---------|
| **New Trip** | `⌘N` | Global |
| **New Itinerary Item** | `⌘⇧N` | Trip Detail |
| **New Expense** | `⌘E` | Trip Detail |
| **Sync Now** | `⌘R` | Global |
| **Open Vault** | `⌘⇧V` | Global |
| **Search** | `⌘F` | Global |
| **Edit Selected** | `⌘↵` | Table Selection |
| **Delete Selected** | `⌫` | Table Selection |
| **Toggle Sidebar** | `⌘⌥S` | Global |

```swift
.commands {
    CommandGroup(after: .newItem) {
        Button("New Trip") { /* action */ }
            .keyboardShortcut("n", modifiers: .command)
        
        Button("New Expense") { /* action */ }
            .keyboardShortcut("e", modifiers: .command)
    }
    
    CommandMenu("Sync") {
        Button("Sync Now") { /* action */ }
            .keyboardShortcut("r", modifiers: .command)
    }
}
```

---

## Anti-Patterns (STRICTLY AVOID)

### iOS-isms to Avoid

| ❌ DON'T | ✅ DO Instead |
|---------|---------------|
| Bottom Tab Bars | Sidebar navigation with `NavigationSplitView` |
| Edge-to-edge cards | Proper window margins (20pt inset) |
| Large "thumb-friendly" touch targets | Precise mouse-sized controls (22-28pt) |
| Full-screen modals | Sheets and popovers |
| Swipe-to-delete as primary | Right-click context menus |
| Pull-to-refresh | Toolbar refresh button with `⌘R` |
| Hamburger menu (☰) | Native sidebar toggle |

### General Anti-Patterns

| ❌ Avoid | Why |
|---------|-----|
| Emojis as icons | Use SF Symbols |
| Missing cursor changes | Clickable items need pointer cursor |
| Layout-shifting hovers | No scale transforms that move content |
| Low contrast text | Maintain 4.5:1 minimum |
| Instant state changes | Always animate (150-300ms) |
| Invisible focus states | Keyboard users need focus rings |
| Custom window chrome | Use native title bar and toolbar |

---

## Pre-Delivery Checklist (macOS Specific)

Before shipping any UI code, verify:

### Native Feel
- [ ] Uses `NavigationSplitView` for master-detail layout
- [ ] Sidebar uses `.listStyle(.sidebar)`
- [ ] Table uses `.tableStyle(.inset(alternatesRowBackgrounds: true))`
- [ ] Window uses unified toolbar style
- [ ] Materials applied appropriately (sidebar, popovers)

### Keyboard & Accessibility
- [ ] All major actions have keyboard shortcuts
- [ ] Focus navigation works with Tab key
- [ ] VoiceOver labels on custom controls
- [ ] `accessibilityReduceMotion` respected

### Sync Visibility
- [ ] Sync state visible on every item row
- [ ] Global sync status in toolbar/status area
- [ ] Offline mode clearly indicated
- [ ] Pending changes count visible

### Typography & Spacing
- [ ] Uses SF Pro (system font) for UI text
- [ ] Uses SF Mono for financial/vault data
- [ ] Appropriate density for desktop (not too touch-friendly)
- [ ] Proper margins (not edge-to-edge)

### Colors
- [ ] Supports Light and Dark mode
- [ ] Respects system accent color where appropriate
- [ ] Sync states use semantic colors (green/amber/red/gray)
- [ ] Sufficient contrast in both modes

---

## File Structure

```
design-system/
└── zengravity/
    ├── MASTER.md           ← This file (Source of Truth)
    └── pages/
        ├── sidebar.md      ← Sidebar-specific overrides
        ├── itinerary.md    ← Itinerary view overrides
        ├── expenses.md     ← Expense management overrides
        └── vault.md        ← Vault view overrides
```
