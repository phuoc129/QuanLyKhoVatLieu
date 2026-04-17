import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key, required this.api});

  final WarehouseApi api;

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String selectedType = '';
  String selectedPeriod = '';
  bool showResult = false;
  bool isGenerating = false;

  static const Map<String, List<_ChartValue>> _fallbackRevenueDataByPeriod = {
    'today': [
      _ChartValue('08:00', 500000),
      _ChartValue('10:00', 800000),
      _ChartValue('12:00', 500000),
      _ChartValue('14:00', 900000),
      _ChartValue('16:00', 1100000),
    ],
    'week': [
      _ChartValue('08/04', 3400000),
      _ChartValue('09/04', 3100000),
      _ChartValue('10/04', 3700000),
      _ChartValue('11/04', 4200000),
      _ChartValue('12/04', 3900000),
      _ChartValue('13/04', 4600000),
      _ChartValue('14/04', 4100000),
    ],
    'month': [
      _ChartValue('Tuần 1', 18500000),
      _ChartValue('Tuần 2', 22000000),
      _ChartValue('Tuần 3', 19800000),
      _ChartValue('Tuần 4', 24500000),
    ],
    'quarter': [
      _ChartValue('Tháng 1', 65000000),
      _ChartValue('Tháng 2', 72000000),
      _ChartValue('Tháng 3', 68000000),
    ],
    'year': [
      _ChartValue('T1', 145000000),
      _ChartValue('T2', 168000000),
      _ChartValue('T3', 152000000),
      _ChartValue('T4', 187000000),
      _ChartValue('T5', 175000000),
      _ChartValue('T6', 195000000),
      _ChartValue('T7', 182000000),
      _ChartValue('T8', 198000000),
      _ChartValue('T9', 185000000),
      _ChartValue('T10', 205000000),
      _ChartValue('T11', 192000000),
      _ChartValue('T12', 215000000),
    ],
    'custom': [
      _ChartValue('01/04', 3500000),
      _ChartValue('05/04', 4200000),
      _ChartValue('10/04', 3800000),
      _ChartValue('14/04', 4500000),
    ],
  };

  static const List<_ChartValue> _fallbackInventoryData = [
    _ChartValue('Xi măng', 1200),
    _ChartValue('Gạch', 5000),
    _ChartValue('Sắt thép', 300),
    _ChartValue('Cát đá', 50),
    _ChartValue('Sơn', 450),
  ];

  static const List<_OrderReportRow> _fallbackOrderRows = [
    _OrderReportRow(
      'ORD-001',
      'Nguyễn Văn A',
      '14/04/2026',
      1500000,
      'completed',
    ),
    _OrderReportRow(
      'ORD-002',
      'Trần Thị B',
      '14/04/2026',
      2200000,
      'completed',
    ),
    _OrderReportRow('ORD-003', 'Lê Văn C', '13/04/2026', 800000, 'pending'),
    _OrderReportRow(
      'ORD-004',
      'Phạm Thị D',
      '13/04/2026',
      4500000,
      'completed',
    ),
    _OrderReportRow(
      'ORD-005',
      'Hoàng Văn E',
      '12/04/2026',
      500000,
      'cancelled',
    ),
  ];

  static const List<_InOutRow> _fallbackInOutRows = [
    _InOutRow(
      'PN-001',
      'import',
      'Xi măng PCB40',
      500,
      '14/04/2026',
      'Kho Miền Nam',
    ),
    _InOutRow(
      'PX-002',
      'export',
      'Gạch ống 4 lỗ',
      2000,
      '14/04/2026',
      'Kho Miền Bắc',
    ),
    _InOutRow(
      'PN-003',
      'import',
      'Sắt thép D10',
      150,
      '13/04/2026',
      'Kho Miền Nam',
    ),
    _InOutRow(
      'PX-004',
      'export',
      'Cát xây dựng',
      20,
      '13/04/2026',
      'Kho Miền Trung',
    ),
    _InOutRow(
      'PN-005',
      'import',
      'Sơn Nippon',
      80,
      '12/04/2026',
      'Kho Miền Bắc',
    ),
  ];

  late Map<String, List<_ChartValue>> revenueDataByPeriod;
  late List<_ChartValue> inventoryData;
  late List<_OrderReportRow> orderRows;
  late List<_InOutRow> inOutRows;

  @override
  void initState() {
    super.initState();
    revenueDataByPeriod = Map<String, List<_ChartValue>>.from(
      _fallbackRevenueDataByPeriod,
    );
    inventoryData = List<_ChartValue>.of(_fallbackInventoryData);
    orderRows = List<_OrderReportRow>.of(_fallbackOrderRows);
    inOutRows = List<_InOutRow>.of(_fallbackInOutRows);
  }

  Future<void> _generateReport() async {
    setState(() => isGenerating = true);

    if (selectedType == 'revenue') {
      final response = await widget.api.fetchRevenueReport(selectedPeriod);
      final mapped = response
          .map(_ChartValue.fromMap)
          .where((item) => item.label.isNotEmpty)
          .toList();
      if (mapped.isNotEmpty) {
        revenueDataByPeriod[selectedPeriod] = mapped;
      }
    } else if (selectedType == 'inventory') {
      final response = await widget.api.fetchInventoryReport(selectedPeriod);
      final mapped = response
          .map(_ChartValue.fromMap)
          .where((item) => item.label.isNotEmpty)
          .toList();
      if (mapped.isNotEmpty) {
        inventoryData = mapped;
      }
    } else if (selectedType == 'orders') {
      final response = await widget.api.fetchOrdersReport(selectedPeriod);
      final mapped = response
          .map(_OrderReportRow.fromMap)
          .where((item) => item.id.isNotEmpty)
          .toList();
      if (mapped.isNotEmpty) {
        orderRows = mapped;
      }
    } else if (selectedType == 'inout') {
      final response = await widget.api.fetchInOutReport(selectedPeriod);
      final mapped = response
          .map(_InOutRow.fromMap)
          .where((item) => item.id.isNotEmpty)
          .toList();
      if (mapped.isNotEmpty) {
        inOutRows = mapped;
      }
    }

    if (!mounted) {
      return;
    }

    setState(() {
      isGenerating = false;
      showResult = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const PageHeader(
          title: 'Báo cáo và thống kê',
          subtitle: 'Tạo và xem các báo cáo hệ thống',
        ),
        const SizedBox(height: 16),
        AppPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tạo báo cáo mới',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedType.isEmpty ? null : selectedType,
                      decoration: const InputDecoration(
                        labelText: 'Loại báo cáo',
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
                          value: 'inout',
                          child: Text('Báo cáo nhập xuất'),
                        ),
                        DropdownMenuItem(
                          value: 'orders',
                          child: Text('Báo cáo đơn hàng'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => selectedType = value ?? '');
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedPeriod.isEmpty
                          ? null
                          : selectedPeriod,
                      decoration: const InputDecoration(
                        labelText: 'Khoảng thời gian',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'today',
                          child: Text('Hôm nay'),
                        ),
                        DropdownMenuItem(
                          value: 'week',
                          child: Text('Tuần này'),
                        ),
                        DropdownMenuItem(
                          value: 'month',
                          child: Text('Tháng này'),
                        ),
                        DropdownMenuItem(
                          value: 'quarter',
                          child: Text('Quý này'),
                        ),
                        DropdownMenuItem(value: 'year', child: Text('Năm này')),
                        DropdownMenuItem(
                          value: 'custom',
                          child: Text('Tùy chọn...'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() => selectedPeriod = value ?? '');
                      },
                    ),
                  ),
                ],
              ),
              if (selectedPeriod == 'custom') ...[
                const SizedBox(height: 10),
                Row(
                  children: const [
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(labelText: 'Từ ngày'),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        decoration: InputDecoration(labelText: 'Đến ngày'),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed:
                    (selectedType.isNotEmpty &&
                        selectedPeriod.isNotEmpty &&
                        !isGenerating)
                    ? _generateReport
                    : null,
                icon: const Icon(Icons.article_outlined, size: 18),
                label: Text(isGenerating ? 'Dang tao...' : 'Tạo báo cáo'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (!showResult)
          _ReportTypeCards()
        else
          _ReportResult(
            type: selectedType,
            period: selectedPeriod,
            revenueDataByPeriod: revenueDataByPeriod,
            inventoryData: inventoryData,
            orderRows: orderRows,
            inOutRows: inOutRows,
            onDownload: () {},
          ),
      ],
    );
  }
}

