import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';

class HeaderProfileChip extends StatelessWidget {
  final String name;
  final String roleLabel;
  final Color accentColor;
  final VoidCallback? onTap;
  final Key? chipKey;

  const HeaderProfileChip({
    super.key,
    required this.name,
    required this.roleLabel,
    this.accentColor = AppColors.primary,
    this.onTap,
    this.chipKey,
  });

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final displayName = name.trim().isNotEmpty ? name.trim() : roleLabel;
    return GestureDetector(
      key: chipKey,
      onTap: onTap,
      child: Container(
        height: 40,
        padding: const EdgeInsets.fromLTRB(6, 4, 10, 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderSubtle),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1F1D1A).withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.25),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                _initials,
                style: TextStyle(
                  color: accentColor,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 7),
            Flexible(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                    ),
                  ),
                  Text(
                    roleLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HeaderNotificationBell extends StatelessWidget {
  final int unreadCount;
  final VoidCallback onTap;
  final Color accentColor;
  final Key? bellKey;

  const HeaderNotificationBell({
    super.key,
    required this.unreadCount,
    required this.onTap,
    this.accentColor = AppColors.primary,
    this.bellKey,
  });

  @override
  Widget build(BuildContext context) {
    final hasAlert = unreadCount > 0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        key: bellKey,
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: hasAlert ? accentColor.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasAlert ? accentColor : AppColors.borderSubtle,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1F1D1A).withValues(alpha: 0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Icon(
              hasAlert
                  ? Icons.notifications_active_rounded
                  : Icons.notifications_none_rounded,
              size: 20,
              color: hasAlert ? accentColor : AppColors.textPrimary,
            ),
            if (hasAlert)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1.5,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      height: 1.1,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

void showNotificationsPopup({
  required BuildContext context,
  required AppState appState,
  required String title,
  Key? popupKey,
  Color accentColor = AppColors.primary,
  String? Function(String category)? actionLabelForCategory,
  void Function(String category)? onActionCategory,
}) {
  showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (dialogCtx, _, _) => _NotificationsPopupDialog(
      appState: appState,
      title: title,
      popupKey: popupKey,
      accentColor: accentColor,
      actionLabelForCategory: actionLabelForCategory,
      onActionCategory: (category) {
        Navigator.of(dialogCtx).pop();
        onActionCategory?.call(category);
      },
    ),
    transitionBuilder: (_, anim, _, child) {
      final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: anim,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.94, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _NotificationsPopupDialog extends StatefulWidget {
  final AppState appState;
  final String title;
  final Key? popupKey;
  final Color accentColor;
  final String? Function(String category)? actionLabelForCategory;
  final void Function(String category) onActionCategory;

  const _NotificationsPopupDialog({
    required this.appState,
    required this.title,
    required this.popupKey,
    required this.accentColor,
    required this.actionLabelForCategory,
    required this.onActionCategory,
  });

  @override
  State<_NotificationsPopupDialog> createState() =>
      _NotificationsPopupDialogState();
}

class _NotificationsPopupDialogState extends State<_NotificationsPopupDialog> {
  bool _onlyUnread = false;
  final Set<String> _expandedIds = <String>{};

  Color _colorFor(NotificationSeverity severity) {
    switch (severity) {
      case NotificationSeverity.success:
        return AppColors.emerald;
      case NotificationSeverity.warning:
        return AppColors.amber;
      case NotificationSeverity.danger:
        return AppColors.danger;
      case NotificationSeverity.info:
        return widget.accentColor;
    }
  }

  IconData _iconFor(String category) {
    switch (category) {
      case 'Order':
        return Icons.local_taxi_rounded;
      case 'Keuangan':
        return Icons.account_balance_wallet_rounded;
      case 'Sanksi':
      case 'Keamanan':
        return Icons.gpp_bad_rounded;
      case 'Penilaian':
        return Icons.star_rounded;
      case 'Rapor':
        return Icons.assignment_turned_in_rounded;
      case 'Audit':
        return Icons.how_to_reg_rounded;
      default:
        return Icons.notifications_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.appState.currentNotifications;
    final unreadCount = widget.appState.unreadNotificationCount;
    final visible =
        _onlyUnread ? all.where((n) => !n.isRead).toList() : all;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 404,
          maxHeight: MediaQuery.of(context).size.height * 0.80,
        ),
        child: Material(
          color: Colors.transparent,
          child: Container(
            key: widget.popupKey ?? const ValueKey('app-notifications-popup'),
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.borderSubtle),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.20),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: widget.accentColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          Icons.notifications_active_rounded,
                          color: widget.accentColor,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              unreadCount > 0
                                  ? '$unreadCount notifikasi belum dibaca'
                                  : 'Semua notifikasi telah dibaca',
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        key: const ValueKey('notif-popup-close'),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.textMuted,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _FilterChip(
                          chipKey: const ValueKey('notif-filter-all'),
                          label: 'Semua (${all.length})',
                          selected: !_onlyUnread,
                          accentColor: widget.accentColor,
                          onTap: () => setState(() => _onlyUnread = false),
                        ),
                        _FilterChip(
                          chipKey: const ValueKey('notif-filter-unread'),
                          label: 'Belum Dibaca ($unreadCount)',
                          selected: _onlyUnread,
                          accentColor: widget.accentColor,
                          onTap: () => setState(() => _onlyUnread = true),
                        ),
                        if (unreadCount > 0)
                          TextButton(
                            key: const ValueKey('notif-mark-all-read'),
                            onPressed: () {
                              widget.appState.markAllNotificationsRead();
                              setState(() {});
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: widget.accentColor,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text(
                              'Tandai Dibaca',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const Divider(height: 1, color: AppColors.borderSubtle),
                Flexible(
                  child: visible.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 28,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.mark_email_read_outlined,
                                color: AppColors.textMuted,
                                size: 34,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _onlyUnread
                                    ? 'Tidak ada notifikasi belum dibaca.'
                                    : 'Belum ada notifikasi aktivitas.',
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.all(14),
                          itemCount: visible.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final n = visible[idx];
                            final tint = _colorFor(n.severity);
                            final isUnread = !n.isRead;
                            final isExpanded = _expandedIds.contains(n.id);
                            final actionLabel = widget.actionLabelForCategory
                                ?.call(n.category);
                            return InkWell(
                              key: ValueKey('notif-item-${n.id}'),
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                widget.appState.markNotificationRead(n.id);
                                setState(() {
                                  if (isExpanded) {
                                    _expandedIds.remove(n.id);
                                  } else {
                                    _expandedIds.add(n.id);
                                  }
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: isExpanded ? 12 : 10,
                                ),
                                decoration: BoxDecoration(
                                  color: isUnread
                                      ? tint.withValues(alpha: 0.13)
                                      : AppColors.backgroundAlt,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: isUnread
                                        ? tint.withValues(alpha: 0.72)
                                        : AppColors.borderSubtle,
                                    width: isUnread ? 1.3 : 1.0,
                                  ),
                                  boxShadow: isUnread
                                      ? [
                                          BoxShadow(
                                            color: tint.withValues(alpha: 0.14),
                                            blurRadius: 8,
                                            offset: const Offset(0, 2),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Row(
                                  crossAxisAlignment: isExpanded
                                      ? CrossAxisAlignment.start
                                      : CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: isUnread
                                            ? tint
                                            : AppColors.textMuted
                                                .withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        _iconFor(n.category),
                                        color: isUnread
                                            ? Colors.white
                                            : AppColors.textMuted
                                                .withValues(alpha: 0.70),
                                        size: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 6,
                                                  vertical: 2,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isUnread
                                                      ? tint
                                                      : AppColors.textMuted
                                                          .withValues(
                                                              alpha: 0.12),
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                ),
                                                child: Text(
                                                  n.category,
                                                  style: TextStyle(
                                                    color: isUnread
                                                        ? Colors.white
                                                        : AppColors.textMuted,
                                                    fontSize: 9.5,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 6),
                                              Expanded(
                                                child: Text(
                                                  n.formattedDateTime,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: isUnread
                                                        ? AppColors
                                                            .textSecondary
                                                        : AppColors.textMuted
                                                            .withValues(
                                                                alpha: 0.78),
                                                    fontSize: 10,
                                                    fontWeight: isUnread
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                  ),
                                                ),
                                              ),
                                              Icon(
                                                isExpanded
                                                    ? Icons
                                                        .keyboard_arrow_up_rounded
                                                    : Icons
                                                        .keyboard_arrow_down_rounded,
                                                size: 18,
                                                color: isUnread
                                                    ? tint
                                                    : AppColors.textMuted,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            n.title,
                                            maxLines: isExpanded ? null : 2,
                                            overflow: isExpanded
                                                ? TextOverflow.visible
                                                : TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: isUnread
                                                  ? AppColors.textPrimary
                                                  : AppColors.textSecondary,
                                              fontSize: 12.5,
                                              fontWeight: isUnread
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                            ),
                                          ),
                                          if (isExpanded) ...[
                                            const SizedBox(height: 6),
                                            Text(
                                              n.message,
                                              style: TextStyle(
                                                color: isUnread
                                                    ? AppColors.textPrimary
                                                    : AppColors.textSecondary,
                                                fontSize: 11.5,
                                                height: 1.4,
                                              ),
                                            ),
                                            if (actionLabel != null) ...[
                                              const SizedBox(height: 8),
                                              Align(
                                                alignment:
                                                    Alignment.centerRight,
                                                child: TextButton.icon(
                                                  key: ValueKey(
                                                    'notif-action-${n.id}',
                                                  ),
                                                  onPressed: () =>
                                                      widget.onActionCategory(
                                                    n.category,
                                                  ),
                                                  style: TextButton.styleFrom(
                                                    foregroundColor: tint,
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 10,
                                                      vertical: 4,
                                                    ),
                                                    minimumSize: Size.zero,
                                                    tapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                  ),
                                                  icon: const Icon(
                                                    Icons.arrow_forward_rounded,
                                                    size: 14,
                                                  ),
                                                  label: Text(
                                                    actionLabel,
                                                    style: const TextStyle(
                                                      fontSize: 11,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final Key? chipKey;
  final String label;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;

  const _FilterChip({
    this.chipKey,
    required this.label,
    required this.selected,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: chipKey,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? accentColor : AppColors.backgroundAlt,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
