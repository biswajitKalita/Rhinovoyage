import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/figma_components.dart';
import '../services/notification_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  List<dynamic> _notifications = [];
  bool _loading = true;
  bool _unreadOnly = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await NotificationService.getNotifications();
    if (!mounted) return;
    setState(() {
      _notifications = (res['notifications'] as List?) ?? [];
      _loading = false;
    });
  }

  Future<void> _markAllRead() async {
    await NotificationService.markAllAsRead();
    await _load();
  }

  Future<void> _markOneRead(Map<String, dynamic> n) async {
    final id = (n['id'] ?? n['_id'] ?? '').toString();
    if (id.isNotEmpty) {
      await NotificationService.markAsRead(id);
      setState(() => n['isRead'] = true);
    }
  }

  bool _isRead(dynamic n) => n['isRead'] == true || n['read'] == true;

  String _relativeTime(dynamic dateStr) {
    if (dateStr == null) return 'Just now';
    try {
      final dt = DateTime.parse(dateStr.toString()).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      if (diff.inDays == 1) return 'Yesterday';
      return '${diff.inDays}d ago';
    } catch (_) {
      return 'Recently';
    }
  }

  @override
  Widget build(BuildContext context) {
    final unreadCount = _notifications.where((n) => !_isRead(n)).length;
    final list = _unreadOnly
        ? _notifications.where((n) => !_isRead(n)).toList()
        : _notifications;

    return Scaffold(
      backgroundColor: AppTheme.cream,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppTheme.primaryGreen,
          onRefresh: _load,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const RhinoBreadcrumbBack(label: 'Your Journeys'),
                const SizedBox(height: 10),
                Text(
                  'Notifications',
                  style: AppTheme.playfair(30, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 6),
                Text(
                  'Stay close to every detail of your journey.',
                  style: AppTheme.nunito(14, color: AppTheme.textSecondary),
                ),
                const SizedBox(height: 14),

                // Unread count pill + Mark all read
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.forestTint,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$unreadCount Unread',
                        style: AppTheme.nunito(
                          13,
                          weight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: unreadCount > 0 ? _markAllRead : null,
                      child: Text(
                        'Mark all read',
                        style: AppTheme.nunito(
                          13,
                          weight: FontWeight.w700,
                          color: AppTheme.primaryGreen,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // All | Unread filter pill (#FDF0E8)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.peachActive,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(
                    children: [
                      _tabBtn('All', !_unreadOnly, () => setState(() => _unreadOnly = false)),
                      _tabBtn('Unread', _unreadOnly, () => setState(() => _unreadOnly = true)),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                if (_loading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(28),
                      child: CircularProgressIndicator(color: AppTheme.primaryGreen),
                    ),
                  )
                else if (list.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: AppTheme.borderCream),
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.notifications_none_rounded,
                          size: 40,
                          color: AppTheme.primaryGreen,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'All caught up!',
                          style: AppTheme.playfair(20, color: AppTheme.textPrimary),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Booking confirmations, driver assignments, and invoices appear here first.',
                          textAlign: TextAlign.center,
                          style: AppTheme.nunito(13, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  )
                else
                  ...list.map((raw) {
                    final n = Map<String, dynamic>.from(raw as Map);
                    return _notifCard(n);
                  }),

                const SizedBox(height: 12),
                Text(
                  'Booking updates are delivered here and to your registered email.',
                  style: AppTheme.nunito(12, color: AppTheme.textMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabBtn(String label, bool active, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTheme.nunito(
              13,
              weight: active ? FontWeight.w700 : FontWeight.w500,
              color: active ? AppTheme.primaryGreen : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _notifCard(Map<String, dynamic> n) {
    final type = (n['type'] ?? 'booking').toString().toLowerCase();
    final read = _isRead(n);

    IconData icon = Icons.calendar_today_rounded;
    Color accent = AppTheme.primaryGreen;
    if (type == 'driver') {
      icon = Icons.directions_car_filled_rounded;
      accent = AppTheme.blueInfo;
    } else if (type == 'payment') {
      icon = Icons.receipt_long_rounded;
      accent = AppTheme.goldText;
    } else if (type == 'alert') {
      icon = Icons.warning_amber_rounded;
      accent = AppTheme.textPrimary;
    }

    return GestureDetector(
      onTap: () => _markOneRead(n),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: read ? AppTheme.borderCream : accent.withValues(alpha: 0.4),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 22, color: accent),
                Text(
                  '${_relativeTime(n['createdAt'])}${read ? '' : ' · Unread'}',
                  style: AppTheme.nunito(
                    11,
                    weight: read ? FontWeight.w500 : FontWeight.w700,
                    color: read ? AppTheme.textMuted : accent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              (n['title'] ?? 'Trip Update').toString(),
              style: AppTheme.playfair(20, color: accent),
            ),
            const SizedBox(height: 6),
            Text(
              (n['message'] ?? '').toString(),
              style: AppTheme.nunito(14, color: AppTheme.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
