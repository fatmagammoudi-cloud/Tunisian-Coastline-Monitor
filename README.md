## Tunisian Coastline Monitor

Tunisian Coastline Monitor is a Flutter application for **real‑time monitoring of the Tunisian coastline**.  
It combines **drone imagery**, **satellite data**, and in‑situ measurements to visualize erosion risk along the shoreline.

The app gives coastal engineers and decision‑makers a live overview of:

- Where erosion is happening.
- How fast it is progressing.
- Which areas and communities are at highest risk.

### Features

- **Interactive coastal map with risk levels (green / yellow / red)**
  - Uses `flutter_map` with OpenStreetMap tiles.
  - Color‑coded markers by risk level: normal (green), medium (yellow), high (red).
  - Tap markers to see coastal site details, erosion metrics, and recent alerts.

- **Real‑time notifications**
  - Coastal alerts generated from incoming drone and satellite feeds.
  - Unread‑count indicator in navigation and desktop sidebar.
  - Filter and manage alerts (mark as read, clear, simulate in dev mode).

- **Erosion statistics (daily, weekly, monthly)**
  - Line charts showing erosion rate trends over time.
  - Summary cards (average, max, total erosion).
  - Per‑site statistics: trend, percentage change, and alert counts.

- **Responsive design (mobile, tablet, desktop, web)**
  - Mobile: bottom navigation and vertical scrolling layout.
  - Tablet: side navigation rail with wider content layout.
  - Desktop/Web: dashboard layout with sidebar, map, and statistics panel.

- **Settings & theming**
  - Light / dark / system theme (persisted with `shared_preferences`).
  - App info, basic configuration, and placeholder actions for data sync/exports.

### Tech Stack

- **Flutter** – Cross‑platform UI (mobile, web, desktop).
- **Provider** – State management (`ThemeProvider`, `CoastalDataProvider`, `NotificationProvider`).
- **flutter_map + latlong2** – Map rendering and geospatial coordinates.
- **fl_chart** – Erosion trend charts and analytics views.

### Installation

From the project root:

```bash
flutter pub get
```

- **Run on web (Chrome):**

```bash
flutter config --enable-web
flutter run -d chrome
```

- **Run on mobile (Android / iOS device or emulator):**

```bash
flutter run
```

- **Run on desktop (Windows example):**

```bash
flutter run -d windows
```

Make sure `flutter doctor` shows no critical issues for the platforms you want to target.

### Build (Web)

To produce a production web build (e.g. to host on a static site):

```bash
flutter build web
```

The compiled web app will be generated under `build/web`.

### Folder Structure (Brief)

- `lib/main.dart` – App entry point, Material 3 theming, and Provider setup.
- `lib/responsive_home_page.dart` – Responsive shell that switches between mobile, tablet, and desktop layouts.
- `lib/screens/home_screen.dart` – Mobile home with bottom navigation (map, stats, notifications, profile).
- `lib/screens/map_screen.dart` – Interactive coastal map using `flutter_map`, risk markers, and site details.
- `lib/screens/statistics_screen.dart` – Erosion statistics charts and per‑site summary list.
- `lib/screens/notifications_screen.dart` – Real‑time alert list with filters and management actions.
- `lib/screens/profile_screen.dart` – User/profile placeholder screen.
- `lib/screens/settings_screen.dart` – Settings, theme selection, data actions, and about dialogs.
- `lib/providers/` – State management for theme, coastal data, and notifications.
- `lib/models/` – Data models for coastal sites, erosion statistics, and alerts.
- `lib/widgets/` – Reusable UI components (`RiskIndicator`, `RiskBadge`, `CoastalSiteCard`, etc.).

### Screenshots (Placeholders)

Add screenshots (PNG/JPEG) to a `screenshots/` folder and reference them here:

- **Mobile map view:** `screenshots/mobile-map.png`
- **Desktop dashboard:** `screenshots/desktop-dashboard.png`
- **Statistics view:** `screenshots/stats.png`
- **Notifications view:** `screenshots/notifications.png`

### Future WORK

- **AI‑based erosion prediction**
  - Train models on historical shoreline, wave, and sediment data.
  - Predict future coastline retreat and highlight high‑risk segments.

- **Advanced mapping**
  - Higher‑resolution basemaps and terrain models.
  - Integration with dedicated coastal GIS services and custom tile servers.

- **Data integrations**
  - Live ingestion from drone survey platforms and satellite APIs.
  - Export to common GIS formats (GeoJSON, Shapefile, etc.).