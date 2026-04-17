import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_toast.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key, required this.api});

  final WarehouseApi api;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController minAmountController = TextEditingController();
  final TextEditingController maxAmountController = TextEditingController();

  String statusFilter = 'all';
  bool showAdvancedFilter = false;
  int currentPage = 1;
  static const int itemsPerPage = 5;

  static final List<_Order> _fallbackOrders = [
    _Order(
      id: 1,
      code: 'DH001',
      customer: 'Công ty TNHH Xây dựng ABC',
      phone: '0912345678',
      email: 'abc@construction.vn',
      address: '123 Đường ABC, Quận 1, TP.HCM',
      date: DateTime(2026, 4, 10),
      status: 'pending',
      products: const [
        _OrderProduct('Xi măng PCB40', 50, 'bao', 85000),
        _OrderProduct('Sắt thép D10', 20, 'cây', 175000),
      ],
    ),
    _Order(
      id: 2,
      code: 'DH002',
      customer: 'Công ty CP Đầu tư Phát triển DEF',
      phone: '0923456789',
      email: 'def@invest.vn',
      address: '456 Đường DEF, Quận 3, TP.HCM',
      date: DateTime(2026, 4, 11),
      status: 'confirmed',
      products: const [
        _OrderProduct('Gạch ống 4 lỗ', 5000, 'viên', 1200),
        _OrderProduct('Cát xây dựng', 5, 'khối', 450000),
      ],
    ),
    _Order(
      id: 3,
      code: 'DH003',
      customer: 'Cửa hàng vật liệu XYZ',
      phone: '0934567890',
      email: 'xyz@shop.vn',
      address: '789 Đường XYZ, Quận 5, TP.HCM',
      date: DateTime(2026, 4, 12),
      status: 'completed',
      products: const [
        _OrderProduct('Đá xây dựng', 10, 'khối', 380000),
        _OrderProduct('Sơn Nippon', 2, 'thùng', 320000),
      ],
    ),
    _Order(
      id: 4,
      code: 'DH004',
      customer: 'Anh Nguyễn Văn A',
      phone: '0945678901',
      email: 'nguyenvana@email.com',
      address: '321 Đường GHI, Quận 7, TP.HCM',
      date: DateTime(2026, 4, 13),
      status: 'confirmed',
      products: const [
        _OrderProduct('Xi măng PCB40', 10, 'bao', 85000),
        _OrderProduct('Gạch ống 4 lỗ', 1000, 'viên', 1200),
      ],
    ),
    _Order(
      id: 5,
      code: 'DH005',
      customer: 'Công ty Xây dựng 789',
      phone: '0956789012',
      email: '789@construction.vn',
      address: '654 Đường JKL, Quận 10, TP.HCM',
      date: DateTime(2026, 4, 9),
      status: 'completed',
      products: const [
        _OrderProduct('Xi măng PCB40', 100, 'bao', 85000),
        _OrderProduct('Sắt thép D10', 50, 'cây', 175000),
      ],
    ),
    _Order(
      id: 6,
      code: 'DH006',
      customer: 'Anh Trần Văn B',
      phone: '0967890123',
      email: 'tranvanb@email.com',
      address: '987 Đường MNO, Bình Thạnh, TP.HCM',
      date: DateTime(2026, 4, 8),
      status: 'cancelled',
      products: const [
        _OrderProduct('Cát xây dựng', 5, 'khối', 450000),
        _OrderProduct('Đá xây dựng', 2, 'khối', 380000),
      ],
    ),
    _Order(
      id: 7,
      code: 'DH007',
      customer: 'Công ty Green Build',
      phone: '0981002003',
      email: 'procurement@greenbuild.vn',
      address: '12 Nguyễn Hữu Cảnh, Bình Thạnh, TP.HCM',
      date: DateTime(2026, 4, 7),
      status: 'pending',
      products: const [
        _OrderProduct('Xi măng PCB40', 80, 'bao', 85000),
        _OrderProduct('Gạch granite 80x80', 300, 'viên', 165000),
      ],
    ),
    _Order(
      id: 8,
      code: 'DH008',
      customer: 'Ban quản lý dự án Riverside',
      phone: '0977001122',
      email: 'riverside@project.vn',
      address: 'Khu đô thị Thủ Đức, TP.HCM',
      date: DateTime(2026, 4, 6),
      status: 'confirmed',
      products: const [
        _OrderProduct('Sắt thép D10', 150, 'cây', 175000),
        _OrderProduct('Ống PVC phi 90', 60, 'cây', 185000),
      ],
    ),
    _Order(
      id: 9,
      code: 'DH009',
      customer: 'Cửa hàng VLXD Minh Tâm',
      phone: '0933998877',
      email: 'minhtam@vlxd.vn',
      address: '320 Quốc lộ 13, Thủ Đức, TP.HCM',
      date: DateTime(2026, 4, 5),
      status: 'completed',
      products: const [
        _OrderProduct('Sơn Nippon nội thất', 30, 'thùng', 325000),
        _OrderProduct('Bột bả tường', 120, 'bao', 92000),
      ],
    ),
    _Order(
      id: 10,
      code: 'DH010',
      customer: 'Anh Lê Văn C',
      phone: '0905123456',
      email: 'levanc@gmail.com',
      address: '45 Lê Trọng Tấn, Tân Phú, TP.HCM',
      date: DateTime(2026, 4, 4),
      status: 'confirmed',
      products: const [
        _OrderProduct('Gạch ống 4 lỗ', 1800, 'viên', 1200),
        _OrderProduct('Cát xây dựng', 8, 'khối', 450000),
        _OrderProduct('Đá 1x2', 6, 'khối', 380000),
      ],
    ),
    _Order(
      id: 11,
      code: 'DH011',
      customer: 'Công ty Cơ điện Thành Đạt',
      phone: '0911556677',
      email: 'thanhdat@mep.vn',
      address: 'Phú Mỹ Hưng, Quận 7, TP.HCM',
      date: DateTime(2026, 4, 3),
      status: 'pending',
      products: const [
        _OrderProduct('Dây điện Cadivi 2.5', 12, 'cuộn', 1450000),
        _OrderProduct('Ống PVC phi 90', 45, 'cây', 185000),
      ],
    ),
    _Order(
      id: 12,
      code: 'DH012',
      customer: 'Nhà thầu Hưng Phát',
      phone: '0922667788',
      email: 'hungphat@contractor.vn',
      address: 'KCN Hiệp Phước, Nhà Bè, TP.HCM',
      date: DateTime(2026, 4, 2),
      status: 'cancelled',
      products: const [
        _OrderProduct('Thép hộp 40x80', 80, 'cây', 265000),
        _OrderProduct('Xi măng PCB40', 60, 'bao', 85000),
      ],
    ),
  ];

  late List<_Order> orders;

  DateTime? fromDate;
  DateTime? toDate;
  int? minAmount;
  int? maxAmount;

  @override
  void initState() {
    super.initState();
    orders = List<_Order>.of(_fallbackOrders);
    _syncOrdersCache();
    _loadOrders();
  }

  void _syncOrdersCache() {
    widget.api.setOrdersCache(
      orders.map((item) => item.toMap()).toList(growable: false),
    );
  }

  int _nextOrderId() {
    var maxId = 0;
    for (final order in orders) {
      if (order.id > maxId) {
        maxId = order.id;
      }
    }
    return maxId + 1;
  }

  String _nextOrderCode() {
    var maxSerial = 0;
    final regex = RegExp(r'(\d+)$');

    for (final order in orders) {
      final match = regex.firstMatch(order.code);
      if (match == null) {
        continue;
      }

      final serial = int.tryParse(match.group(1) ?? '0') ?? 0;
      if (serial > maxSerial) {
        maxSerial = serial;
      }
    }

    return 'DH${(maxSerial + 1).toString().padLeft(3, '0')}';
  }

  @override
  void dispose() {
    searchController.dispose();
    minAmountController.dispose();
    maxAmountController.dispose();
    super.dispose();
  }

  Future<void> _loadOrders() async {
    final response = await widget.api.fetchOrders();
    final mapped = response
        .map(_Order.fromMap)
        .where((item) => item.code.isNotEmpty)
        .toList();

    if (!mounted) {
      return;
    }

    setState(() {
      if (mapped.isNotEmpty) {
        orders = mapped;
      }
      currentPage = 1;
    });

    _syncOrdersCache();
  }

  @override
  Widget build(BuildContext context) {
    final query = searchController.text.trim().toLowerCase();

    final filtered = orders.where((order) {
      final matchQuery =
          query.isEmpty ||
          order.code.toLowerCase().contains(query) ||
          order.customer.toLowerCase().contains(query);
      final matchStatus = statusFilter == 'all' || order.status == statusFilter;

      final total = order.total;
      final matchAmount =
          (minAmount == null || total >= minAmount!) &&
          (maxAmount == null || total <= maxAmount!);

      final matchFrom =
          fromDate == null || !order.date.isBefore(_dateOnly(fromDate!));
      final matchTo = toDate == null || !order.date.isAfter(_dateOnly(toDate!));

      return matchQuery && matchStatus && matchAmount && matchFrom && matchTo;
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
          title: 'Quản lý đơn hàng',
          subtitle: 'Theo dõi và xử lý đơn hàng',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: _loadOrders,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(40, 40),
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.refresh_rounded, size: 18),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _openCreateDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Tạo đơn hàng'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppPanel(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: (_) => setState(() => currentPage = 1),
                      decoration: const InputDecoration(
                        hintText: 'Tìm kiếm theo mã đơn hoặc khách hàng...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 190,
                    child: DropdownButtonFormField<String>(
                      initialValue: statusFilter,
                      isDense: true,
                      decoration: const InputDecoration(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'all',
                          child: Text('Tất cả trạng thái'),
                        ),
                        DropdownMenuItem(
                          value: 'pending',
                          child: Text('Chờ xác nhận'),
                        ),
                        DropdownMenuItem(
                          value: 'confirmed',
                          child: Text('Đã xác nhận'),
                        ),
                        DropdownMenuItem(
                          value: 'completed',
                          child: Text('Hoàn thành'),
                        ),
                        DropdownMenuItem(
                          value: 'cancelled',
                          child: Text('Đã hủy'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            statusFilter = value;
                            currentPage = 1;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: () => setState(
                      () => showAdvancedFilter = !showAdvancedFilter,
                    ),
                    icon: const Icon(Icons.filter_alt_outlined, size: 18),
                    label: Text(
                      fromDate != null ||
                              toDate != null ||
                              minAmount != null ||
                              maxAmount != null
                          ? 'Đang lọc'
                          : 'Lọc nâng cao',
                    ),
                  ),
                ],
              ),
              if (showAdvancedFilter) ...[
                const SizedBox(height: 10),
                _OrderAdvancedFilter(
                  fromDate: fromDate,
                  toDate: toDate,
                  minAmountController: minAmountController,
                  maxAmountController: maxAmountController,
                  hasActiveFilters:
                      fromDate != null ||
                      toDate != null ||
                      minAmount != null ||
                      maxAmount != null,
                  onPickFrom: () async {
                    final value = await _pickDate(context, fromDate);
                    if (value != null) {
                      setState(() {
                        fromDate = value;
                        currentPage = 1;
                      });
                    }
                  },
                  onPickTo: () async {
                    final value = await _pickDate(context, toDate);
                    if (value != null) {
                      setState(() {
                        toDate = value;
                        currentPage = 1;
                      });
                    }
                  },
                  onChangeMin: (value) => setState(() {
                    minAmount = int.tryParse(value.trim());
                    currentPage = 1;
                  }),
                  onChangeMax: (value) => setState(() {
                    maxAmount = int.tryParse(value.trim());
                    currentPage = 1;
                  }),
                  onClear: () => setState(() {
                    fromDate = null;
                    toDate = null;
                    minAmount = null;
                    maxAmount = null;
                    minAmountController.clear();
                    maxAmountController.clear();
                    currentPage = 1;
                  }),
                ),
              ],
              const SizedBox(height: 10),
              if (pageData.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.shopping_cart_outlined,
                        size: 48,
                        color: AppColors.mutedForeground,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Không tìm thấy đơn hàng',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Thử thay đổi bộ lọc hoặc từ khóa tìm kiếm',
                        style: TextStyle(color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                )
              else
                _OrdersTable(
                  orders: pageData,
                  onView: _openDetailDialog,
                  onOpenStatus: _openStatusDialog,
                  onDelete: _deleteOrder,
                ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Text(
                      'Hiển thị ${(currentPage - 1) * itemsPerPage + 1} đến ${((currentPage - 1) * itemsPerPage + pageData.length)} trong tổng số ${filtered.length} mục',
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
          ),
        ),
      ],
    );
  }

  Future<void> _openStatusDialog(_Order order) async {
    String normalizeStatus(String value) {
      final normalized = value.trim().toLowerCase();
      return switch (normalized) {
        'pending' || 'chờ xác nhận' || 'cho xac nhan' => 'pending',
        'confirmed' || 'đã xác nhận' || 'da xac nhan' => 'confirmed',
        'completed' || 'hoàn thành' || 'hoan thanh' => 'completed',
        'cancelled' || 'đã hủy' || 'da huy' => 'cancelled',
        _ => 'pending',
      };
    }

    var selectedStatus = normalizeStatus(order.status);

    final shouldUpdate = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: const Text('Cập nhật trạng thái'),
              content: SizedBox(
                width: 320,
                child: DropdownButtonFormField<String>(
                  initialValue: selectedStatus,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Trạng thái đơn hàng',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'pending',
                      child: Text('Chờ xác nhận'),
                    ),
                    DropdownMenuItem(
                      value: 'confirmed',
                      child: Text('Đã xác nhận'),
                    ),
                    DropdownMenuItem(
                      value: 'completed',
                      child: Text('Hoàn thành'),
                    ),
                    DropdownMenuItem(value: 'cancelled', child: Text('Đã hủy')),
                  ],
                  onChanged: (value) {
                    if (value == null) {
                      return;
                    }
                    setDialogState(() {
                      selectedStatus = value;
                    });
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Lưu'),
                ),
              ],
            );
          },
        );
      },
    );

    if (shouldUpdate != true) {
      return;
    }

    if (selectedStatus == order.status) {
      return;
    }

    await _updateOrderStatus(order, selectedStatus);
  }

  Future<void> _deleteOrder(_Order order) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xóa đơn hàng'),
          content: Text('Bạn có chắc muốn xóa đơn hàng ${order.code}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.destructive,
                foregroundColor: Colors.white,
              ),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    final remoteOk = await widget.api.deleteAction('/orders/${order.code}');
    if (!mounted) {
      return;
    }

    setState(() {
      orders = orders
          .where((item) => item.code != order.code)
          .toList(growable: false);

      final totalPages = (orders.length / itemsPerPage).ceil().clamp(1, 999);
      if (currentPage > totalPages) {
        currentPage = totalPages;
      }
    });

    _syncOrdersCache();

    if (remoteOk) {
      AppToast.success(context, 'Đã xóa đơn hàng ${order.code}.');
    } else {
      AppToast.success(
        context,
        'Đã xóa đơn hàng cục bộ (backend chưa sẵn sàng).',
      );
    }
  }

  Future<void> _openDetailDialog(_Order order) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          child: SizedBox(
            width: 860,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Chi tiết đơn hàng ${order.code}',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F8FA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        _infoRow('Khách hàng', order.customer),
                        _infoRow('Số điện thoại', order.phone),
                        _infoRow('Email', order.email),
                        _infoRow('Địa chỉ', order.address),
                        _infoRow('Ngày đặt', _dateLabel(order.date)),
                        _infoRow('Trạng thái', _statusLabel(order.status)),
                        _infoRow('Tổng tiền', formatMoney(order.total)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Danh sách sản phẩm',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Sản phẩm')),
                        DataColumn(label: Text('Số lượng')),
                        DataColumn(label: Text('Đơn giá')),
                        DataColumn(label: Text('Thành tiền')),
                      ],
                      rows: order.products
                          .map(
                            (item) => DataRow(
                              cells: [
                                DataCell(Text(item.name)),
                                DataCell(Text('${item.quantity} ${item.unit}')),
                                DataCell(Text(formatMoney(item.price))),
                                DataCell(
                                  Text(
                                    formatMoney(item.total),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                          .toList(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Đóng'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openCreateDialog() async {
    var step = 0;
    String? selectedProductName;
    final selectedProducts = <_OrderDraftProduct>[];
    Map<String, dynamic>? newOrderPayload;
    final available = const [
      _OrderCatalogProduct('Xi măng PCB40', 'bao', 85000),
      _OrderCatalogProduct('Gạch ống 4 lỗ', 'viên', 1200),
      _OrderCatalogProduct('Sắt thép D10', 'cây', 175000),
      _OrderCatalogProduct('Cát xây dựng', 'khối', 450000),
    ];

    final customerCtrl = TextEditingController();
    final phoneCtrl = TextEditingController(text: '0912345678');
    final emailCtrl = TextEditingController();
    final addressCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setModalState) {
            final totalQuantity = selectedProducts.fold<int>(
              0,
              (sum, item) => sum + item.quantity,
            );
            final totalAmount = selectedProducts.fold<int>(
              0,
              (sum, item) => sum + item.total,
            );

            void addProductByName(String productName) {
              final template = available.firstWhere(
                (item) => item.name == productName,
              );

              final index = selectedProducts.indexWhere(
                (item) => item.name == template.name,
              );

              if (index >= 0) {
                selectedProducts[index] = selectedProducts[index].copyWith(
                  quantity: selectedProducts[index].quantity + 1,
                );
              } else {
                selectedProducts.add(
                  _OrderDraftProduct(
                    name: template.name,
                    unit: template.unit,
                    price: template.price,
                    quantity: 1,
                  ),
                );
              }
            }

            return Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 720,
                  maxHeight: MediaQuery.sizeOf(dialogContext).height * 0.9,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              step == 0
                                  ? 'Bước 1: Chọn sản phẩm'
                                  : 'Bước 2: Thông tin khách hàng',
                              style: Theme.of(dialogContext)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            icon: const Icon(Icons.close_rounded),
                            splashRadius: 18,
                          ),
                        ],
                      ),
                      Text(
                        step == 0
                            ? 'Chọn các sản phẩm để thêm vào đơn hàng'
                            : 'Nhập thông tin khách hàng để hoàn tất đơn hàng',
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (step == 0) ...[
                        const Text(
                          'Chọn sản phẩm để thêm',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          initialValue: selectedProductName,
                          hint: const Text('Chọn sản phẩm...'),
                          isExpanded: true,
                          items: available
                              .map(
                                (item) => DropdownMenuItem<String>(
                                  value: item.name,
                                  child: Text(
                                    '${item.name} - ${formatMoney(item.price)}/${item.unit}',
                                  ),
                                ),
                              )
                              .toList(growable: false),
                          onChanged: (value) {
                            if (value == null) {
                              return;
                            }

                            setModalState(() {
                              selectedProductName = value;
                              addProductByName(value);
                              selectedProductName = null;
                            });
                          },
                        ),
                        const SizedBox(height: 16),
                        if (selectedProducts.isNotEmpty) ...[
                          const Text(
                            'Sản phẩm đã chọn',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Column(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.muted.withValues(
                                      alpha: 0.45,
                                    ),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(12),
                                    ),
                                  ),
                                  child: const Row(
                                    children: [
                                      Expanded(
                                        flex: 34,
                                        child: Text('Sản phẩm'),
                                      ),
                                      Expanded(
                                        flex: 24,
                                        child: Text('Số lượng'),
                                      ),
                                      Expanded(
                                        flex: 18,
                                        child: Text('Đơn giá'),
                                      ),
                                      Expanded(
                                        flex: 18,
                                        child: Text('Thành tiền'),
                                      ),
                                      SizedBox(width: 28),
                                    ],
                                  ),
                                ),
                                for (
                                  var i = 0;
                                  i < selectedProducts.length;
                                  i++
                                )
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      border: i == selectedProducts.length - 1
                                          ? null
                                          : const Border(
                                              bottom: BorderSide(
                                                color: AppColors.border,
                                              ),
                                            ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 34,
                                          child: Text(selectedProducts[i].name),
                                        ),
                                        Expanded(
                                          flex: 24,
                                          child: Row(
                                            children: [
                                              SizedBox(
                                                width: 70,
                                                child: TextFormField(
                                                  initialValue:
                                                      selectedProducts[i]
                                                          .quantity
                                                          .toString(),
                                                  textAlign: TextAlign.center,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  decoration:
                                                      const InputDecoration(
                                                        isDense: true,
                                                        contentPadding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 8,
                                                              vertical: 8,
                                                            ),
                                                      ),
                                                  onChanged: (value) {
                                                    final parsed =
                                                        int.tryParse(
                                                          value.trim(),
                                                        ) ??
                                                        1;
                                                    setModalState(() {
                                                      selectedProducts[i] =
                                                          selectedProducts[i]
                                                              .copyWith(
                                                                quantity:
                                                                    parsed <= 0
                                                                    ? 1
                                                                    : parsed,
                                                              );
                                                    });
                                                  },
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                selectedProducts[i].unit,
                                                style: const TextStyle(
                                                  color:
                                                      AppColors.mutedForeground,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          flex: 18,
                                          child: Text(
                                            formatMoney(
                                              selectedProducts[i].price,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          flex: 18,
                                          child: Text(
                                            formatMoney(
                                              selectedProducts[i].total,
                                            ),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 28,
                                          child: IconButton(
                                            onPressed: () {
                                              setModalState(() {
                                                selectedProducts.removeAt(i);
                                              });
                                            },
                                            icon: const Icon(
                                              Icons.close_rounded,
                                              size: 18,
                                              color: AppColors.destructive,
                                            ),
                                            padding: EdgeInsets.zero,
                                            visualDensity:
                                                VisualDensity.compact,
                                            splashRadius: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.infoSoft,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Text(
                                  'Tổng cộng:',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  formatMoney(totalAmount),
                                  style: const TextStyle(
                                    fontSize: 30,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ] else ...[
                        const Text(
                          'Tên khách hàng *',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: customerCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Nhập tên khách hàng',
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Số điện thoại *',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: phoneCtrl,
                          decoration: const InputDecoration(
                            hintText: '0912345678',
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Email',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: emailCtrl,
                          decoration: const InputDecoration(
                            hintText: 'email@example.com',
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Địa chỉ *',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: addressCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Nhập địa chỉ giao hàng',
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.muted.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tóm tắt đơn hàng',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  const Text(
                                    'Số lượng sản phẩm:',
                                    style: TextStyle(
                                      color: AppColors.mutedForeground,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text('$totalQuantity'),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Text(
                                    'Tổng tiền:',
                                    style: TextStyle(
                                      color: AppColors.mutedForeground,
                                    ),
                                  ),
                                  const Spacer(),
                                  Text(
                                    formatMoney(totalAmount),
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Text(
                                    'Trạng thái:',
                                    style: TextStyle(
                                      color: AppColors.mutedForeground,
                                    ),
                                  ),
                                  const Spacer(),
                                  _statusChip('pending'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          if (step == 1)
                            OutlinedButton.icon(
                              onPressed: () => setModalState(() => step = 0),
                              icon: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                              ),
                              label: const Text('Quay lại'),
                            ),
                          if (step == 1) const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: const Text('Hủy'),
                          ),
                          const Spacer(),
                          if (step == 0)
                            ElevatedButton.icon(
                              onPressed: () {
                                if (selectedProducts.isEmpty) {
                                  AppToast.error(
                                    dialogContext,
                                    'Vui lòng chọn ít nhất một sản phẩm.',
                                  );
                                  return;
                                }
                                setModalState(() => step = 1);
                              },
                              icon: const Icon(Icons.arrow_forward_ios_rounded),
                              label: const Text('Tiếp theo'),
                            )
                          else
                            ElevatedButton.icon(
                              onPressed: () {
                                if (customerCtrl.text.trim().isEmpty ||
                                    phoneCtrl.text.trim().isEmpty ||
                                    addressCtrl.text.trim().isEmpty) {
                                  AppToast.error(
                                    dialogContext,
                                    'Vui lòng nhập đầy đủ các trường bắt buộc.',
                                  );
                                  return;
                                }

                                newOrderPayload = <String, dynamic>{
                                  'customer': customerCtrl.text.trim(),
                                  'phone': phoneCtrl.text.trim(),
                                  'email': emailCtrl.text.trim(),
                                  'address': addressCtrl.text.trim(),
                                  'products': selectedProducts
                                      .map(
                                        (item) => <String, dynamic>{
                                          'name': item.name,
                                          'quantity': item.quantity,
                                          'unit': item.unit,
                                          'price': item.price,
                                        },
                                      )
                                      .toList(growable: false),
                                };

                                Navigator.pop(dialogContext);
                              },
                              icon: const Icon(Icons.check_rounded),
                              label: const Text('Tạo đơn hàng'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (newOrderPayload != null) {
      final payload = newOrderPayload!;
      final createdOrder = _Order(
        id: _nextOrderId(),
        code: _nextOrderCode(),
        customer: (payload['customer'] ?? '').toString(),
        phone: (payload['phone'] ?? '').toString(),
        email: (payload['email'] ?? '').toString(),
        address: (payload['address'] ?? '').toString(),
        date: DateTime.now(),
        status: 'pending',
        products: ((payload['products'] as List?) ?? const <dynamic>[])
            .whereType<Map>()
            .map((item) => _OrderProduct.fromMap(item.cast<String, dynamic>()))
            .toList(growable: false),
      );

      setState(() {
        orders = [createdOrder, ...orders];
        currentPage = 1;
      });

      _syncOrdersCache();

      final ok = await widget.api.createOrder(payload);
      if (!mounted) {
        return;
      }

      if (ok) {
        AppToast.success(context, 'Đã tạo đơn hàng mới.');
      } else {
        AppToast.success(
          context,
          'Đã tạo đơn hàng (chế độ cục bộ, backend chưa sẵn sàng).',
        );
      }
    }

    customerCtrl.dispose();
    phoneCtrl.dispose();
    emailCtrl.dispose();
    addressCtrl.dispose();
  }

  Future<void> _updateOrderStatus(_Order order, String nextStatus) async {
    final ok = await widget.api.updateOrderStatus(order.code, nextStatus);
    if (!mounted) {
      return;
    }

    if (!ok) {
      AppToast.error(context, 'Không thể cập nhật trạng thái đơn hàng.');
      return;
    }

    setState(() {
      final index = orders.indexWhere((item) => item.code == order.code);
      if (index >= 0) {
        orders[index] = orders[index].copyWith(status: nextStatus);
      }
    });

    _syncOrdersCache();
  }

  Future<DateTime?> _pickDate(BuildContext context, DateTime? current) {
    final now = DateTime.now();
    return showDatePicker(
      context: context,
      initialDate: current ?? DateTime(now.year, now.month, now.day),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
  }

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String _dateLabel(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';

  static String _statusLabel(String status) {
    return switch (status) {
      'pending' => 'Chờ xác nhận',
      'confirmed' => 'Đã xác nhận',
      'completed' => 'Hoàn thành',
      'cancelled' => 'Đã hủy',
      _ => status,
    };
  }

  static Widget _statusChip(String status) {
    final label = _statusLabel(status);
    final (bg, fg) = switch (status) {
      'pending' => (const Color(0xFFFFF7DB), AppColors.warning),
      'confirmed' => (AppColors.infoSoft, AppColors.primary),
      'completed' => (const Color(0xFFEAF8EC), AppColors.success),
      _ => (const Color(0xFFFFE9EE), AppColors.destructive),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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

  static Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.mutedForeground),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderAdvancedFilter extends StatelessWidget {
  const _OrderAdvancedFilter({
    required this.fromDate,
    required this.toDate,
    required this.minAmountController,
    required this.maxAmountController,
    required this.hasActiveFilters,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onChangeMin,
    required this.onChangeMax,
    required this.onClear,
  });

  final DateTime? fromDate;
  final DateTime? toDate;
  final TextEditingController minAmountController;
  final TextEditingController maxAmountController;
  final bool hasActiveFilters;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final ValueChanged<String> onChangeMin;
  final ValueChanged<String> onChangeMax;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    String formatDate(DateTime value) =>
        '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 980
              ? 4
              : constraints.maxWidth >= 620
              ? 2
              : 1;
          final itemWidth =
              (constraints.maxWidth - (columns - 1) * 12) / columns;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 10,
                children: [
                  SizedBox(
                    width: itemWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FilterFieldLabel(text: 'Từ ngày'),
                        const SizedBox(height: 6),
                        _DatePickerInput(
                          value: fromDate == null ? '' : formatDate(fromDate!),
                          onTap: onPickFrom,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FilterFieldLabel(text: 'Đến ngày'),
                        const SizedBox(height: 6),
                        _DatePickerInput(
                          value: toDate == null ? '' : formatDate(toDate!),
                          onTap: onPickTo,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FilterFieldLabel(text: 'Số tiền từ'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: minAmountController,
                          keyboardType: TextInputType.number,
                          onChanged: onChangeMin,
                          decoration: const InputDecoration(
                            hintText: '0',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: itemWidth,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _FilterFieldLabel(text: 'Số tiền đến'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: maxAmountController,
                          keyboardType: TextInputType.number,
                          onChanged: onChangeMax,
                          decoration: const InputDecoration(
                            hintText: '∞',
                            isDense: true,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (hasActiveFilters) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: onClear,
                    child: const Text('Xóa bộ lọc'),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _FilterFieldLabel extends StatelessWidget {
  const _FilterFieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.foreground,
      ),
    );
  }
}

class _DatePickerInput extends StatelessWidget {
  const _DatePickerInput({required this.value, required this.onTap});

  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isEmpty = value.trim().isEmpty;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          suffixIcon: Icon(Icons.calendar_today_outlined, size: 16),
        ),
        child: Text(
          isEmpty ? 'mm/dd/yyyy' : value,
          style: TextStyle(
            color: isEmpty ? AppColors.mutedForeground : AppColors.foreground,
            fontSize: 14,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}

enum _OrderMenuAction { view, status, delete, close }

class _OrdersTable extends StatelessWidget {
  const _OrdersTable({
    required this.orders,
    required this.onView,
    required this.onOpenStatus,
    required this.onDelete,
  });

  final List<_Order> orders;
  final ValueChanged<_Order> onView;
  final ValueChanged<_Order> onOpenStatus;
  final ValueChanged<_Order> onDelete;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const customerFlex = 31;
        const actionFlex = 8;

        return Column(
          children: [
            Container(
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.muted.withValues(alpha: 0.5),
                border: const Border(
                  top: BorderSide(color: AppColors.border),
                  bottom: BorderSide(color: AppColors.border),
                ),
              ),
              child: Row(
                children: [
                  const _OrderHeaderCell(title: 'Mã đơn', flex: 10),
                  _OrderHeaderCell(title: 'Khách hàng', flex: customerFlex),
                  const _OrderHeaderCell(title: 'Ngày đặt', flex: 12),
                  const _OrderHeaderCell(title: 'Số mặt hàng', flex: 12),
                  const _OrderHeaderCell(title: 'Tổng tiền', flex: 13),
                  const _OrderHeaderCell(title: 'Trạng thái', flex: 13),
                  _OrderHeaderCell(
                    title: 'Thao tác',
                    flex: actionFlex,
                    alignment: Alignment.centerRight,
                  ),
                ],
              ),
            ),
            for (final order in orders)
              Container(
                height: 64,
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    _OrderDataCell(
                      flex: 10,
                      child: Text(
                        order.code,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    _OrderDataCell(
                      flex: customerFlex,
                      child: Text(
                        order.customer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    _OrderDataCell(
                      flex: 12,
                      child: Text(
                        _OrdersPageState._dateLabel(order.date),
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ),
                    _OrderDataCell(
                      flex: 12,
                      child: Text(
                        '${order.products.length} mặt hàng',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                    _OrderDataCell(
                      flex: 13,
                      child: Text(
                        formatMoney(order.total),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _OrderDataCell(
                      flex: 13,
                      child: _OrdersPageState._statusChip(order.status),
                    ),
                    _OrderDataCell(
                      flex: actionFlex,
                      alignment: Alignment.centerRight,
                      child: SizedBox(
                        width: 32,
                        height: 32,
                        child: PopupMenuButton<_OrderMenuAction>(
                          itemBuilder: (context) => const [
                            PopupMenuItem<_OrderMenuAction>(
                              value: _OrderMenuAction.view,
                              child: _OrderActionMenuItem(
                                icon: Icons.visibility_outlined,
                                label: 'Xem chi tiết',
                              ),
                            ),
                            PopupMenuItem<_OrderMenuAction>(
                              value: _OrderMenuAction.status,
                              child: _OrderActionMenuItem(
                                icon: Icons.edit_outlined,
                                label: 'Cập nhật trạng thái',
                              ),
                            ),
                            PopupMenuItem<_OrderMenuAction>(
                              value: _OrderMenuAction.delete,
                              child: _OrderActionMenuItem(
                                icon: Icons.delete_outline_rounded,
                                label: 'Xóa đơn hàng',
                                isDestructive: true,
                              ),
                            ),
                            PopupMenuItem<_OrderMenuAction>(
                              value: _OrderMenuAction.close,
                              child: _OrderActionMenuItem(
                                icon: Icons.close_rounded,
                                label: 'Đóng menu',
                              ),
                            ),
                          ],
                          onSelected: (value) {
                            switch (value) {
                              case _OrderMenuAction.view:
                                onView(order);
                                break;
                              case _OrderMenuAction.status:
                                onOpenStatus(order);
                                break;
                              case _OrderMenuAction.delete:
                                onDelete(order);
                                break;
                              case _OrderMenuAction.close:
                                break;
                            }
                          },
                          icon: const Icon(Icons.more_vert_rounded, size: 18),
                          padding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OrderActionMenuItem extends StatelessWidget {
  const _OrderActionMenuItem({
    required this.icon,
    required this.label,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final color = isDestructive ? AppColors.destructive : AppColors.foreground;

    return SizedBox(
      width: 188,
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderHeaderCell extends StatelessWidget {
  const _OrderHeaderCell({
    required this.title,
    required this.flex,
    this.alignment = Alignment.centerLeft,
  });

  final String title;
  final int flex;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Align(
          alignment: alignment,
          child: Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}

class _OrderDataCell extends StatelessWidget {
  const _OrderDataCell({
    required this.child,
    required this.flex,
    this.alignment = Alignment.centerLeft,
  });

  final Widget child;
  final int flex;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Align(alignment: alignment, child: child),
      ),
    );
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
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton(
          onPressed: currentPage > 1 ? () => onChanged(currentPage - 1) : null,
          child: const Text('Trước'),
        ),
        const SizedBox(width: 8),
        for (var page = 1; page <= totalPages && page <= 3; page++) ...[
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
        ],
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

class _Order {
  _Order({
    required this.id,
    required this.code,
    required this.customer,
    required this.phone,
    required this.email,
    required this.address,
    required this.date,
    required this.status,
    required this.products,
  });

  factory _Order.fromMap(Map<String, dynamic> map) {
    final itemMaps =
        (map['products'] as List?)
            ?.whereType<Map>()
            .map((item) => item.cast<String, dynamic>())
            .toList() ??
        const <Map<String, dynamic>>[];

    DateTime parseDate(dynamic value) {
      if (value is DateTime) {
        return value;
      }
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      return DateTime.now();
    }

    int parseInt(dynamic value) {
      if (value is int) {
        return value;
      }
      if (value is double) {
        return value.round();
      }
      return int.tryParse('$value') ?? 0;
    }

    return _Order(
      id: parseInt(map['id']),
      code: (map['code'] ?? '').toString(),
      customer: (map['customer'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      address: (map['address'] ?? '').toString(),
      date: parseDate(map['date']),
      status: (map['status'] ?? 'pending').toString(),
      products: itemMaps.map(_OrderProduct.fromMap).toList(),
    );
  }

  _Order copyWith({String? status}) {
    return _Order(
      id: id,
      code: code,
      customer: customer,
      phone: phone,
      email: email,
      address: address,
      date: date,
      status: status ?? this.status,
      products: products,
    );
  }

  final int id;
  final String code;
  final String customer;
  final String phone;
  final String email;
  final String address;
  final DateTime date;
  final String status;
  final List<_OrderProduct> products;

  int get total => products.fold<int>(0, (sum, item) => sum + item.total);

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'code': code,
      'customer': customer,
      'phone': phone,
      'email': email,
      'address': address,
      'date': date.toIso8601String(),
      'status': status,
      'products': products.map((item) => item.toMap()).toList(growable: false),
    };
  }
}

class _OrderProduct {
  const _OrderProduct(this.name, this.quantity, this.unit, this.price);

  factory _OrderProduct.fromMap(Map<String, dynamic> map) {
    int parseInt(dynamic value) {
      if (value is int) {
        return value;
      }
      if (value is double) {
        return value.round();
      }
      return int.tryParse('$value') ?? 0;
    }

    return _OrderProduct(
      (map['name'] ?? '').toString(),
      parseInt(map['quantity']),
      (map['unit'] ?? '').toString(),
      parseInt(map['price']),
    );
  }

  final String name;
  final int quantity;
  final String unit;
  final int price;

  int get total => quantity * price;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'price': price,
    };
  }
}

class _OrderCatalogProduct {
  const _OrderCatalogProduct(this.name, this.unit, this.price);

  final String name;
  final String unit;
  final int price;
}

class _OrderDraftProduct {
  const _OrderDraftProduct({
    required this.name,
    required this.unit,
    required this.price,
    required this.quantity,
  });

  final String name;
  final String unit;
  final int price;
  final int quantity;

  int get total => quantity * price;

  _OrderDraftProduct copyWith({int? quantity}) {
    return _OrderDraftProduct(
      name: name,
      unit: unit,
      price: price,
      quantity: quantity ?? this.quantity,
    );
  }
}
