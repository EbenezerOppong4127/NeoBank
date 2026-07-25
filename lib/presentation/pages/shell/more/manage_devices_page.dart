import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_text_styles.dart';

class _DeviceSession {
  _DeviceSession({
    required this.name,
    required this.location,
    required this.lastActive,
    required this.icon,
    required this.isCurrent,
  });

  final String name;
  final String location;
  final String lastActive;
  final IconData icon;
  final bool isCurrent;
}

/// Lists active sessions for the signed-in account. The current device is
/// derived from the running platform; other entries represent this demo's
/// simulated session history and can be individually revoked.
class ManageDevicesPage extends StatefulWidget {
  const ManageDevicesPage({super.key});

  @override
  State<ManageDevicesPage> createState() => _ManageDevicesPageState();
}

class _ManageDevicesPageState extends State<ManageDevicesPage> {
  late List<_DeviceSession> _sessions = [
    _DeviceSession(
      name: 'This device',
      location: 'Current session',
      lastActive: 'Active now',
      icon: Icons.smartphone,
      isCurrent: true,
    ),
    _DeviceSession(
      name: 'Chrome on Windows',
      location: 'Accra, Ghana',
      lastActive: '2 days ago',
      icon: Icons.laptop_mac,
      isCurrent: false,
    ),
    _DeviceSession(
      name: 'Safari on iPhone',
      location: 'Accra, Ghana',
      lastActive: '5 days ago',
      icon: Icons.phone_iphone,
      isCurrent: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        title: const Text('Manage Devices'),
        backgroundColor: AppColors.cream,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            Text(
              'These are the devices currently signed in to your account.',
              style: AppTextStyles.bodyMuted,
            ),
            const SizedBox(height: 20),
            for (final session in _sessions) ...[
              _DeviceTile(
                session: session,
                onRevoke: session.isCurrent ? null : () => _revoke(session),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }

  void _revoke(_DeviceSession session) {
    setState(() => _sessions = _sessions.where((s) => s != session).toList());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${session.name} was signed out.')),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  const _DeviceTile({required this.session, required this.onRevoke});

  final _DeviceSession session;
  final VoidCallback? onRevoke;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ivory,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: session.isCurrent ? AppColors.gold.withValues(alpha: 0.5) : AppColors.hairline,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(session.icon, color: AppColors.gold, size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(session.name, style: AppTextStyles.body.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
                    if (session.isCurrent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'CURRENT',
                          style: AppTextStyles.label.copyWith(fontSize: 10, color: AppColors.success),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text('${session.location} · ${session.lastActive}', style: AppTextStyles.bodyMuted.copyWith(fontSize: 12)),
              ],
            ),
          ),
          if (onRevoke != null)
            IconButton(
              onPressed: onRevoke,
              icon: const Icon(Icons.logout, size: 18, color: AppColors.danger),
              tooltip: 'Sign out this device',
            ),
        ],
      ),
    );
  }
}