class _ReportTypeCards extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cards = const [
      _TypeCard(
        Icons.trending_up_rounded,
        'Báo cáo doanh thu',
        'Thống kê doanh thu theo thời gian',
      ),
      _TypeCard(
        Icons.inventory_2_outlined,
        'Báo cáo tồn kho',
        'Tình hình tồn kho hiện tại',
      ),
      _TypeCard(
        Icons.warehouse_outlined,
        'Báo cáo nhập xuất',
        'Chi tiết phiếu nhập xuất kho',
      ),
      _TypeCard(
        Icons.shopping_cart_outlined,
        'Báo cáo đơn hàng',
        'Thống kê đơn hàng theo trạng thái',
      ),
    ];

    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1300 ? 2 : 1;

    return GridView.builder(
      itemCount: cards.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: columns == 1 ? 3.4 : 2.8,
      ),
      itemBuilder: (context, index) {
        final card = cards[index];
        return AppPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.infoSoft,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(card.icon, color: AppColors.primary),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {},
                    icon: const Icon(Icons.download_rounded, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                card.title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                card.description,
                style: const TextStyle(color: AppColors.mutedForeground),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ReportResult extends StatelessWidget {
  const _ReportResult({
    required this.type,
    required this.period,
    required this.revenueDataByPeriod,
    required this.inventoryData,
    required this.orderRows,
    required this.inOutRows,
    required this.onDownload,
  });

  final String type;
  final String period;
  final Map<String, List<_ChartValue>> revenueDataByPeriod;
  final List<_ChartValue> inventoryData;
  final List<_OrderReportRow> orderRows;
  final List<_InOutRow> inOutRows;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final title = switch (type) {
      'revenue' => 'Báo cáo doanh thu',
      'inventory' => 'Báo cáo tồn kho',
      'inout' => 'Báo cáo nhập xuất',
      'orders' => 'Báo cáo đơn hàng',
      _ => 'Báo cáo',
    };

    return AppPanel(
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
                      title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Kỳ báo cáo: ${_periodLabel(period)}',
                      style: const TextStyle(color: AppColors.mutedForeground),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: onDownload,
                icon: const Icon(Icons.download_rounded, size: 18),
                label: const Text('Tải xuống'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (type == 'revenue') _revenue(context),
          if (type == 'inventory') _inventory(context),
          if (type == 'orders') _orders(context),
          if (type == 'inout') _inOut(context),
        ],
      ),
    );
  }

  Widget _revenue(BuildContext context) {
    final data =
        revenueDataByPeriod[period] ??
        revenueDataByPeriod['week'] ??
        const <_ChartValue>[];
    final total = data.fold<int>(0, (sum, item) => sum + item.value);
    final average = data.isEmpty ? 0 : (total / data.length).round();
    final maxValue = data.isEmpty
        ? 0
        : data.map((e) => e.value).reduce(math.max);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _metricCard(
                'Tổng doanh thu',
                formatMoney(total),
                AppColors.infoSoft,
                AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(
                'Trung bình',
                formatMoney(average),
                const Color(0xFFEAF8EC),
                AppColors.success,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(
                'Cao nhất',
                formatMoney(maxValue),
                const Color(0xFFFFF1E5),
                AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(height: 300, child: _LineChart(data: data)),
      ],
    );
  }

  Widget _inventory(BuildContext context) {
    final total = inventoryData.fold<int>(0, (sum, item) => sum + item.value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _metricCard(
                'Tổng sản phẩm',
                formatNumber(total),
                AppColors.infoSoft,
                AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(
                'Danh mục',
                '5',
                const Color(0xFFEAF8EC),
                AppColors.success,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(
                'Sắp hết hàng',
                '1',
                const Color(0xFFFFF1E5),
                AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(height: 300, child: _BarChart(data: inventoryData)),
      ],
    );
  }

  Widget _orders(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _metricCard(
                'Tổng số đơn hàng',
                '124',
                AppColors.infoSoft,
                AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(
                'Hoàn thành',
                '110',
                const Color(0xFFEAF8EC),
                AppColors.success,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(
                'Đã hủy',
                '4',
                const Color(0xFFFFE9EE),
                AppColors.destructive,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Mã đơn')),
                    DataColumn(label: Text('Khách hàng')),
                    DataColumn(label: Text('Ngày')),
                    DataColumn(label: Text('Tổng tiền')),
                    DataColumn(label: Text('Trạng thái')),
                  ],
                  rows: orderRows
                      .map(
                        (item) => DataRow(
                          cells: [
                            DataCell(
                              Text(
                                item.id,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(Text(item.customer)),
                            DataCell(Text(item.date)),
                            DataCell(
                              Text(
                                formatMoney(item.total),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(_status(item.status)),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        const Center(
          child: Text(
            'Hiển thị 5 đơn hàng gần nhất trong kỳ báo cáo',
            style: TextStyle(color: AppColors.mutedForeground, fontSize: 12),
          ),
        ),
      ],
    );
  }

  Widget _inOut(BuildContext context) {
    final importCount = inOutRows.where((e) => e.type == 'import').length;
    final exportCount = inOutRows.length - importCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _metricCard(
                'Tổng phiếu',
                '${inOutRows.length}',
                AppColors.infoSoft,
                AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(
                'Phiếu nhập',
                '$importCount',
                const Color(0xFFEAF8EC),
                AppColors.success,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _metricCard(
                'Phiếu xuất',
                '$exportCount',
                const Color(0xFFFFF1E5),
                AppColors.warning,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: constraints.maxWidth),
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Mã phiếu')),
                    DataColumn(label: Text('Loại')),
                    DataColumn(label: Text('Sản phẩm')),
                    DataColumn(label: Text('Số lượng')),
                    DataColumn(label: Text('Ngày')),
                    DataColumn(label: Text('Kho')),
                  ],
                  rows: inOutRows
                      .map(
                        (item) => DataRow(
                          cells: [
                            DataCell(
                              Text(
                                item.id,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            DataCell(
                              item.type == 'import'
                                  ? _status('completed')
                                  : _status('pending'),
                            ),
                            DataCell(Text(item.product)),
                            DataCell(Text(formatNumber(item.quantity))),
                            DataCell(Text(item.date)),
                            DataCell(Text(item.warehouse)),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _metricCard(String title, String value, Color bg, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: AppColors.mutedForeground)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _status(String status) {
    final (label, bg, fg) = switch (status) {
      'completed' => ('Hoàn thành', const Color(0xFFEAF8EC), AppColors.success),
      'pending' => ('Chờ xử lý', const Color(0xFFFFF1E5), AppColors.warning),
      _ => ('Đã hủy', const Color(0xFFFFE9EE), AppColors.destructive),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }

  static String _periodLabel(String value) {
    return switch (value) {
      'today' => 'Hôm nay',
      'week' => 'Tuần này',
      'month' => 'Tháng này',
      'quarter' => 'Quý này',
      'year' => 'Năm này',
      'custom' => 'Tùy chọn',
      _ => 'Tuần này',
    };
  }
}

class _LineChart extends StatelessWidget {
  const _LineChart({required this.data});

  final List<_ChartValue> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('Không có dữ liệu'));
    }

    final minY = data.map((e) => e.value.toDouble()).reduce(math.min);
    final maxY = data.map((e) => e.value.toDouble()).reduce(math.max);

    return LineChart(
      LineChartData(
        minY: minY * 0.8,
        maxY: maxY * 1.1,
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: Color(0xFFF0F0F0), strokeWidth: 1),
          getDrawingVerticalLine: (_) =>
              const FlLine(color: Color(0xFFF0F0F0), strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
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
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= data.length) {
                  return const SizedBox.shrink();
                }
                return Text(
                  data[index].label,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 11,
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
            color: AppColors.primary,
            isCurved: true,
            barWidth: 2.2,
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

class _BarChart extends StatelessWidget {
  const _BarChart({required this.data});

  final List<_ChartValue> data;

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return const Center(child: Text('Không có dữ liệu'));
    }

    final maxY = data.map((e) => e.value.toDouble()).reduce(math.max) * 1.15;

    return BarChart(
      BarChartData(
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: Color(0xFFF0F0F0), strokeWidth: 1),
          drawVerticalLine: false,
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (value, meta) {
                return Text(
                  formatNumber(value.round()),
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 10,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= data.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    data[index].label,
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
        barGroups: List.generate(
          data.length,
          (index) => BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: data[index].value.toDouble(),
                width: 26,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
                color: AppColors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeCard {
  const _TypeCard(this.icon, this.title, this.description);

  final IconData icon;
  final String title;
  final String description;
}

class _ChartValue {
  const _ChartValue(this.label, this.value);

  factory _ChartValue.fromMap(Map<String, dynamic> map) {
    int toInt(dynamic value) {
      if (value is int) {
        return value;
      }
      if (value is double) {
        return value.round();
      }
      return int.tryParse('$value') ?? 0;
    }

    return _ChartValue((map['label'] ?? '').toString(), toInt(map['value']));
  }

  final String label;
  final int value;
}

class _OrderReportRow {
  const _OrderReportRow(
    this.id,
    this.customer,
    this.date,
    this.total,
    this.status,
  );

  factory _OrderReportRow.fromMap(Map<String, dynamic> map) {
    int toInt(dynamic value) {
      if (value is int) {
        return value;
      }
      if (value is double) {
        return value.round();
      }
      return int.tryParse('$value') ?? 0;
    }

    return _OrderReportRow(
      (map['id'] ?? '').toString(),
      (map['customer'] ?? '').toString(),
      (map['date'] ?? '').toString(),
      toInt(map['total']),
      (map['status'] ?? 'pending').toString(),
    );
  }

  final String id;
  final String customer;
  final String date;
  final int total;
  final String status;
}

class _InOutRow {
  const _InOutRow(
    this.id,
    this.type,
    this.product,
    this.quantity,
    this.date,
    this.warehouse,
  );

  factory _InOutRow.fromMap(Map<String, dynamic> map) {
    int toInt(dynamic value) {
      if (value is int) {
        return value;
      }
      if (value is double) {
        return value.round();
      }
      return int.tryParse('$value') ?? 0;
    }

    return _InOutRow(
      (map['id'] ?? '').toString(),
      (map['type'] ?? 'import').toString(),
      (map['product'] ?? '').toString(),
      toInt(map['quantity']),
      (map['date'] ?? '').toString(),
      (map['warehouse'] ?? '').toString(),
    );
  }

  final String id;
  final String type;
  final String product;
  final int quantity;
  final String date;
  final String warehouse;
}
