# Project: Zengravity (Offline-First Travel Manager)

## 1. High-Level Architecture
* **Platform:** macOS (Swift Native).
* **Framework:** SwiftUI.
* **Architecture Pattern:** The Composable Architecture (TCA) by Point-Free.
    * *Why:* Enforces strict state management, side-effect isolation, and testability.
* **Local Database:** GRDB.swift (SQLite wrapper).
    * *Why:* Provides direct control over SQLite WAL mode, essential for concurrent offline writes and performance.
* **Sync Engine:** PowerSync.
    * *Why:* Automatically handles the queueing of offline changes and syncing with Postgres.
* **Backend:** Supabase (PostgreSQL).
* **Dependency Injection:** Swift Dependencies (from Point-Free).

## 2. Core Features & "Truths"

### A. Collaborative Itinerary (The "CRDT" Challenge)
* **Requirement:** Multiple users can edit the "Day 1" plan simultaneously while offline.
* **Conflict Strategy:** Last-Write-Wins (LWW) at the field level.
* **Data Model:** `ItineraryItem` must have an `updated_at` timestamp and a `dirty_flag` for local tracking.

### B. Expense Splitting (Optimistic UI)
* **Requirement:** Adding a $50 expense must update the "Total Owed" UI immediately, before the database write or network request finishes.
* **UX:** If the write fails (rare in SQLite, but possible), show a non-intrusive toast and rollback the state.

### C. The "Vault" (Biometric Security)
* **Requirement:** Passport copies and tickets are stored in a separate GRDB table encrypted with SQLCipher.
* **Access:** Protected by FaceID/TouchID via `LocalAuthentication`.

## 3. Data Schema (Supabase & GRDB)
The agent must ensure the local Swift models match this Postgres schema exactly.

### Table: `trips`
* `id`: UUID (Primary Key)
* `title`: Text
* `invite_code`: Text (Unique)
* `created_at`: Timestamptz

### Table: `itinerary_items`
* `id`: UUID (Primary Key)
* `trip_id`: UUID (Foreign Key)
* `start_time`: Timestamptz
* `title`: Text
* `description`: Text
* `location_lat`: Float
* `location_lng`: Float
* `last_modified_by`: UUID (User ID)

### Table: `expenses`
* `id`: UUID
* `amount`: Decimal
* `payer_id`: UUID
* `currency_code`: Text (ISO 4217)

## 4. Coding Standards ("The Vibe")

### A. TCA Reducer Structure
* Every feature must be its own module/file (`ItineraryFeature.swift`).
* **No "Massive Reducers":** If a Reducer exceeds 200 lines, break it into child reducers (`DayViewReducer`, `MapViewReducer`).
* **Actions:** Action enums must be strictly categorized:
    * `case view(ViewAction)`: User taps, text input.
    * `case internal(InternalAction)`: Timers, lifecycle events.
    * `case delegate(DelegateAction)`: Communication to parent reducers.

### B. Database Access
* **Strict Isolation:** UI components NEVER read from the DB directly.
* **Dependency Client:** Create a `DatabaseClient` interface in `Dependencies.swift`.
* **Live vs. Preview:**
    * `liveValue`: Connects to real GRDB instance.
    * `previewValue`: Returns in-memory mock data for SwiftUI Previews.

### C. Testing Gates
* **Snapshot Tests:** Every generic UI component (`ExpenseCard`, `ItineraryRow`) must have a snapshot test validating Light/Dark mode and Dynamic Type sizes.
* **Logic Tests:** Every Reducer must have a `TestStore` test case covering the "Happy Path" and at least one "Edge Case" (e.g., network failure).

## 5. Development Phases (Agent Instructions)

### Phase 1: The "Local-First" Core
1.  Setup the Xcode project with TCA and GRDB.
2.  Implement the `ItineraryFeature` allowing local CRUD operations on SQLite.
3.  **Validation:** App must compile and allow adding/removing items in the Simulator with 0 network usage.

### Phase 2: The "Sync" Layer
1.  Integrate PowerSync SDK.
2.  Define the `schema.xml` or equivalent mapping for PowerSync.
3.  Connect `DatabaseClient` to the PowerSync watcher to stream updates to the UI.

### Phase 3: The "Polish"
1.  Implement FaceID logic in `VaultFeature`.
2.  Add `NativeWind` or raw SwiftUI styling for a premium feel.
3.  **Validation:** Run `swift test` to ensure no regression in Reducer logic.