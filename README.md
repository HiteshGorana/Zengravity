# Zengravity

> **Offline-First Collaborative Travel Manager for macOS**

A native macOS application for planning trips with real-time collaboration, expense splitting, and secure document storage. Built with SwiftUI and The Composable Architecture (TCA).

![macOS](https://img.shields.io/badge/macOS-15.0+-blue?logo=apple)
![Swift](https://img.shields.io/badge/Swift-6.0-orange?logo=swift)
![TCA](https://img.shields.io/badge/TCA-1.0+-purple)

---

## ✨ Features

### 🗓️ Collaborative Itinerary
- Plan activities with date, time, and location
- Real-time sync across devices
- Last-Write-Wins (LWW) conflict resolution at field level
- Offline-first with automatic sync when connected

### 💰 Expense Splitting
- Track shared expenses during trips
- Multiple split strategies (equal, custom percentages)
- Automatic debt calculation and settlement suggestions
- Currency support

### 🔒 Secure Vault
- Store passports, tickets, and insurance documents
- Biometric protection (Face ID / Touch ID)
- Local encryption with Keychain integration

### 🎨 Design System
- Glassmorphism UI with `.regularMaterial`
- Consistent spacing (`Spacing` enum) and corner radii (`CornerRadius` enum)
- Dark mode optimized
- Smooth spring animations

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        SwiftUI Views                         │
├─────────────────────────────────────────────────────────────┤
│                   TCA Features (Reducers)                    │
│  ┌─────────┐  ┌──────────────┐  ┌─────────┐  ┌───────────┐  │
│  │   App   │──│  Itinerary   │──│ Expense │──│   Vault   │  │
│  └─────────┘  └──────────────┘  └─────────┘  └───────────┘  │
├─────────────────────────────────────────────────────────────┤
│                    TCA Dependencies                          │
│  ┌────────────────┐  ┌─────────────┐  ┌──────────────────┐  │
│  │ DatabaseClient │  │ SyncService │  │ BiometricClient  │  │
│  └────────────────┘  └─────────────┘  └──────────────────┘  │
├─────────────────────────────────────────────────────────────┤
│                    Data Layer                                │
│  ┌────────────────┐  ┌─────────────┐  ┌──────────────────┐  │
│  │  GRDB.swift    │  │  PowerSync  │  │    Supabase      │  │
│  │  (SQLite)      │  │  (Sync)     │  │    (Backend)     │  │
│  └────────────────┘  └─────────────┘  └──────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

### Tech Stack

| Layer | Technology |
|-------|------------|
| **UI** | SwiftUI (pure, no UIKit wrappers) |
| **State Management** | [The Composable Architecture](https://github.com/pointfreeco/swift-composable-architecture) |
| **Local Database** | [GRDB.swift](https://github.com/groue/GRDB.swift) (SQLite) |
| **Sync Engine** | [PowerSync](https://www.powersync.com/) |
| **Backend** | [Supabase](https://supabase.com/) |
| **Dependencies** | [Swift Dependencies](https://github.com/pointfreeco/swift-dependencies) |

---

## 📁 Project Structure

```
Zengravity/
├── ZengravityApp.swift          # App entry point
├── DesignSystem/
│   └── DesignSystem.swift       # Colors, typography, spacing, modifiers
├── Features/
│   ├── App/
│   │   ├── AppFeature.swift     # Root reducer
│   │   └── AppView.swift        # Main navigation view
│   ├── Itinerary/
│   │   ├── ItineraryFeature.swift
│   │   ├── ItineraryView.swift
│   │   ├── ItineraryItemRow.swift
│   │   ├── AddItemFeature.swift
│   │   └── AddItemSheet.swift
│   ├── Expenses/
│   │   ├── ExpenseFeature.swift
│   │   └── ExpenseView.swift
│   └── Vault/
│       ├── VaultFeature.swift
│       └── VaultView.swift
├── Models/
│   ├── Trip.swift
│   ├── ItineraryItem.swift
│   └── Expense.swift
├── Database/
│   ├── AppDatabase.swift        # GRDB setup
│   └── DatabaseClient.swift     # TCA dependency
└── Services/
    ├── BiometricService.swift   # LocalAuthentication
    └── BiometricClient.swift    # TCA dependency
```

---

## 🚀 Getting Started

### Prerequisites

- macOS 15.0+
- Xcode 16.0+
- Swift 6.0+

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/zengravity.git
   cd zengravity
   ```

2. **Open in Xcode**
   ```bash
   open Zengravity.xcodeproj
   ```

3. **Build and Run**
   - Select the `Zengravity` scheme
   - Press `⌘R` to build and run

### Configuration

For backend sync, you need to configure Supabase credentials:

1. **Create a Supabase project** at [supabase.com](https://supabase.com)

2. **Create Secrets.xcconfig** (gitignored):
   ```bash
   cp Secrets.xcconfig.template Secrets.xcconfig
   ```

3. **Add your credentials** to `Secrets.xcconfig`:
   ```
   SUPABASE_URL = https://YOUR_PROJECT_ID.supabase.co
   SUPABASE_ANON_KEY = your_anon_key_here
   ```

4. **Alternative: Environment Variables**
   
   Set in Xcode scheme or terminal:
   ```bash
   export SUPABASE_URL="https://your-project.supabase.co"
   export SUPABASE_ANON_KEY="your_key_here"
   ```

> ⚠️ **Never commit `Secrets.xcconfig`** - it's gitignored by default.

---

## 🎨 Design System

### Spacing

```swift
enum Spacing {
    static let xxs: CGFloat = 4
    static let xs: CGFloat = 8
    static let sm: CGFloat = 12
    static let md: CGFloat = 16
    static let lg: CGFloat = 20
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}
```

### Corner Radius

```swift
enum CornerRadius {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 20
    static let pill: CGFloat = 999
}
```

### Modifiers

```swift
// Glass card effect
.glassCard(cornerRadius: CornerRadius.lg)

// Primary button
.primaryButtonStyle()

// List item styling
.listItemStyle()
```

---

## 🧪 Testing

### Unit Tests
```bash
xcodebuild test -scheme Zengravity -destination 'platform=macOS'
```

### Snapshot Tests
TCA reducers include snapshot tests for UI components with:
- Light/Dark mode variants
- Dynamic Type sizes

---

## 📖 TCA Patterns

### Feature Structure

Each feature follows this pattern:

```swift
@Reducer
struct FeatureName {
    @ObservableState
    struct State: Equatable { ... }
    
    @CasePathable
    enum Action: Equatable {
        case view(ViewAction)       // UI-triggered
        case `internal`(InternalAction)  // Side effects
        case delegate(DelegateAction)    // Parent communication
    }
    
    @Dependency(\.client) var client
    
    var body: some ReducerOf<Self> {
        Reduce { state, action in ... }
    }
}
```

### Dependencies

All external services are injected via TCA dependencies:

```swift
@Dependency(\.databaseClient) var databaseClient
@Dependency(\.syncService) var syncService
@Dependency(\.biometricClient) var biometricClient
```

---

## 📄 License

MIT License - see [LICENSE](LICENSE) for details.

---

## 🙏 Acknowledgments

- [Point-Free](https://www.pointfree.co/) for TCA
- [Gwendal Roué](https://github.com/groue) for GRDB.swift
- [PowerSync](https://www.powersync.com/) for offline-first sync
- [Supabase](https://supabase.com/) for backend infrastructure
