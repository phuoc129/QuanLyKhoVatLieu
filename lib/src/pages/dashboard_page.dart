import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_toast.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';
import '../widgets/stat_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key, required this.api});

  final WarehouseApi api;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String dateRange = '6months';
  bool showLowStock = false;
  bool isTogglingLowStock = false;
  bool showFilterPanel = false;
  bool showRecentOrders = false;
  bool isTogglingRecentOrders = false;
  final GlobalKey _lowStockPanelKey = GlobalKey();
  final GlobalKey _recentOrdersPanelKey = GlobalKey();

  String selectedReportType = '';
  DateTime? fromDate;
  DateTime? toDate;
  final TextEditingController fromDateController = TextEditingController();
  final TextEditingController toDateController = TextEditingController();

  int totalProducts = 1204;
  int totalOrders = 342;
  int totalShipping = 42;
  int todayRevenue = 12400000;

  static const Map<String, List<_RevenuePoint>> _fallbackRevenueDataByPeriod = {
    '7days': [
      _RevenuePoint('T2', 2500000),
      _RevenuePoint('T3', 3200000),
      _RevenuePoint('T4', 2800000),
      _RevenuePoint('T5', 4100000),
      _RevenuePoint('T6', 3800000),
      _RevenuePoint('T7', 4500000),
      _RevenuePoint('CN', 3900000),
    ],
    '30days': [
      _RevenuePoint('Tuần 1', 18500000),
      _RevenuePoint('Tuần 2', 22000000),
      _RevenuePoint('Tuần 3', 19800000),
      _RevenuePoint('Tuần 4', 24500000),
    ],
    '6months': [
      _RevenuePoint('T1', 45000000),
      _RevenuePoint('T2', 52000000),
      _RevenuePoint('T3', 48000000),
      _RevenuePoint('T4', 61000000),
      _RevenuePoint('T5', 55000000),
      _RevenuePoint('T6', 67000000),
    ],
    '1year': [
      _RevenuePoint('Q1', 145000000),
      _RevenuePoint('Q2', 168000000),
      _RevenuePoint('Q3', 152000000),
      _RevenuePoint('Q4', 187000000),
    ],
  };

  static const List<_LowStockItem> _fallbackLowStockProducts = [
    _LowStockItem('Xi măng PCB40', 45, 100, 'bao', true),
    _LowStockItem('Gạch ống 4 lỗ', 850, 1000, 'viên', false),
    _LowStockItem('Sơn Nippon', 12, 50, 'thùng', true),
    _LowStockItem('Cát xây dựng', 8, 20, 'khối', true),
  ];

  static const List<_RecentOrderItem> _fallbackRecentOrders = [
    _RecentOrderItem(
      code: 'DH001',
      customer: 'Công ty ABC',
      total: 12500000,
      status: 'pending',
      time: '10 phút trước',
    ),
    _RecentOrderItem(
      code: 'DH002',
      customer: 'Công ty DEF',
      total: 8750000,
      status: 'confirmed',
      time: '25 phút trước',
    ),
    _RecentOrderItem(
      code: 'DH003',
      customer: 'Cửa hàng XYZ',
      total: 4200000,
      status: 'completed',
      time: '1 giờ trước',
    ),
    _RecentOrderItem(
      code: 'DH004',
      customer: 'Anh Nguyễn Văn A',
      total: 2100000,
      status: 'confirmed',
      time: '2 giờ trước',
    ),
  ];

  static const List<_ActivityItem> _fallbackActivityItems = [
    _ActivityItem(
      type: 'import',
      title: 'Nhập kho xi măng',
      description: 'Lô hàng #88291 đã về kho Miền Nam',
      time: '12 phút trước',
      status: 'completed',
    ),
    _ActivityItem(
      type: 'staff',
      title: 'Nhân viên mới',
      description: 'Nguyễn Văn A được phân vào bộ phận kho',
      time: '44 phút trước',
      status: 'new',
    ),
    _ActivityItem(
      type: 'order',
      title: 'Đơn hàng lớn',
      description: 'Công ty Xây dựng ABC đặt 500 bao xi măng',
      time: '1 giờ trước',
      status: 'flagged',
    ),
  ];

  late final Map<String, List<_RevenuePoint>> revenueDataByPeriod;
  late List<_LowStockItem> lowStockProducts;
  late List<_RecentOrderItem> recentOrders;
  late List<_ActivityItem> activityItems;

  @override
  void initState() {
    super.initState();
    revenueDataByPeriod = Map<String, List<_RevenuePoint>>.from(
      _fallbackRevenueDataByPeriod,
    );
    lowStockProducts = List<_LowStockItem>.of(_fallbackLowStockProducts);
    recentOrders = List<_RecentOrderItem>.of(_fallbackRecentOrders);
    activityItems = List<_ActivityItem>.of(_fallbackActivityItems);

    _loadDashboard();
  }

  @override
  void dispose() {
    fromDateController.dispose();
    toDateController.dispose();
    super.dispose();
  }

  void _toggleFilterPanel() {
    setState(() => showFilterPanel = !showFilterPanel);
  }

  void _scrollToPanel(GlobalKey panelKey) {
    final panelContext = panelKey.currentContext;
    if (panelContext == null) {
      return;
    }

    Scrollable.ensureVisible(
      panelContext,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
      alignment: 0.04,
    );
  }

  Future<void> _toggleLowStockPanel() async {
    if (isTogglingLowStock) {
      return;
    }

    final shouldOpen = !showLowStock;

    setState(() => isTogglingLowStock = true);
    await Future<void>.delayed(const Duration(seconds: 2));

    if (!mounted) {
      return;
    }

    setState(() {
      showLowStock = shouldOpen;
      isTogglingLowStock = false;
    });

    if (shouldOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToPanel(_lowStockPanelKey);
      });
    }
  }

  Future<void> _toggleRecentOrdersPanel() async {
    if (isTogglingRecentOrders) {
      return;
    }

    final shouldOpen = !showRecentOrders;

    setState(() => isTogglingRecentOrders = true);
    await Future<void>.delayed(const Duration(seconds: 2));

    if (!mounted) {
      return;
    }

    setState(() {
      showRecentOrders = shouldOpen;
      isTogglingRecentOrders = false;
    });

    if (shouldOpen) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToPanel(_recentOrdersPanelKey);
      });
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    if (isError) {
      AppToast.error(context, message);
      return;
    }
    AppToast.info(context, message);
  }

  String _formatPickerDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$month/$day/${date.year}';
  }

  Future<void> _pickFromDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null || !mounted) {
      return;
    }

    setState(() {
      fromDate = picked;
      fromDateController.text = _formatPickerDate(picked);
    });
  }

  Future<void> _pickToDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: toDate ?? fromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked == null || !mounted) {
      return;
    }

    setState(() {
      toDate = picked;
      toDateController.text = _formatPickerDate(picked);
    });
  }

  Future<void> _generateCustomReport() async {
    if (selectedReportType.isEmpty) {
      _showSnack('Vui lòng chọn loại báo cáo.', isError: true);
      return;
    }

    if (fromDate == null || toDate == null) {
      _showSnack('Vui lòng chọn đầy đủ từ ngày và đến ngày.', isError: true);
      return;
    }

    if (fromDate!.isAfter(toDate!)) {
      _showSnack(
        'Khoảng ngày không hợp lệ: từ ngày phải trước đến ngày.',
        isError: true,
      );
      return;
    }

    final totalDays = toDate!.difference(fromDate!).inDays + 1;
    final nextRange = totalDays <= 10
        ? '7days'
        : totalDays <= 45
        ? '30days'
        : totalDays <= 240
        ? '6months'
        : '1year';

    setState(() {
      dateRange = nextRange;
    });

    await _loadRevenuePeriod(nextRange);

    if (!mounted) {
      return;
    }

    _showSnack(
      'Đã tạo báo cáo từ ${_formatPickerDate(fromDate!)} đến ${_formatPickerDate(toDate!)}.',
    );
  }

  void _clearCustomReportFilters() {
    setState(() {
      selectedReportType = '';
      fromDate = null;
      toDate = null;
      fromDateController.clear();
      toDateController.clear();
    });
  }

  Future<void> _loadDashboard() async {
    final summary = await widget.api.fetchDashboardSummary();
    final revenue = await widget.api.fetchDashboardRevenue(dateRange);
    final lowStock = await widget.api.fetchDashboardLowStock();
    final recentOrdersData = await widget.api.fetchDashboardRecentOrders();
    final activities = await widget.api.fetchDashboardActivities();

    if (!mounted) {
      return;
    }

    setState(() {
      totalProducts = widget.api.toInt(
        summary['products'],
        defaultValue: totalProducts,
      );
      totalOrders = widget.api.toInt(
        summary['orders'],
        defaultValue: totalOrders,
      );
      totalShipping = widget.api.toInt(
        summary['shipping'],
        defaultValue: totalShipping,
      );
      todayRevenue = widget.api.toInt(
        summary['todayRevenue'],
        defaultValue: todayRevenue,
      );

      if (revenue.isNotEmpty) {
        revenueDataByPeriod[dateRange] = revenue
            .map(
              (item) => _RevenuePoint(
                widget.api.toStr(item['label']),
                widget.api.toInt(item['value']),
              ),
            )
            .where((item) => item.label.isNotEmpty)
            .toList();
      }

      if (lowStock.isNotEmpty) {
        lowStockProducts = lowStock
            .map(
              (item) => _LowStockItem(
                widget.api.toStr(item['name']),
                widget.api.toInt(item['stock']),
                widget.api.toInt(item['min']),
                widget.api.toStr(item['unit']),
                widget.api.toBool(item['critical']),
              ),
            )
            .where((item) => item.name.isNotEmpty)
            .toList();
      }

      if (recentOrdersData.isNotEmpty) {
        recentOrders = recentOrdersData
            .map(
              (item) => _RecentOrderItem(
                code: widget.api.toStr(item['code']),
                customer: widget.api.toStr(item['customer']),
                total: widget.api.toInt(item['total']),
                status: widget.api.toStr(
                  item['status'],
                  defaultValue: 'pending',
                ),
                time: widget.api.toStr(item['time']),
              ),
            )
            .where((item) => item.code.isNotEmpty)
            .toList();
      }

      if (activities.isNotEmpty) {
        activityItems = activities
            .map(
              (item) => _ActivityItem(
                type: widget.api.toStr(item['type'], defaultValue: 'order'),
                title: widget.api.toStr(item['title']),
                description: widget.api.toStr(item['description']),
                time: widget.api.toStr(item['time']),
                status: widget.api.toStr(item['status'], defaultValue: 'new'),
              ),
            )
            .where((item) => item.title.isNotEmpty)
            .toList();
      }
    });
  }

  Future<void> _loadRevenuePeriod(String period) async {
    final revenue = await widget.api.fetchDashboardRevenue(period);
    if (!mounted) {
      return;
    }

    if (revenue.isEmpty) {
      return;
    }

    setState(() {
      revenueDataByPeriod[period] = revenue
          .map(
            (item) => _RevenuePoint(
              widget.api.toStr(item['label']),
              widget.api.toInt(item['value']),
            ),
          )
          .where((item) => item.label.isNotEmpty)
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentData =
        revenueDataByPeriod[dateRange] ?? const <_RevenuePoint>[];
    final displayedActivities = activityItems;

    final revenuePanel = AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Báo cáo doanh thu',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              SizedBox(
                width: 120,
                child: DropdownButtonFormField<String>(
                  initialValue: dateRange,
                  isDense: true,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(value: '7days', child: Text('7 ngày')),
                    DropdownMenuItem(value: '30days', child: Text('30 ngày')),
                    DropdownMenuItem(value: '6months', child: Text('6 tháng')),
                    DropdownMenuItem(value: '1year', child: Text('1 năm')),
                  ],
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    setState(() {
                      dateRange = value;
                    });
                    _loadRevenuePeriod(value);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(height: 240, child: _RevenueLineChart(data: currentData)),
          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(
                'Tổng doanh thu:',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.mutedForeground,
                ),
              ),
              const Spacer(),
              Text(
                formatMoney(
                  currentData.fold<num>(0, (sum, e) => sum + e.value),
                ),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );

    final activityPanel = AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Hoạt động gần đây',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              TextButton(onPressed: () {}, child: const Text('Xem tất cả')),
            ],
          ),
          const SizedBox(height: 10),
          if (displayedActivities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('Không có hoạt động phù hợp'),
            )
          else
            ...displayedActivities.map(_buildActivityItem),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: 'Dashboard',
          subtitle: 'Tổng quan hệ thống và số liệu quan trọng',
          trailing: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: isTogglingLowStock ? null : _toggleLowStockPanel,
                icon: const Icon(Icons.warning_amber_rounded, size: 18),
                style: OutlinedButton.styleFrom(
                  backgroundColor: showLowStock ? AppColors.warningSoft : null,
                ),
                label: Text(
                  isTogglingLowStock ? 'Đang tải...' : 'Hàng sắp hết',
                ),
              ),
              OutlinedButton.icon(
                onPressed: isTogglingRecentOrders
                    ? null
                    : _toggleRecentOrdersPanel,
                icon: const Icon(Icons.shopping_cart_outlined, size: 18),
                style: OutlinedButton.styleFrom(
                  backgroundColor: showRecentOrders ? AppColors.infoSoft : null,
                ),
                label: Text(
                  isTogglingRecentOrders ? 'Đang tải...' : 'Đơn hàng gần đây',
                ),
              ),
              OutlinedButton(
                onPressed: _loadDashboard,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(40, 40),
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.refresh_rounded, size: 18),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(
          builder: (context, constraints) {
            const spacing = 16.0;
            final maxWidth = constraints.maxWidth;
            final columns = maxWidth >= 1120
                ? 4
                : maxWidth >= 720
                ? 2
                : 1;
            final itemWidth = columns == 1
                ? maxWidth
                : (maxWidth - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: 16,
              children: [
                SizedBox(
                  width: itemWidth,
                  child: StatCard(
                    icon: Icons.inventory_2_outlined,
                    label: 'Sản phẩm',
                    value: formatNumber(totalProducts),
                    trend: 0.4,
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: StatCard(
                    icon: Icons.shopping_cart_outlined,
                    label: 'Đơn hàng',
                    value: formatNumber(totalOrders),
                    status: 'ổn định',
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: StatCard(
                    icon: Icons.local_shipping_outlined,
                    label: 'Đang vận chuyển',
                    value: formatNumber(totalShipping),
                  ),
                ),
                SizedBox(
                  width: itemWidth,
                  child: StatCard(
                    icon: Icons.attach_money_rounded,
                    label: 'Doanh thu hôm nay',
                    value: formatMoney(todayRevenue),
                    trend: 12,
                    iconColor: AppColors.success,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        AppPanel(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 560;
                  final filterButton = ElevatedButton.icon(
                    onPressed: _toggleFilterPanel,
                    icon: Icon(
                      showFilterPanel
                          ? Icons.filter_alt_off_outlined
                          : Icons.filter_alt_outlined,
                      size: 18,
                    ),
                    label: Text(
                      showFilterPanel ? 'Ẩn bộ lọc' : 'Hiển thị bộ lọc',
                    ),
                  );

                  if (compact) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tạo báo cáo tùy chỉnh',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        filterButton,
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Text(
                        'Tạo báo cáo tùy chỉnh',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      filterButton,
                    ],
                  );
                },
              ),
              if (showFilterPanel) ...[
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final fieldWidth = constraints.maxWidth < 1100
                        ? constraints.maxWidth
                        : (constraints.maxWidth - 24) / 3;

                    return Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        SizedBox(
                          width: fieldWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Loại báo cáo'),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                initialValue: selectedReportType.isEmpty
                                    ? null
                                    : selectedReportType,
                                decoration: const InputDecoration(
                                  hintText: 'Chọn loại báo cáo',
                                ),
                                items: const [
                                  DropdownMenuItem(
                                    value: 'revenue',
                                    child: Text('Báo cáo doanh thu'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'inventory',
                                    child: Text('Báo cáo tồn kho'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'orders',
                                    child: Text('Báo cáo đơn hàng'),
                                  ),
                                ],
                                onChanged: (value) {
                                  setState(() {
                                    selectedReportType = value ?? '';
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: fieldWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Từ ngày'),
                              const SizedBox(height: 8),
                              TextField(
                                controller: fromDateController,
                                readOnly: true,
                                onTap: _pickFromDate,
                                decoration: const InputDecoration(
                                  hintText: 'mm/dd/yyyy',
                                  suffixIcon: Icon(
                                    Icons.calendar_today_outlined,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          width: fieldWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Đến ngày'),
                              const SizedBox(height: 8),
                              TextField(
                                controller: toDateController,
                                readOnly: true,
                                onTap: _pickToDate,
                                decoration: const InputDecoration(
                                  hintText: 'mm/dd/yyyy',
                                  suffixIcon: Icon(
                                    Icons.calendar_today_outlined,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: _clearCustomReportFilters,
                      child: const Text('Xóa lọc'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _generateCustomReport,
                      icon: const Icon(Icons.description_outlined, size: 18),
                      label: const Text('Tạo báo cáo'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, constraints) {
            final stacked = constraints.maxWidth < 1100;
            if (stacked) {
              return Column(
                children: [
                  revenuePanel,
                  const SizedBox(height: 16),
                  activityPanel,
                ],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 11, child: revenuePanel),
                const SizedBox(width: 16),
                Expanded(flex: 9, child: activityPanel),
              ],
            );
          },
        ),
        if (showLowStock) ...[
          const SizedBox(height: 16),
          AppPanel(
            key: _lowStockPanelKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sản phẩm sắp hết hàng',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: AppColors.warning),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${lowStockProducts.where((e) => e.critical).length} sản phẩm cần nhập khẩn cấp',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    OutlinedButton(
                      onPressed: isTogglingLowStock
                          ? null
                          : _toggleLowStockPanel,
                      child: Text(isTogglingLowStock ? 'Đang đóng...' : 'Đóng'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...lowStockProducts.map(_buildLowStockItem),
              ],
            ),
          ),
        ],
        if (showRecentOrders) ...[
          const SizedBox(height: 16),
          AppPanel(
            key: _recentOrdersPanelKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Đơn hàng gần đây',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: isTogglingRecentOrders
                          ? null
                          : _toggleRecentOrdersPanel,
                      child: Text(
                        isTogglingRecentOrders ? 'Đang đóng...' : 'Đóng',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (recentOrders.isEmpty)
                  const Text('Không có đơn hàng gần đây')
                else
                  ...recentOrders.map(_buildRecentOrderItem),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLowStockItem(_LowStockItem item) {
    final bg = item.critical ? const Color(0xFFFFF1F3) : AppColors.warningSoft;
    final bd = item.critical
        ? const Color(0xFFFFCAD5)
        : const Color(0xFFFFD6B8);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: bd),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  'Tồn kho: ${item.stock} ${item.unit} / Tối thiểu: ${item.min} ${item.unit}',
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          _pill(
            item.critical ? 'Khẩn cấp' : 'Thấp',
            item.critical ? const Color(0xFFFFE5EB) : const Color(0xFFFFF1E4),
            item.critical ? AppColors.destructive : AppColors.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(_ActivityItem item) {
    final iconData = switch (item.type) {
      'import' => Icons.inventory_2_outlined,
      'staff' => Icons.person_add_alt_1_outlined,
      _ => Icons.shopping_cart_outlined,
    };

    final iconBg = switch (item.type) {
      'import' => const Color(0xFFFFF0DD),
      'staff' => const Color(0xFFEAF2FF),
      _ => const Color(0xFFF2EBFF),
    };

    final iconFg = switch (item.type) {
      'import' => AppColors.warning,
      'staff' => AppColors.primary,
      _ => const Color(0xFF7B3FD6),
    };

    final statusLabel = switch (item.status) {
      'completed' => 'Hoàn thành',
      'new' => 'Mới',
      _ => 'Quan trọng',
    };

    final statusBg = switch (item.status) {
      'completed' => const Color(0xFFEAF8EC),
      'new' => AppColors.infoSoft,
      _ => const Color(0xFFFFF1E5),
    };

    final statusFg = switch (item.status) {
      'completed' => AppColors.success,
      'new' => AppColors.primary,
      _ => AppColors.warning,
    };

    return Container(
      padding: const EdgeInsets.only(bottom: 14, top: 4),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(iconData, color: iconFg, size: 20),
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
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    _pill(statusLabel, statusBg, statusFg),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  item.description,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.time,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentOrderItem(_RecentOrderItem order) {
    final statusLabel = switch (order.status) {
      'pending' => 'Chờ xác nhận',
      'confirmed' => 'Đã xác nhận',
      'completed' => 'Hoàn thành',
      _ => 'Mới',
    };

    final statusBg = switch (order.status) {
      'pending' => const Color(0xFFFFF6DE),
      'confirmed' => AppColors.infoSoft,
      'completed' => const Color(0xFFEAF8EC),
      _ => const Color(0xFFF0F4FF),
    };

    final statusFg = switch (order.status) {
      'pending' => AppColors.warning,
      'confirmed' => AppColors.primary,
      'completed' => AppColors.success,
      _ => AppColors.primary,
    };

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      order.code,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    _pill(statusLabel, statusBg, statusFg),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  order.customer,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  order.time,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            formatMoney(order.total),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _pill(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 11),
      ),
    );
  }
}

class _RevenueLineChart extends StatelessWidget {
  const _RevenueLineChart({required this.data});

  final List<_RevenuePoint> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('Không có dữ liệu'));
    }

    final maxY = data.map((e) => e.value.toDouble()).reduce(math.max);
    final minY = data.map((e) => e.value.toDouble()).reduce(math.min);

    return LineChart(
      LineChartData(
        minY: minY * 0.8,
        maxY: maxY * 1.1,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: (maxY - minY).abs() < 1 ? 1 : (maxY - minY) / 4,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: Color(0xFFF0F0F0), strokeWidth: 1),
          getDrawingVerticalLine: (_) =>
              const FlLine(color: Color(0xFFF0F0F0), strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 42,
              getTitlesWidget: (value, meta) {
                return Text(
                  '${(value / 1000000).toStringAsFixed(0)}M',
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 11,
                  ),
                );
              },
            ),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                if ((value - value.roundToDouble()).abs() > 0.001) {
                  return const SizedBox.shrink();
                }
                final i = value.round();
                if (i < 0 || i >= data.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    data[i].label,
                    style: const TextStyle(
                      color: AppColors.mutedForeground,
                      fontSize: 11,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.card,
            tooltipBorder: const BorderSide(color: AppColors.border),
            getTooltipItems: (spots) {
              return spots
                  .map(
                    (spot) => LineTooltipItem(
                      formatMoney(spot.y.toInt()),
                      const TextStyle(
                        color: AppColors.foreground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  )
                  .toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: List.generate(
              data.length,
              (index) => FlSpot(index.toDouble(), data[index].value.toDouble()),
            ),
            isCurved: true,
            color: AppColors.primary,
            barWidth: 2.5,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 3.5,
                  color: AppColors.primary,
                  strokeColor: AppColors.primary,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RevenuePoint {
  const _RevenuePoint(this.label, this.value);

  final String label;
  final int value;
}

class _LowStockItem {
  const _LowStockItem(
    this.name,
    this.stock,
    this.min,
    this.unit,
    this.critical,
  );

  final String name;
  final int stock;
  final int min;
  final String unit;
  final bool critical;
}

class _ActivityItem {
  const _ActivityItem({
    required this.type,
    required this.title,
    required this.description,
    required this.time,
    required this.status,
  });

  final String type;
  final String title;
  final String description;
  final String time;
  final String status;
}

class _RecentOrderItem {
  const _RecentOrderItem({
    required this.code,
    required this.customer,
    required this.total,
    required this.status,
    required this.time,
  });

  final String code;
  final String customer;
  final int total;
  final String status;
  final String time;
}
