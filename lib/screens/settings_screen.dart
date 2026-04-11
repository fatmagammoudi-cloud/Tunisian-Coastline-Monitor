import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

/// Placeholder screen for app settings
/// Includes theme toggle and other configuration options
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Appearance section
              Text(
                'Appearance',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              
              const SizedBox(height: 16),
              
              // Theme selector
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                                children: [
                                  Icon(
                                        Icons.palette,
                                        color: Theme.of(context).colorScheme.primary,
                                      ),
                                  const SizedBox(width: 12),
                                  Text(
                                        'Theme',
                                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                ],
                          ),
                          
                          const SizedBox(height: 16),
                          
                          // Theme options
                          Row(
                                children: [
                                  Expanded(
                                        child: _buildThemeOption(
                                              context,
                                              icon: Icons.light_mode,
                                              label: 'Light',
                                              themeMode: ThemeMode.light,
                                              selectedMode: themeProvider.themeMode,
                                            ),
                                      ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                        child: _buildThemeOption(
                                              context,
                                              icon: Icons.dark_mode,
                                              label: 'Dark',
                                              themeMode: ThemeMode.dark,
                                              selectedMode: themeProvider.themeMode,
                                            ),
                                      ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                        child: _buildThemeOption(
                                              context,
                                              icon: Icons.brightness_auto,
                                              label: 'System',
                                              themeMode: ThemeMode.system,
                                              selectedMode: themeProvider.themeMode,
                                            ),
                                      ),
                                ],
                          ),
                        ],
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Notifications section
              Text(
                'Notifications',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              
              const SizedBox(height: 16),
              
              _buildSwitchTile(
                context,
                icon: Icons.notifications,
                title: 'Push Notifications',
                subtitle: 'Receive alerts on your device',
                value: true,
                onChanged: (value) {
                  ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                              content: Text('Push notifications setting coming soon'),
                              duration: Duration(seconds: 2),
                            ),
                  );
                },
              ),
              
              _buildSwitchTile(
                context,
                icon: Icons.volume_up,
                title: 'Sound',
                subtitle: 'Play sound for new alerts',
                value: true,
                onChanged: (value) {
                  ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                              content: Text('Sound setting coming soon'),
                              duration: Duration(seconds: 2),
                            ),
                  );
                },
              ),
              
              const SizedBox(height: 32),
              
              // Data section
              Text(
                'Data',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              
              const SizedBox(height: 16),
              
              _buildActionTile(
                context,
                icon: Icons.refresh,
                title: 'Refresh Data',
                subtitle: 'Update coastal site information',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                              content: Text('Data refresh feature coming soon'),
                              duration: Duration(seconds: 2),
                            ),
                  );
                },
              ),
              
              _buildActionTile(
                context,
                icon: Icons.download,
                title: 'Download Reports',
                subtitle: 'Export statistics and reports',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                              content: Text('Download reports feature coming soon'),
                              duration: Duration(seconds: 2),
                            ),
                  );
                },
              ),
              
              _buildActionTile(
                context,
                icon: Icons.cloud_upload,
                title: 'Sync Data',
                subtitle: 'Synchronize with cloud storage',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                              content: Text('Sync data feature coming soon'),
                              duration: Duration(seconds: 2),
                            ),
                  );
                },
              ),
              
              const SizedBox(height: 32),
              
              // About section
              Text(
                'About',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              
              const SizedBox(height: 16),
              
              _buildActionTile(
                context,
                icon: Icons.info_outline,
                title: 'About',
                subtitle: 'App version and information',
                onTap: () => _showAboutDialog(context),
              ),
              
              _buildActionTile(
                context,
                icon: Icons.privacy_tip,
                title: 'Privacy Policy',
                subtitle: 'Read our privacy policy',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                              content: Text('Privacy policy coming soon'),
                              duration: Duration(seconds: 2),
                            ),
                      );
                },
              ),
              
              _buildActionTile(
                context,
                icon: Icons.description,
                title: 'Terms of Service',
                subtitle: 'Read our terms of service',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                              content: Text('Terms of service coming soon'),
                              duration: Duration(seconds: 2),
                            ),
                  );
                },
              ),
              
              const SizedBox(height: 32),
              
              // Danger zone
              Text(
                'Danger Zone',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.error,
                    ),
              ),
              
              const SizedBox(height: 16),
              
              _buildActionTile(
                context,
                icon: Icons.delete_forever,
                title: 'Clear All Data',
                subtitle: 'Remove all local data',
                titleColor: Theme.of(context).colorScheme.error,
                onTap: () => _showClearDataDialog(context),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Builds a switch tile widget
  Widget _buildSwitchTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);
    
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      activeColor: theme.colorScheme.primary,
    );
  }

  /// Builds an action tile widget
  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? titleColor,
  }) {
    final theme = Theme.of(context);
    
    return ListTile(
      leading: Icon(
            icon,
            color: titleColor ?? theme.colorScheme.primary,
            size: 24,
          ),
      title: Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
      subtitle: Text(subtitle),
      trailing: Icon(
            Icons.chevron_right,
            color: theme.colorScheme.onSurface.withOpacity(0.4),
          ),
      onTap: onTap,
    );
  }

  /// Builds a theme option widget
  Widget _buildThemeOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required ThemeMode themeMode,
    required ThemeMode selectedMode,
  }) {
    final theme = Theme.of(context);
    final isSelected = selectedMode == themeMode;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          context.read<ThemeProvider>().setThemeMode(themeMode);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected 
                ? theme.colorScheme.primary.withOpacity(0.1)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Icon(
                      icon,
                      color: isSelected 
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface.withOpacity(0.6),
                      size: 28,
                    ),
                const SizedBox(height: 4),
                Text(
                      label,
                      style: TextStyle(
                        color: isSelected 
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Shows the about dialog
  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Tunisian Coastline Monitor',
      applicationVersion: '1.0.0',
      applicationIcon: const Icon(
        Icons.waves,
        size: 48,
        color: Colors.blue,
      ),
      children: const [
        Text(
          'A comprehensive mobile application for monitoring the Tunisian coastline in real-time. '
          'Track erosion rates, receive alerts, and analyze coastal data with interactive maps and statistics.',
        ),
      ],
    );
  }

  /// Shows a confirmation dialog for clearing data
  void _showClearDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear All Data'),
          content: const Text(
            'Are you sure you want to clear all local data? '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Data cleared successfully'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
                foregroundColor: Theme.of(context).colorScheme.onError,
              ),
              child: const Text('Clear Data'),
            ),
          ],
        );
      },
    );
  }
}
