import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_toast.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, required this.api, this.onUnreadChanged});

  final WarehouseApi api;
  final ValueChanged<int>? onUnreadChanged;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  String tab = 'all';
  int currentPage = 1;
  static const int itemsPerPage = 5;

  static final List<_NotificationItem> _fallbackNotifications = [
    _NotificationItem(
      id: 1,
      type: 'order',
      title: 'Đơn hàng mới #DH005',
      message: 'Công ty TNHH ABC vừa đặt đơn hàng mới trị giá 15,000,000đ',
      time: '5 phút trước',
      read: false,
    ),
    _NotificationItem(
      id: 2,
      type: 'stock',
      title: 'Cảnh báo tồn kho',
      message: 'Sắt thép D10 sắp hết hàng (chỉ còn 50 cây)',
      time: '15 phút trước',
      read: false,
    ),
    _NotificationItem(
      id: 3,
      type: 'shipping',
      title: 'Giao hàng thành công',
      message: 'Đơn hàng DH003 đã được giao đến Công trường Tân Bình',
      time: '1 giờ trước',
      read: true,
    ),
    _NotificationItem(
      id: 4,
      type: 'product',
      title: 'Sản phẩm mới',
      message: 'Đã thêm sản phẩm Gạch men 80x80 vào hệ thống',
      time: '2 giờ trước',
      read: true,
    ),
    _NotificationItem(
      id: 5,
      type: 'order',
      title: 'Đơn hàng đã xác nhận',
      message: 'Đơn hàng DH004 đã được xác nhận và đang chuẩn bị',
      time: '3 giờ trước',
      read: true,
    ),
    _NotificationItem(
      id: 6,
      type: 'stock',
      title: 'Nhập kho thành công',
      message: 'Phiếu nhập NK003 - 500 bao xi măng đã về kho A',
      time: '5 giờ trước',
      read: true,
    ),
  ];

  late List<_NotificationItem> notifications;

  @override
  void initState() {
    super.initState();
    notifications = List<_NotificationItem>.of(_fallbackNotifications);
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final response = await widget.api.fetchNotifications();
    final mapped = response
        .map(_NotificationItem.fromMap)
        .where((item) => item.title.isNotEmpty)
        .toList();

    if (!mounted) {
      return;
    }

    setState(() {
      if (mapped.isNotEmpty) {
        notifications = mapped;
      }
      currentPage = 1;
    });

    _emitUnreadChanged();
  }

  void _emitUnreadChanged() {
    final unread = notifications.where((item) => !item.read).length;
    widget.onUnreadChanged?.call(unread);
  }

  @override
  Widget build(BuildContext context) {
    final unread = notifications.where((n) => !n.read).length;
    final filtered = notifications.where((item) {
      if (tab == 'all') return true;
      if (tab == 'unread') return !item.read;
      return item.type == tab;
    }).toList();

    final totalPages = (filtered.length / itemsPerPage).ceil().clamp(1, 999);
    if (currentPage > totalPages) {
      currentPage = totalPages;
    }
    final pageData = filtered
        .skip((currentPage - 1) * itemsPerPage)
        .take(itemsPerPage)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: 'Thông báo',
          subtitle: unread > 0
              ? 'Bạn có $unread thông báo chưa đọc'
              : 'Không có thông báo mới',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (unread > 0)
                OutlinedButton(
                  onPressed: _markAllRead,
                  child: const Text('Đánh dấu tất cả đã đọc'),
                ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: _clearAll,
                child: const Text('Xóa tất cả'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _tabButton('all', 'Tất cả', notifications.length),
            _tabButton('unread', 'Chưa đọc', unread),
            _tabButton('order', 'Đơn hàng', null),
            _tabButton('stock', 'Kho hàng', null),
            _tabButton('shipping', 'Vận chuyển', null),
          ],
        ),
        const SizedBox(height: 12),
        if (pageData.isEmpty)
          AppPanel(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Column(
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    size: 48,
                    color: AppColors.mutedForeground,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Không có thông báo',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tab == 'unread'
                        ? 'Bạn đã đọc hết tất cả thông báo'
                        : 'Chưa có thông báo nào trong mục này',
                    style: const TextStyle(color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),
          )
        else ...[
          ...pageData.map(_notificationCard),
          const SizedBox(height: 10),
          AppPanel(
            child: Row(
              children: [
                Text(
                  'Hiển thị ${(currentPage - 1) * itemsPerPage + 1} đến ${(currentPage - 1) * itemsPerPage + pageData.length} trong tổng số ${filtered.length} mục',
                  style: const TextStyle(color: AppColors.mutedForeground),
                ),
                const Spacer(),
                _Pagination(
                  currentPage: currentPage,
                  totalPages: totalPages,
                  onChanged: (value) => setState(() => currentPage = value),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _tabButton(String value, String label, int? badge) {
    final selected = tab == value;

    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => setState(() {
        tab = value;
        currentPage = 1;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? AppColors.primaryForeground
                    : AppColors.foreground,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                decoration: BoxDecoration(
                  color: selected ? Colors.white24 : const Color(0xFFF0F1F4),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '$badge',
                  style: TextStyle(
                    color: selected
                        ? AppColors.primaryForeground
                        : AppColors.foreground,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _notificationCard(_NotificationItem item) {
    final iconData = switch (item.type) {
      'order' => Icons.shopping_cart_outlined,
      'stock' => Icons.warning_amber_rounded,
      'shipping' => Icons.local_shipping_outlined,
      _ => Icons.inventory_2_outlined,
    };

    final (iconBg, iconColor) = switch (item.type) {
      'order' => (AppColors.infoSoft, AppColors.primary),
      'stock' => (const Color(0xFFFFF1E5), AppColors.warning),
      'shipping' => (const Color(0xFFEAF8EC), AppColors.success),
      _ => (const Color(0xFFF2EBFF), const Color(0xFF7B3FD6)),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppPanel(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(iconData, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            fontWeight: item.read
                                ? FontWeight.w600
                                : FontWeight.w700,
                          ),
                        ),
                      ),
                      if (!item.read)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                      const SizedBox(width: 6),
                      IconButton(
                        onPressed: () => _deleteNotification(item),
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ],
                  ),
                  Text(
                    item.message,
                    style: const TextStyle(color: AppColors.mutedForeground),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        item.time,
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 12,
                        ),
                      ),
                      const Spacer(),
                      if (!item.read)
                        TextButton(
                          onPressed: () => _markRead(item),
                          child: const Text('Đánh dấu đã đọc'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _markRead(_NotificationItem item) async {
    final ok = await widget.api.markNotificationRead(item.id);
    if (!mounted) {
      return;
    }

    if (!ok) {
      AppToast.error(context, 'Không thể cập nhật thông báo.');
      return;
    }

    setState(() {
      notifications = notifications
          .map((it) => it.id == item.id ? it.copyWith(read: true) : it)
          .toList();
    });
    _emitUnreadChanged();
  }

  Future<void> _markAllRead() async {
    final ok = await widget.api.markAllNotificationsRead();
    if (!mounted) {
      return;
    }

    if (!ok) {
      AppToast.error(context, 'Không thể đánh dấu tất cả đã đọc.');
      return;
    }

    setState(() {
      notifications = notifications
          .map((item) => item.copyWith(read: true))
          .toList();
    });
    _emitUnreadChanged();
  }

  Future<void> _deleteNotification(_NotificationItem item) async {
    final ok = await widget.api.deleteNotification(item.id);
    if (!mounted) {
      return;
    }

    if (!ok) {
      AppToast.error(context, 'Không thể xóa thông báo.');
      return;
    }

    setState(() {
      notifications.removeWhere((it) => it.id == item.id);
    });
    _emitUnreadChanged();
  }

  Future<void> _clearAll() async {
    final ok = await widget.api.clearNotifications();
    if (!mounted) {
      return;
    }

    if (!ok) {
      AppToast.error(context, 'Không thể xóa danh sách thông báo.');
      return;
    }

    setState(() {
      notifications = <_NotificationItem>[];
      currentPage = 1;
    });
    _emitUnreadChanged();
  }
}

class _Pagination extends StatelessWidget {
  const _Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.onChanged,
  });

  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        OutlinedButton(
          onPressed: currentPage > 1 ? () => onChanged(currentPage - 1) : null,
          child: const Text('Trước'),
        ),
        const SizedBox(width: 8),
        for (var page = 1; page <= totalPages && page <= 3; page++)
          InkWell(
            onTap: () => onChanged(page),
            child: Container(
              width: 34,
              height: 34,
              margin: const EdgeInsets.only(right: 6),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: page == currentPage
                    ? AppColors.primary
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                '$page',
                style: TextStyle(
                  color: page == currentPage
                      ? AppColors.primaryForeground
                      : AppColors.foreground,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        OutlinedButton(
          onPressed: currentPage < totalPages
              ? () => onChanged(currentPage + 1)
              : null,
          child: const Text('Sau'),
        ),
      ],
    );
  }
}

class _NotificationItem {
  const _NotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.time,
    required this.read,
  });

  factory _NotificationItem.fromMap(Map<String, dynamic> map) {
    return _NotificationItem(
      id: map['id'] is int
          ? map['id'] as int
          : int.tryParse('${map['id']}') ?? 0,
      type: (map['type'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      message: (map['message'] ?? '').toString(),
      time: (map['time'] ?? map['createdAt'] ?? '').toString(),
      read:
          map['read'] == true ||
          map['read'] == 1 ||
          map['read'] == '1' ||
          map['read'] == 'true',
    );
  }

  _NotificationItem copyWith({
    int? id,
    String? type,
    String? title,
    String? message,
    String? time,
    bool? read,
  }) {
    return _NotificationItem(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      time: time ?? this.time,
      read: read ?? this.read,
    );
  }

  final int id;
  final String type;
  final String title;
  final String message;
  final String time;
  final bool read;
}
