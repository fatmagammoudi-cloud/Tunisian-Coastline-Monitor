Tunisian Coastline Monitor - understand.me

Purpose
This file explains where each part of the app lives so you can navigate the codebase quickly.

1) App Entry And Global Setup
- lib/main.dart
  - App entry point (main)
  - Registers providers (ThemeProvider, CoastalDataProvider, NotificationProvider)
  - Sets MaterialApp theme and home screen

- lib/responsive_home_page.dart
  - Chooses layout by screen size (mobile, tablet, desktop)
  - Mobile -> HomeScreen
  - Tablet -> TabletHomeLayout
  - Desktop/Web -> DesktopDashboardLayout

2) Navigation Structure
- Mobile navigation shell: lib/screens/home_screen.dart
  - Bottom tabs:
    - Map -> MapScreen
    - Statistics -> StatisticsScreen
    - Notifications -> NotificationsScreen
    - Profile -> ProfileScreen

- Tablet layout: lib/responsive_home_page.dart (TabletHomeLayout)
  - NavigationRail with Map/Stats/Alerts/Profile

- Desktop layout: lib/responsive_home_page.dart (DesktopDashboardLayout)
  - Sidebar nav:
    - Dashboard (map + stats + key sites)
    - Notifications
    - Profile

3) Feature Files
- Map feature
  - lib/screens/map_screen.dart
  - Interactive map (flutter_map), marker rendering, site details bottom sheet, risk filter dialog

- Notifications feature
  - lib/screens/notifications_screen.dart
  - Notification list, mark-as-read, clear-all, severity filtering, simulate alert

- Statistics feature
  - lib/screens/statistics_screen.dart
  - Period selector (daily/weekly/monthly), charts, summary cards, per-site statistics

- Profile feature
  - lib/screens/profile_screen.dart
  - Profile UI and placeholder quick actions

- Settings feature
  - lib/screens/settings_screen.dart
  - Theme selector and app settings UI
  - Note: This screen currently exists but is not wired into main navigation

4) State Management (Business Logic)
- lib/providers/coastal_data_provider.dart
  - Coastal sites data
  - Risk filtering
  - Selected site
  - Statistics generation and refresh simulation

- lib/providers/notification_provider.dart
  - Notifications state list
  - Unread count
  - Mark as read/all read
  - Delete/clear and simulate new notifications

- lib/providers/theme_provider.dart
  - Theme mode (light/dark/system)
  - Persists preference using shared_preferences

5) Data Models
- lib/models/coastal_site.dart
  - RiskLevel enum and helpers
  - CoastalSite model
  - Alert model

- lib/models/erosion_statistics.dart
  - StatisticsPeriod enum
  - ErosionStatistics model
  - ErosionDataPoint model
  - SiteStatistics model

6) Reusable Widgets
- lib/widgets/notification_card.dart
  - NotificationCard and CompactNotificationCard

- lib/widgets/risk_indicator.dart
  - RiskIndicator, RiskBadge, RiskChip

- lib/widgets/coastal_site_card.dart
  - CoastalSiteCard and CompactCoastalSiteCard
  - Note: currently not used by the active screens

7) Quick Read Order (Best Way To Understand Fast)
1. lib/main.dart
2. lib/responsive_home_page.dart
3. lib/screens/home_screen.dart
4. lib/screens/map_screen.dart
5. lib/screens/notifications_screen.dart
6. lib/screens/statistics_screen.dart
7. lib/providers/coastal_data_provider.dart
8. lib/providers/notification_provider.dart
9. lib/models/coastal_site.dart
10. lib/models/erosion_statistics.dart

8) Current Wiring Notes
- Active in navigation: Map, Statistics, Notifications, Profile
- Exists but not connected to nav: SettingsScreen
- Exists as reusable widgets but not currently consumed by screens: CoastalSiteCard/CompactCoastalSiteCard, RiskChip

End of file.
