import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_theme.dart';
import '../services/gpay_detection_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundDark,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundDark,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(
                  0x2622C55E,
                ), // primaryGreen with 0.15 opacity
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.settings_outlined,
                color: AppTheme.primaryGreen,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              'Settings',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSection(
            title: 'GPay Detection',
            children: [
              _buildSettingTile(
                icon: Icons.notifications_outlined,
                title: 'Transaction Popup',
                subtitle: 'Show popup when GPay closes',
                trailing: Switch(
                  value: true,
                  onChanged: (value) {},
                  activeTrackColor: AppTheme.primaryGreen,
                  thumbColor: WidgetStateProperty.all(Colors.white),
                ),
              ),
              _buildSettingTile(
                icon: Icons.accessibility_new_outlined,
                title: 'Accessibility Service',
                subtitle: 'Enable service to detect GPay',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(
                      0x2622C55E,
                    ), // primaryGreen with 0.15 opacity
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Ensure',
                    style: TextStyle(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
                onTap: () async {
                  final service = GPayDetectionService();
                  await service.requestAccessibilityPermission();
                  service.dispose();
                },
              ),
              _buildSettingTile(
                icon: Icons.layers_outlined,
                title: 'Overlay Permission',
                subtitle: 'Allow popup over other apps',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(
                      0x2622C55E,
                    ), // primaryGreen with 0.15 opacity
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Grant',
                    style: TextStyle(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
                onTap: () async {
                  final service = GPayDetectionService();
                  await service.requestOverlayPermission();
                  service.dispose();
                },
              ),
              _buildSettingTile(
                icon: Icons.bug_report_outlined,
                title: 'Test Overlay',
                subtitle: 'Manually trigger popup',
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(
                      0x2622C55E,
                    ), // primaryGreen with 0.15 opacity
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'Test',
                    style: TextStyle(
                      color: AppTheme.primaryGreen,
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                ),
                onTap: () async {
                  final service = GPayDetectionService();
                  await service.testOverlay();
                  service.dispose();
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSection(
            title: 'Developer',
            children: [
              _buildSettingTile(
                icon: Icons.person_outline,
                title: 'Shahid Anowar',
                subtitle: 'Developer',
                onTap: () async {
                  final url = Uri.parse('https://shahidanowar.me');
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  }
                },
              ),
              _buildSettingTile(
                icon: Icons.link,
                title: 'LinkedIn',
                subtitle: 'linkedin.com/in/shahid-anowar',
                onTap: () async {
                  final url = Uri.parse(
                    'https://linkedin.com/in/shahid-anowar',
                  );
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url, mode: LaunchMode.externalApplication);
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.cardDark,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.borderDark),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    Color? titleColor,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.surfaceDark,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: titleColor ?? AppTheme.textSecondary,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          color: titleColor ?? AppTheme.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
      ),
      trailing:
          trailing ??
          const Icon(Icons.chevron_right, color: AppTheme.textMuted),
      onTap: onTap,
    );
  }
}
