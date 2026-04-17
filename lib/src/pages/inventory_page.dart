import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_toast.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';

enum _InventoryTabType { stock, importTickets, exportTickets }

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key, required this.api});

  final WarehouseApi api;

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  static const List<_StockItem> _fallbackStockItems = [
    _StockItem(
      id: 1,
      name: 'Xi măng PCB40',
      quantity: 1200,
      unit: 'Bao',
      location: 'Kho A',
      status: 'normal',
    ),
    _StockItem(
      id: 2,
      name: 'Gạch ống 4 lỗ',
      quantity: 5000,
      unit: 'Viên',
      location: 'Kho B',
      status: 'normal',
    ),
    _StockItem(
      id: 3,
      name: 'Sắt thép D10',
      quantity: 300,
      unit: 'Cây',
      location: 'Kho A',
      status: 'low',
    ),
    _StockItem(
      id: 4,
      name: 'Cát xây dựng',
      quantity: 50,
      unit: 'Khối',
      location: 'Kho C',
      status: 'normal',
    ),
    _StockItem(
      id: 5,
      name: 'Sơn nước nội thất',
      quantity: 90,
      unit: 'Thùng',
      location: 'Kho D',
      status: 'low',
    ),
    _StockItem(
      id: 6,
      name: 'Ống PVC phi 90',
      quantity: 260,
      unit: 'Cây',
      location: 'Kho B',
      status: 'normal',
    ),
    _StockItem(
      id: 7,
      name: 'Dây điện Cadivi 2.5',
      quantity: 40,
      unit: 'Cuộn',
      location: 'Kho E',
      status: 'low',
    ),
    _StockItem(
      id: 8,
      name: 'Ngói màu',
      quantity: 1250,
      unit: 'Viên',
      location: 'Kho C',
      status: 'normal',
    ),
    _StockItem(
      id: 9,
      name: 'Keo dán gạch',
      quantity: 0,
      unit: 'Bao',
      location: 'Kho D',
      status: 'low',
    ),
    _StockItem(
      id: 10,
      name: 'Sơn chống thấm',
      quantity: 180,
      unit: 'Thùng',
      location: 'Kho E',
      status: 'normal',
    ),
  ];

  static const List<_ImportTicket> _fallbackImportTickets = [
    _ImportTicket(
      id: 1,
      code: 'NK001',
      date: '2026-04-10',
      supplier: 'Công ty Xi măng Hoàng Long',
      supplierPhone: '0901234567',
      supplierAddress: 'Khu công nghiệp Tân Bình',
      items: 3,
      status: 'approved',
      total: 45000000,
      note: 'Hàng đã kiểm tra đầy đủ',
      createdBy: 'Nguyễn Văn A',
      products: [
        _InventoryLineItem(
          name: 'Xi măng PCB40',
          quantity: 500,
          unit: 'Bao',
          price: 85000,
        ),
        _InventoryLineItem(
          name: 'Xi măng PCB30',
          quantity: 300,
          unit: 'Bao',
          price: 75000,
        ),
        _InventoryLineItem(
          name: 'Vôi bột',
          quantity: 100,
          unit: 'Bao',
          price: 50000,
        ),
      ],
    ),
    _ImportTicket(
      id: 2,
      code: 'NK002',
      date: '2026-04-12',
      supplier: 'Nhà máy gạch Đồng Tâm',
      supplierPhone: '0907654321',
      supplierAddress: 'Quận 9, TP.HCM',
      items: 2,
      status: 'pending',
      total: 28000000,
      note: 'Chờ kiểm tra chất lượng',
      createdBy: 'Trần Văn B',
      products: [
        _InventoryLineItem(
          name: 'Gạch ống 4 lỗ',
          quantity: 2000,
          unit: 'Viên',
          price: 5000,
        ),
        _InventoryLineItem(
          name: 'Gạch block',
          quantity: 500,
          unit: 'Viên',
          price: 8000,
        ),
      ],
    ),
    _ImportTicket(
      id: 3,
      code: 'NK003',
      date: '2026-04-13',
      supplier: 'Công ty Sắt thép Miền Nam',
      supplierPhone: '0909876543',
      supplierAddress: 'Bình Dương',
      items: 1,
      status: 'approved',
      total: 15000000,
      note: 'Đã nhập kho đầy đủ',
      createdBy: 'Lê Văn C',
      products: [
        _InventoryLineItem(
          name: 'Sắt thép D10',
          quantity: 100,
          unit: 'Cây',
          price: 150000,
        ),
      ],
    ),
    _ImportTicket(
      id: 4,
      code: 'NK004',
      date: '2026-04-14',
      supplier: 'Nhà máy thép Việt Nhật',
      supplierPhone: '0911223344',
      supplierAddress: 'KCN Sóng Thần, Bình Dương',
      items: 2,
      status: 'pending',
      total: 58400000,
      note: 'Đang chờ bộ phận kho xác nhận.',
      createdBy: 'Phạm Thị D',
      products: [
        _InventoryLineItem(
          name: 'Xi măng PCB40',
          quantity: 400,
          unit: 'Bao',
          price: 89000,
        ),
        _InventoryLineItem(
          name: 'Sắt thép D10',
          quantity: 120,
          unit: 'Cây',
          price: 190000,
        ),
      ],
    ),
    _ImportTicket(
      id: 5,
      code: 'NK005',
      date: '2026-04-15',
      supplier: 'Công ty Sơn và Chống thấm Kova',
      supplierPhone: '0988776655',
      supplierAddress: 'Quận 12, TP.HCM',
      items: 3,
      status: 'approved',
      total: 36100000,
      note: 'Lô hàng đã kiểm đếm đủ số lượng.',
      createdBy: 'Ngô Thị F',
      products: [
        _InventoryLineItem(
          name: 'Sơn nước nội thất',
          quantity: 70,
          unit: 'Thùng',
          price: 320000,
        ),
        _InventoryLineItem(
          name: 'Sơn chống thấm',
          quantity: 25,
          unit: 'Thùng',
          price: 760000,
        ),
        _InventoryLineItem(
          name: 'Keo dán gạch',
          quantity: 40,
          unit: 'Bao',
          price: 110000,
        ),
      ],
    ),
  ];

  static const List<_ExportTicket> _fallbackExportTickets = [
    _ExportTicket(
      id: 1,
      code: 'XK001',
      date: '2026-04-11',
      destination: 'Công trường ABC',
      destinationAddress: 'Quận 1, TP.HCM',
      contactPerson: 'Phạm Văn D',
      contactPhone: '0908765432',
      items: 4,
      status: 'completed',
      total: 35000000,
      note: 'Đã giao đầy đủ',
      createdBy: 'Nguyễn Văn A',
      products: [
        _InventoryLineItem(
          name: 'Xi măng PCB40',
          quantity: 200,
          unit: 'Bao',
          price: 85000,
        ),
        _InventoryLineItem(
          name: 'Gạch ống 4 lỗ',
          quantity: 1000,
          unit: 'Viên',
          price: 5000,
        ),
        _InventoryLineItem(
          name: 'Sắt thép D10',
          quantity: 50,
          unit: 'Cây',
          price: 150000,
        ),
        _InventoryLineItem(
          name: 'Cát xây dựng',
          quantity: 10,
          unit: 'Khối',
          price: 500000,
        ),
      ],
    ),
    _ExportTicket(
      id: 2,
      code: 'XK002',
      date: '2026-04-13',
      destination: 'Dự án DEF',
      destinationAddress: 'Quận 7, TP.HCM',
      contactPerson: 'Võ Văn E',
      contactPhone: '0901122334',
      items: 3,
      status: 'pending',
      total: 22000000,
      note: 'Chờ xác nhận xuất kho',
      createdBy: 'Trần Văn B',
      products: [
        _InventoryLineItem(
          name: 'Xi măng PCB40',
          quantity: 100,
          unit: 'Bao',
          price: 85000,
        ),
        _InventoryLineItem(
          name: 'Gạch block',
          quantity: 800,
          unit: 'Viên',
          price: 8000,
        ),
        _InventoryLineItem(
          name: 'Cát xây dựng',
          quantity: 15,
          unit: 'Khối',
          price: 500000,
        ),
      ],
    ),
    _ExportTicket(
      id: 3,
      code: 'XK003',
      date: '2026-04-14',
      destination: 'Công trình Trường học Quận 2',
      destinationAddress: 'TP. Thủ Đức, TP.HCM',
      contactPerson: 'Lý Minh T',
      contactPhone: '0933557799',
      items: 3,
      status: 'completed',
      total: 31200000,
      note: 'Đã giao đủ và xác nhận biên bản.',
      createdBy: 'Nguyễn Văn A',
      products: [
        _InventoryLineItem(
          name: 'Gạch ống 4 lỗ',
          quantity: 3000,
          unit: 'Viên',
          price: 5200,
        ),
        _InventoryLineItem(
          name: 'Xi măng PCB40',
          quantity: 120,
          unit: 'Bao',
          price: 86000,
        ),
        _InventoryLineItem(
          name: 'Cát xây dựng',
          quantity: 10,
          unit: 'Khối',
          price: 520000,
        ),
      ],
    ),
    _ExportTicket(
      id: 4,
      code: 'XK004',
      date: '2026-04-15',
      destination: 'Dự án nhà ở Riverside',
      destinationAddress: 'Quận 9, TP.HCM',
      contactPerson: 'Hoàng Gia P',
      contactPhone: '0977332211',
      items: 2,
      status: 'pending',
      total: 18800000,
      note: 'Chờ xe vận chuyển nhận hàng.',
      createdBy: 'Trần Văn B',
      products: [
        _InventoryLineItem(
          name: 'Sắt thép D10',
          quantity: 60,
          unit: 'Cây',
          price: 195000,
        ),
        _InventoryLineItem(
          name: 'Ống PVC phi 90',
          quantity: 40,
          unit: 'Cây',
          price: 175000,
        ),
      ],
    ),
  ];

  static const int itemsPerPage = 5;

  late List<_StockItem> stockItems;
  late List<_ImportTicket> importTickets;
  late List<_ExportTicket> exportTickets;

  bool isLoading = true;
  bool hasError = false;
  _InventoryTabType activeTab = _InventoryTabType.stock;
  int currentPage = 1;

  @override
  void initState() {
    super.initState();
    stockItems = List<_StockItem>.of(_fallbackStockItems);
    importTickets = List<_ImportTicket>.of(_fallbackImportTickets);
    exportTickets = List<_ExportTicket>.of(_fallbackExportTickets);
    _syncInventoryCache();
    _loadInventory();
  }

  void _syncInventoryCache() {
    widget.api.setInventoryStockCache(
      stockItems.map((item) => item.toMap()).toList(growable: false),
    );
    widget.api.setImportTicketsCache(
      importTickets.map((item) => item.toMap()).toList(growable: false),
    );
    widget.api.setExportTicketsCache(
      exportTickets.map((item) => item.toMap()).toList(growable: false),
    );
  }

  Future<void> _loadInventory({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        isLoading = true;
        hasError = false;
      });
    }

    try {
      final responses = await Future.wait<List<Map<String, dynamic>>>([
        widget.api.fetchInventoryStock(),
        widget.api.fetchImportTickets(),
        widget.api.fetchExportTickets(),
      ]);

      final stockResponse = responses[0];
      final importResponse = responses[1];
      final exportResponse = responses[2];

      final mappedStock = stockResponse
          .map(_StockItem.fromMap)
          .where((item) => item.name.isNotEmpty)
          .toList();
      final mappedImport = importResponse
          .map(_ImportTicket.fromMap)
          .where((item) => item.code.isNotEmpty)
          .toList();
      final mappedExport = exportResponse
          .map(_ExportTicket.fromMap)
          .where((item) => item.code.isNotEmpty)
          .toList();

      if (!mounted) {
        return;
      }

      setState(() {
        if (mappedStock.isNotEmpty) {
          stockItems = mappedStock;
        }
        if (mappedImport.isNotEmpty) {
          importTickets = mappedImport;
        }
        if (mappedExport.isNotEmpty) {
          exportTickets = mappedExport;
        }

        final totalPages = _totalPagesFor(activeTab);
        if (currentPage > totalPages) {
          currentPage = totalPages;
        }

        isLoading = false;
        hasError = false;
      });

      _syncInventoryCache();
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
        hasError = true;
      });
    }
  }

  void _setActiveTab(_InventoryTabType tab) {
    if (activeTab == tab) {
      return;
    }

    setState(() {
      activeTab = tab;
      currentPage = 1;
    });
  }

  int _totalPagesFor(_InventoryTabType tab) {
    final totalItems = switch (tab) {
      _InventoryTabType.stock => stockItems.length,
      _InventoryTabType.importTickets => importTickets.length,
      _InventoryTabType.exportTickets => exportTickets.length,
    };

    return (totalItems / itemsPerPage).ceil().clamp(1, 999);
  }

  int _normalizePage(int totalPages) {
    if (currentPage < 1) {
      return 1;
    }
    if (currentPage > totalPages) {
      return totalPages;
    }
    return currentPage;
  }

  List<T> _slicePage<T>(List<T> source, int page) {
    final start = (page - 1) * itemsPerPage;
    return source.skip(start).take(itemsPerPage).toList(growable: false);
  }

  int _nextImportId() {
    var maxId = 0;
    for (final ticket in importTickets) {
      if (ticket.id > maxId) {
        maxId = ticket.id;
      }
    }
    return maxId + 1;
  }

  int _nextExportId() {
    var maxId = 0;
    for (final ticket in exportTickets) {
      if (ticket.id > maxId) {
        maxId = ticket.id;
      }
    }
    return maxId + 1;
  }

  String _nextImportCode() {
    var maxSerial = 0;
    final regex = RegExp(r'(\d+)$');

    for (final ticket in importTickets) {
      final match = regex.firstMatch(ticket.code);
      if (match == null) {
        continue;
      }

      final serial = int.tryParse(match.group(1) ?? '0') ?? 0;
      if (serial > maxSerial) {
        maxSerial = serial;
      }
    }

    return 'NK${(maxSerial + 1).toString().padLeft(3, '0')}';
  }

  String _nextExportCode() {
    var maxSerial = 0;
    final regex = RegExp(r'(\d+)$');

    for (final ticket in exportTickets) {
      final match = regex.firstMatch(ticket.code);
      if (match == null) {
        continue;
      }

      final serial = int.tryParse(match.group(1) ?? '0') ?? 0;
      if (serial > maxSerial) {
        maxSerial = serial;
      }
    }

    return 'XK${(maxSerial + 1).toString().padLeft(3, '0')}';
  }

  int _productUnitPrice(String productName) {
    return switch (productName) {
      'Xi măng PCB40' => 85000,
      'Gạch ống 4 lỗ' => 5000,
      'Sắt thép D10' => 150000,
      'Cát xây dựng' => 500000,
      _ => 0,
    };
  }

  String _productUnit(String productName) {
    return switch (productName) {
      'Xi măng PCB40' => 'Bao',
      'Gạch ống 4 lỗ' => 'Viên',
      'Sắt thép D10' => 'Cây',
      'Cát xây dựng' => 'Khối',
      _ => 'Đơn vị',
    };
  }

  String? _supplierForProduct(String productName) {
    return switch (productName) {
      'Xi măng PCB40' => 'Công ty Xi măng Hoàng Long',
      'Gạch ống 4 lỗ' => 'Nhà máy gạch Đồng Tâm',
      'Sắt thép D10' => 'Công ty Sắt thép Miền Nam',
      'Cát xây dựng' => 'Công ty Cát đá Miền Nam',
      _ => null,
    };
  }

  String _supplierPhone(String supplierName) {
    return switch (supplierName) {
      'Công ty Xi măng Hoàng Long' => '0901234567',
      'Nhà máy gạch Đồng Tâm' => '0907654321',
      'Công ty Sắt thép Miền Nam' => '0909876543',
      'Công ty Cát đá Miền Nam' => '0905566778',
      _ => '',
    };
  }

  String _supplierAddress(String supplierName) {
    return switch (supplierName) {
      'Công ty Xi măng Hoàng Long' => 'Khu công nghiệp Tân Bình',
      'Nhà máy gạch Đồng Tâm' => 'Quận 9, TP.HCM',
      'Công ty Sắt thép Miền Nam' => 'Bình Dương',
      'Công ty Cát đá Miền Nam' => 'Bình Chánh, TP.HCM',
      _ => '',
    };
  }

  int? _availableStockForProduct(String productName) {
    final index = stockItems.indexWhere(
      (item) => _isSameProductName(item.name, productName),
    );

    if (index < 0) {
      return null;
    }

    return stockItems[index].quantity;
  }

  bool _isSameProductName(String left, String right) {
    return left.trim().toLowerCase() == right.trim().toLowerCase();
  }

  String _statusForQuantity(int quantity) {
    return quantity <= 100 ? 'low' : 'normal';
  }

  int _nextStockIdFrom(List<_StockItem> source) {
    var maxId = 0;
    for (final item in source) {
      if (item.id > maxId) {
        maxId = item.id;
      }
    }
    return maxId + 1;
  }

  List<_StockItem> _applyImportToStock(
    List<_StockItem> source,
    _ImportTicket ticket,
  ) {
    final updated = List<_StockItem>.of(source);
    var nextId = _nextStockIdFrom(updated);

    for (final line in ticket.products) {
      final index = updated.indexWhere(
        (item) => _isSameProductName(item.name, line.name),
      );

      if (index >= 0) {
        final current = updated[index];
        final nextQuantity = current.quantity + line.quantity;
        updated[index] = _StockItem(
          id: current.id,
          name: current.name,
          quantity: nextQuantity,
          unit: current.unit,
          location: current.location,
          status: _statusForQuantity(nextQuantity),
        );
      } else {
        final nextQuantity = line.quantity;
        updated.add(
          _StockItem(
            id: nextId,
            name: line.name,
            quantity: nextQuantity,
            unit: line.unit,
            location: 'Kho tổng',
            status: _statusForQuantity(nextQuantity),
          ),
        );
        nextId++;
      }
    }

    return updated;
  }

  String? _validateExportStock(_ExportTicket ticket) {
    for (final line in ticket.products) {
      final available = _availableStockForProduct(line.name);
      if (available == null) {
        return 'Sản phẩm ${line.name} chưa có trong tồn kho.';
      }
      if (line.quantity > available) {
        return 'Không đủ tồn cho ${line.name} (còn $available ${line.unit.toLowerCase()}).';
      }
    }

    return null;
  }

  List<_StockItem> _applyExportToStock(
    List<_StockItem> source,
    _ExportTicket ticket,
  ) {
    final updated = List<_StockItem>.of(source);

    for (final line in ticket.products) {
      final index = updated.indexWhere(
        (item) => _isSameProductName(item.name, line.name),
      );
      if (index < 0) {
        continue;
      }

      final current = updated[index];
      final nextQuantity = math.max(0, current.quantity - line.quantity);
      updated[index] = _StockItem(
        id: current.id,
        name: current.name,
        quantity: nextQuantity,
        unit: current.unit,
        location: current.location,
        status: _statusForQuantity(nextQuantity),
      );
    }

    return updated;
  }

  void _showSnack(String message, {bool isError = false}) {
    if (isError) {
      AppToast.error(context, message);
      return;
    }
    AppToast.success(context, message);
  }

  void _handleExportReport() {
    _showSnack('Đang xuất báo cáo tồn kho...');
  }

  void _approveImport(_ImportTicket ticket) {
    if (ticket.status != 'pending') {
      return;
    }

    setState(() {
      importTickets = importTickets
          .map(
            (item) =>
                item.id == ticket.id ? item.copyWith(status: 'approved') : item,
          )
          .toList(growable: false);

      stockItems = _applyImportToStock(stockItems, ticket);
    });

    _syncInventoryCache();

    _showSnack('Đã duyệt phiếu nhập ${ticket.code}.');
  }

  void _rejectImport(_ImportTicket ticket) {
    setState(() {
      importTickets = importTickets
          .map(
            (item) =>
                item.id == ticket.id ? item.copyWith(status: 'rejected') : item,
          )
          .toList(growable: false);
    });

    _syncInventoryCache();

    _showSnack('Đã từ chối phiếu nhập ${ticket.code}.', isError: true);
  }

  Future<void> _showCreateImportDialog() async {
    final formKey = GlobalKey<FormState>();
    var quantityText = '';
    String? selectedProduct;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            final autoSupplier = selectedProduct == null
                ? null
                : _supplierForProduct(selectedProduct!);

            return _InventoryFormDialog(
              title: 'Tạo phiếu nhập kho',
              cancelLabel: 'Hủy',
              submitLabel: 'Tạo phiếu',
              onCancel: () => Navigator.pop(dialogContext, false),
              onSubmit: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _DialogLabel(text: 'Nhà cung cấp (tự điền)'),
                    const SizedBox(height: 6),
                    InputDecorator(
                      decoration: _dialogInputDecoration(
                        hintText: 'Sẽ tự điền theo sản phẩm đã chọn',
                      ),
                      child: Text(
                        autoSupplier ?? 'Sẽ tự điền theo sản phẩm đã chọn',
                        style: TextStyle(
                          color: autoSupplier == null
                              ? AppColors.mutedForeground
                              : AppColors.foreground,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const _DialogLabel(text: 'Sản phẩm'),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedProduct,
                      decoration: _dialogInputDecoration(
                        hintText: 'Chọn sản phẩm',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Xi măng PCB40',
                          child: Text('Xi măng PCB40'),
                        ),
                        DropdownMenuItem(
                          value: 'Gạch ống 4 lỗ',
                          child: Text('Gạch ống 4 lỗ'),
                        ),
                        DropdownMenuItem(
                          value: 'Sắt thép D10',
                          child: Text('Sắt thép D10'),
                        ),
                        DropdownMenuItem(
                          value: 'Cát xây dựng',
                          child: Text('Cát xây dựng'),
                        ),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          selectedProduct = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng chọn sản phẩm';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    const _DialogLabel(text: 'Số lượng'),
                    const SizedBox(height: 6),
                    TextFormField(
                      initialValue: quantityText,
                      keyboardType: TextInputType.number,
                      decoration: _dialogInputDecoration(
                        hintText: 'Nhập số lượng',
                      ),
                      onChanged: (value) {
                        quantityText = value;
                      },
                      validator: (value) {
                        final next = int.tryParse((value ?? '').trim());
                        if (next == null || next <= 0) {
                          return 'Số lượng phải lớn hơn 0';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    final quantity = int.tryParse(quantityText.trim()) ?? 0;
    final product = selectedProduct;
    final supplier = product == null ? null : _supplierForProduct(product);

    if (created != true || !mounted) {
      return;
    }

    if (supplier == null || product == null || quantity <= 0) {
      _showSnack('Dữ liệu phiếu nhập kho chưa hợp lệ.', isError: true);
      return;
    }

    final unitPrice = _productUnitPrice(product);
    final lineItem = _InventoryLineItem(
      name: product,
      quantity: quantity,
      unit: _productUnit(product),
      price: unitPrice,
    );

    final createdTicket = _ImportTicket(
      id: _nextImportId(),
      code: _nextImportCode(),
      date: DateTime.now().toIso8601String(),
      supplier: supplier,
      supplierPhone: _supplierPhone(supplier),
      supplierAddress: _supplierAddress(supplier),
      items: 1,
      status: 'pending',
      total: lineItem.total,
      note: 'Tạo từ giao diện',
      createdBy: 'Admin User',
      products: [lineItem],
    );

    setState(() {
      importTickets = [createdTicket, ...importTickets];
      if (activeTab == _InventoryTabType.importTickets) {
        currentPage = 1;
      }
    });

    _syncInventoryCache();

    final remoteOk = await widget.api.postAction(
      '/inventory/imports',
      body: <String, dynamic>{
        'id': createdTicket.id,
        'code': createdTicket.code,
        'date': createdTicket.date,
        'supplier': createdTicket.supplier,
        'party': createdTicket.supplier,
        'supplierPhone': createdTicket.supplierPhone,
        'supplier_phone': createdTicket.supplierPhone,
        'supplierAddress': createdTicket.supplierAddress,
        'supplier_address': createdTicket.supplierAddress,
        'items': createdTicket.items,
        'status': createdTicket.status,
        'total': createdTicket.total,
        'note': createdTicket.note,
        'createdBy': createdTicket.createdBy,
        'created_by': createdTicket.createdBy,
        'products': createdTicket.products
            .map(
              (item) => <String, dynamic>{
                'name': item.name,
                'quantity': item.quantity,
                'unit': item.unit,
                'price': item.price,
              },
            )
            .toList(growable: false),
      },
    );

    if (!mounted) {
      return;
    }

    if (remoteOk) {
      _showSnack('Đã tạo phiếu nhập kho mới.');
    } else {
      _showSnack(
        'Đã tạo phiếu nhập kho (chế độ cục bộ, backend chưa sẵn sàng).',
      );
    }
  }

  Future<void> _showCreateExportDialog() async {
    final formKey = GlobalKey<FormState>();
    var destinationText = '';
    var quantityText = '';
    String? selectedProduct;

    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return _InventoryFormDialog(
              title: 'Tạo phiếu xuất kho',
              cancelLabel: 'Hủy',
              submitLabel: 'Tạo phiếu',
              onCancel: () => Navigator.pop(dialogContext, false),
              onSubmit: () {
                if (formKey.currentState?.validate() ?? false) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _DialogLabel(text: 'Đích đến'),
                    const SizedBox(height: 6),
                    TextFormField(
                      initialValue: destinationText,
                      decoration: _dialogInputDecoration(
                        hintText: 'Nhập địa điểm giao hàng',
                      ),
                      onChanged: (value) {
                        destinationText = value;
                      },
                      validator: (value) {
                        if ((value ?? '').trim().isEmpty) {
                          return 'Vui lòng nhập đích đến';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    const _DialogLabel(text: 'Sản phẩm'),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedProduct,
                      decoration: _dialogInputDecoration(
                        hintText: 'Chọn sản phẩm',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Xi măng PCB40',
                          child: Text('Xi măng PCB40'),
                        ),
                        DropdownMenuItem(
                          value: 'Gạch ống 4 lỗ',
                          child: Text('Gạch ống 4 lỗ'),
                        ),
                        DropdownMenuItem(
                          value: 'Sắt thép D10',
                          child: Text('Sắt thép D10'),
                        ),
                        DropdownMenuItem(
                          value: 'Cát xây dựng',
                          child: Text('Cát xây dựng'),
                        ),
                      ],
                      onChanged: (value) {
                        setDialogState(() {
                          selectedProduct = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Vui lòng chọn sản phẩm';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    const _DialogLabel(text: 'Số lượng'),
                    const SizedBox(height: 6),
                    TextFormField(
                      initialValue: quantityText,
                      keyboardType: TextInputType.number,
                      decoration: _dialogInputDecoration(
                        hintText: 'Nhập số lượng',
                      ),
                      onChanged: (value) {
                        quantityText = value;
                      },
                      validator: (value) {
                        final next = int.tryParse((value ?? '').trim());
                        if (next == null || next <= 0) {
                          return 'Số lượng phải lớn hơn 0';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    final destination = destinationText.trim();
    final quantity = int.tryParse(quantityText.trim()) ?? 0;
    final product = selectedProduct;

    if (created != true || !mounted) {
      return;
    }

    if (destination.isEmpty || product == null || quantity <= 0) {
      _showSnack('Dữ liệu phiếu xuất kho chưa hợp lệ.', isError: true);
      return;
    }

    final availableStock = _availableStockForProduct(product);
    if (availableStock == null) {
      _showSnack('Sản phẩm chưa có trong tồn kho.', isError: true);
      return;
    }

    if (quantity > availableStock) {
      _showSnack(
        'Số lượng xuất vượt tồn kho (còn $availableStock ${_productUnit(product).toLowerCase()}).',
        isError: true,
      );
      return;
    }

    final unitPrice = _productUnitPrice(product);
    final lineItem = _InventoryLineItem(
      name: product,
      quantity: quantity,
      unit: _productUnit(product),
      price: unitPrice,
    );

    final createdTicket = _ExportTicket(
      id: _nextExportId(),
      code: _nextExportCode(),
      date: DateTime.now().toIso8601String(),
      destination: destination,
      destinationAddress: destination,
      contactPerson: 'Người nhận kho',
      contactPhone: '0900000000',
      items: 1,
      status: 'pending',
      total: lineItem.total,
      note: 'Tạo từ giao diện',
      createdBy: 'Admin User',
      products: [lineItem],
    );

    setState(() {
      exportTickets = [createdTicket, ...exportTickets];
      if (activeTab == _InventoryTabType.exportTickets) {
        currentPage = 1;
      }
    });

    _syncInventoryCache();

    final remoteOk = await widget.api.postAction(
      '/inventory/exports',
      body: <String, dynamic>{
        'id': createdTicket.id,
        'code': createdTicket.code,
        'date': createdTicket.date,
        'destination': createdTicket.destination,
        'party': createdTicket.destination,
        'destinationAddress': createdTicket.destinationAddress,
        'destination_address': createdTicket.destinationAddress,
        'contactPerson': createdTicket.contactPerson,
        'contact_person': createdTicket.contactPerson,
        'contactPhone': createdTicket.contactPhone,
        'contact_phone': createdTicket.contactPhone,
        'items': createdTicket.items,
        'status': createdTicket.status,
        'total': createdTicket.total,
        'note': createdTicket.note,
        'createdBy': createdTicket.createdBy,
        'created_by': createdTicket.createdBy,
        'products': createdTicket.products
            .map(
              (item) => <String, dynamic>{
                'name': item.name,
                'quantity': item.quantity,
                'unit': item.unit,
                'price': item.price,
              },
            )
            .toList(growable: false),
      },
    );

    if (!mounted) {
      return;
    }

    if (remoteOk) {
      _showSnack('Đã tạo phiếu xuất kho mới.');
    } else {
      _showSnack(
        'Đã tạo phiếu xuất kho (chế độ cục bộ, backend chưa sẵn sàng).',
      );
    }
  }

  Future<void> _showImportDetailDialog(_ImportTicket ticket) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return _InventoryDetailDialog(
          title: 'Chi tiết phiếu nhập kho ${ticket.code}',
          maxWidth: 760,
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Đóng'),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailGrid(
                children: [
                  _DetailField(
                    label: 'Ngày nhập',
                    value: _formatDate(ticket.date),
                  ),
                  _DetailField(label: 'Người tạo', value: ticket.createdBy),
                  _DetailField(label: 'Nhà cung cấp', value: ticket.supplier),
                  _DetailField(
                    label: 'Số điện thoại',
                    value: ticket.supplierPhone,
                  ),
                  _DetailField(
                    label: 'Địa chỉ',
                    value: ticket.supplierAddress,
                    takeFullWidth: true,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Danh sách sản phẩm',
                style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              _ProductLinesTable(lines: ticket.products),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'Tổng tiền:',
                    style: TextStyle(color: AppColors.mutedForeground),
                  ),
                  const Spacer(),
                  Text(
                    formatMoney(ticket.total),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _DetailField(label: 'Ghi chú', value: ticket.note),
              const SizedBox(height: 10),
              const Text(
                'Trạng thái',
                style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              _importStatusBadge(ticket.status),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showExportDetailDialog(_ExportTicket ticket) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return _InventoryDetailDialog(
          title: 'Chi tiết phiếu xuất kho ${ticket.code}',
          maxWidth: 760,
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Đóng'),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _DetailGrid(
                children: [
                  _DetailField(
                    label: 'Ngày xuất',
                    value: _formatDate(ticket.date),
                  ),
                  _DetailField(label: 'Người tạo', value: ticket.createdBy),
                  _DetailField(label: 'Đích đến', value: ticket.destination),
                  _DetailField(
                    label: 'Người nhận',
                    value: ticket.contactPerson,
                  ),
                  _DetailField(
                    label: 'Địa chỉ',
                    value: ticket.destinationAddress,
                  ),
                  _DetailField(
                    label: 'Số điện thoại',
                    value: ticket.contactPhone,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Danh sách sản phẩm',
                style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              _ProductLinesTable(lines: ticket.products),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Text(
                    'Tổng tiền:',
                    style: TextStyle(color: AppColors.mutedForeground),
                  ),
                  const Spacer(),
                  Text(
                    formatMoney(ticket.total),
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _DetailField(label: 'Ghi chú', value: ticket.note),
              const SizedBox(height: 10),
              const Text(
                'Trạng thái',
                style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              _exportStatusBadge(ticket.status),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showExportConfirmDialog(_ExportTicket ticket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return _InventoryFormDialog(
          title: 'Xác nhận xuất kho',
          cancelLabel: 'Hủy',
          submitLabel: 'Xác nhận xuất kho',
          onCancel: () => Navigator.pop(dialogContext, false),
          onSubmit: () => Navigator.pop(dialogContext, true),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Bạn có chắc chắn muốn xác nhận xuất kho phiếu ${ticket.code} không?',
                style: const TextStyle(color: AppColors.mutedForeground),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.muted.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  children: [
                    _ConfirmRow(label: 'Đích đến', value: ticket.destination),
                    const SizedBox(height: 6),
                    _ConfirmRow(
                      label: 'Số mặt hàng',
                      value: '${ticket.items} mặt hàng',
                    ),
                    const SizedBox(height: 6),
                    _ConfirmRow(
                      label: 'Tổng tiền',
                      value: formatMoney(ticket.total),
                      highlight: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Sau khi xác nhận, hàng sẽ được xuất khỏi kho và trạng thái sẽ chuyển sang "Hoàn thành".',
                style: TextStyle(
                  color: AppColors.mutedForeground,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    final stockError = _validateExportStock(ticket);
    if (stockError != null) {
      _showSnack(stockError, isError: true);
      return;
    }

    setState(() {
      exportTickets = exportTickets
          .map(
            (item) => item.id == ticket.id
                ? item.copyWith(status: 'completed')
                : item,
          )
          .toList(growable: false);

      stockItems = _applyExportToStock(stockItems, ticket);
    });

    _syncInventoryCache();

    _showSnack('Đã xác nhận xuất kho ${ticket.code}.');
  }

  ButtonStyle _compactButtonStyle(BuildContext context) {
    return OutlinedButton.styleFrom(
      minimumSize: const Size(0, 32),
      maximumSize: const Size(double.infinity, 32),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      textStyle: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ).copyWith(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered)) {
          return AppColors.muted.withValues(alpha: 0.5);
        }
        return Colors.transparent;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered)) {
          return const BorderSide(color: AppColors.accent);
        }
        return const BorderSide(color: AppColors.border);
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return AppColors.mutedForeground.withValues(alpha: 0.5);
        }
        return AppColors.foreground;
      }),
    );
  }

  ButtonStyle _compactPrimaryButtonStyle(BuildContext context) {
    return ElevatedButton.styleFrom(
      minimumSize: const Size(0, 32),
      maximumSize: const Size(double.infinity, 32),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      textStyle: Theme.of(
        context,
      ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.primaryForeground,
      disabledBackgroundColor: AppColors.primary,
      disabledForegroundColor: AppColors.primaryForeground,
    ).copyWith(
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return const Color(0xFF0C5EB9);
        }
        if (states.contains(WidgetState.hovered)) {
          return const Color(0xFF0F68CA);
        }
        return AppColors.primary;
      }),
    );
  }

  InputDecoration _dialogInputDecoration({required String hintText}) {
    return InputDecoration(
      hintText: hintText,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.destructive),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.destructive),
      ),
    );
  }

  Widget _buildStockTab(BuildContext context) {
    if (stockItems.isEmpty) {
      return _InventoryStateView(
        icon: Icons.inventory_2_outlined,
        title: 'Chưa có sản phẩm trong kho',
        message: 'Hãy nhập hàng để bắt đầu quản lý tồn kho',
      );
    }

    final totalPages = (stockItems.length / itemsPerPage).ceil().clamp(1, 999);
    final page = _normalizePage(totalPages);
    final pageData = _slicePage(stockItems, page);

    return _InventoryTableCard(
      title: 'Danh sách tồn kho',
      headerAction: OutlinedButton.icon(
        onPressed: _handleExportReport,
        style: _compactButtonStyle(context),
        icon: const Icon(Icons.download_rounded, size: 16),
        label: const Text('Xuất báo cáo'),
      ),
      columns: const [
        _InventoryTableColumn(title: 'Sản phẩm', width: 280),
        _InventoryTableColumn(title: 'Số lượng', width: 140),
        _InventoryTableColumn(title: 'Đơn vị', width: 120),
        _InventoryTableColumn(title: 'Vị trí', width: 150),
        _InventoryTableColumn(title: 'Trạng thái', width: 130),
      ],
      rows: pageData
          .map(
            (item) => [
              Text(
                item.name,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                formatNumber(item.quantity),
                style: const TextStyle(fontSize: 16),
              ),
              Text(
                item.unit,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.mutedForeground,
                ),
              ),
              Text(item.location, style: const TextStyle(fontSize: 14)),
              _stockStatusBadge(item.status),
            ],
          )
          .toList(growable: false),
      footer: _InventoryPaginationBar(
        currentPage: page,
        totalPages: totalPages,
        onPageChange: (nextPage) {
          if (nextPage < 1 || nextPage > totalPages) {
            return;
          }
          setState(() => currentPage = nextPage);
        },
        itemsPerPage: itemsPerPage,
        totalItems: stockItems.length,
        compactButtonStyle: _compactButtonStyle(context),
        compactPrimaryButtonStyle: _compactPrimaryButtonStyle(context),
      ),
    );
  }

  Widget _buildImportTab(BuildContext context) {
    if (importTickets.isEmpty) {
      return _InventoryStateView(
        icon: Icons.inventory_2_outlined,
        title: 'Chưa có phiếu nhập kho',
        message: 'Tạo phiếu nhập kho để bắt đầu nhập hàng vào kho',
        action: ElevatedButton.icon(
          onPressed: _showCreateImportDialog,
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text('Tạo phiếu nhập đầu tiên'),
          style: _compactPrimaryButtonStyle(context),
        ),
      );
    }

    final totalPages = (importTickets.length / itemsPerPage).ceil().clamp(
      1,
      999,
    );
    final page = _normalizePage(totalPages);
    final pageData = _slicePage(importTickets, page);

    return _InventoryTableCard(
      title: 'Phiếu nhập kho',
      headerAction: ElevatedButton.icon(
        onPressed: _showCreateImportDialog,
        style: _compactPrimaryButtonStyle(context),
        icon: const Icon(Icons.add_rounded, size: 16),
        label: const Text('Tạo phiếu nhập'),
      ),
      columns: const [
        _InventoryTableColumn(title: 'Mã phiếu', width: 120),
        _InventoryTableColumn(title: 'Ngày nhập', width: 130),
        _InventoryTableColumn(title: 'Nhà cung cấp', width: 260),
        _InventoryTableColumn(title: 'Số mặt hàng', width: 130),
        _InventoryTableColumn(title: 'Trạng thái', width: 130),
        _InventoryTableColumn(title: 'Thao tác', width: 150),
      ],
      rows: pageData
          .map(
            (item) => [
              Text(
                item.code,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                _formatDate(item.date),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.mutedForeground,
                ),
              ),
              Text(item.supplier, style: const TextStyle(fontSize: 16)),
              Text(
                '${item.items} mặt hàng',
                style: const TextStyle(fontSize: 14),
              ),
              _importStatusBadge(item.status),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _InventoryIconActionButton(
                    icon: Icons.visibility_outlined,
                    tooltip: 'Xem chi tiết',
                    onPressed: () => _showImportDetailDialog(item),
                  ),
                  if (item.status == 'pending') ...[
                    const SizedBox(width: 8),
                    _InventoryIconActionButton(
                      icon: Icons.check_circle_outline_rounded,
                      tooltip: 'Duyệt phiếu',
                      color: AppColors.success,
                      onPressed: () => _approveImport(item),
                    ),
                    const SizedBox(width: 8),
                    _InventoryIconActionButton(
                      icon: Icons.cancel_outlined,
                      tooltip: 'Từ chối phiếu',
                      color: AppColors.destructive,
                      onPressed: () => _rejectImport(item),
                    ),
                  ],
                ],
              ),
            ],
          )
          .toList(growable: false),
      footer: _InventoryPaginationBar(
        currentPage: page,
        totalPages: totalPages,
        onPageChange: (nextPage) {
          if (nextPage < 1 || nextPage > totalPages) {
            return;
          }
          setState(() => currentPage = nextPage);
        },
        itemsPerPage: itemsPerPage,
        totalItems: importTickets.length,
        compactButtonStyle: _compactButtonStyle(context),
        compactPrimaryButtonStyle: _compactPrimaryButtonStyle(context),
      ),
    );
  }

  Widget _buildExportTab(BuildContext context) {
    if (exportTickets.isEmpty) {
      return _InventoryStateView(
        icon: Icons.inventory_2_outlined,
        title: 'Chưa có phiếu xuất kho',
        message: 'Tạo phiếu xuất kho để bắt đầu xuất hàng ra khỏi kho',
        action: ElevatedButton.icon(
          onPressed: _showCreateExportDialog,
          icon: const Icon(Icons.add_rounded, size: 16),
          label: const Text('Tạo phiếu xuất đầu tiên'),
          style: _compactPrimaryButtonStyle(context),
        ),
      );
    }

    final totalPages = (exportTickets.length / itemsPerPage).ceil().clamp(
      1,
      999,
    );
    final page = _normalizePage(totalPages);
    final pageData = _slicePage(exportTickets, page);

    return _InventoryTableCard(
      title: 'Phiếu xuất kho',
      headerAction: ElevatedButton.icon(
        onPressed: _showCreateExportDialog,
        style: _compactPrimaryButtonStyle(context),
        icon: const Icon(Icons.add_rounded, size: 16),
        label: const Text('Tạo phiếu xuất'),
      ),
      columns: const [
        _InventoryTableColumn(title: 'Mã phiếu', width: 120),
        _InventoryTableColumn(title: 'Ngày xuất', width: 130),
        _InventoryTableColumn(title: 'Đích đến', width: 260),
        _InventoryTableColumn(title: 'Số mặt hàng', width: 130),
        _InventoryTableColumn(title: 'Trạng thái', width: 130),
        _InventoryTableColumn(title: 'Thao tác', width: 150),
      ],
      rows: pageData
          .map(
            (item) => [
              Text(
                item.code,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                _formatDate(item.date),
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.mutedForeground,
                ),
              ),
              Text(item.destination, style: const TextStyle(fontSize: 16)),
              Text(
                '${item.items} mặt hàng',
                style: const TextStyle(fontSize: 14),
              ),
              _exportStatusBadge(item.status),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _InventoryIconActionButton(
                    icon: Icons.visibility_outlined,
                    tooltip: 'Xem chi tiết',
                    onPressed: () => _showExportDetailDialog(item),
                  ),
                  if (item.status == 'pending') ...[
                    const SizedBox(width: 8),
                    _InventoryIconActionButton(
                      icon: Icons.check_circle_outline_rounded,
                      tooltip: 'Xác nhận xuất kho',
                      color: AppColors.success,
                      onPressed: () => _showExportConfirmDialog(item),
                    ),
                  ],
                ],
              ),
            ],
          )
          .toList(growable: false),
      footer: _InventoryPaginationBar(
        currentPage: page,
        totalPages: totalPages,
        onPageChange: (nextPage) {
          if (nextPage < 1 || nextPage > totalPages) {
            return;
          }
          setState(() => currentPage = nextPage);
        },
        itemsPerPage: itemsPerPage,
        totalItems: exportTickets.length,
        compactButtonStyle: _compactButtonStyle(context),
        compactPrimaryButtonStyle: _compactPrimaryButtonStyle(context),
      ),
    );
  }

  Widget _buildActiveTab(BuildContext context) {
    return switch (activeTab) {
      _InventoryTabType.stock => _buildStockTab(context),
      _InventoryTabType.importTickets => _buildImportTab(context),
      _InventoryTabType.exportTickets => _buildExportTab(context),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: 'Quản lý kho hàng',
          subtitle: 'Theo dõi tồn kho, nhập xuất vật liệu',
          trailing: OutlinedButton(
            onPressed: isLoading
                ? null
                : () => _loadInventory(showLoader: true),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(40, 40),
              padding: EdgeInsets.zero,
            ),
            child: const Icon(Icons.refresh_rounded, size: 18),
          ),
        ),
        const SizedBox(height: 24),
        if (isLoading)
          const _InventoryLoadingStateView()
        else if (hasError)
          _InventoryStateView(
            icon: Icons.error_outline_rounded,
            title: 'Lỗi tải dữ liệu',
            message: 'Không thể kết nối đến máy chủ. Vui lòng thử lại sau.',
            isError: true,
            action: ElevatedButton(
              onPressed: () => _loadInventory(showLoader: true),
              child: const Text('Thử lại'),
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _InventoryTabs(activeTab: activeTab, onChanged: _setActiveTab),
              const SizedBox(height: 24),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                child: KeyedSubtree(
                  key: ValueKey(activeTab.name),
                  child: _buildActiveTab(context),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

String _formatDate(String value) {
  final parsed = DateTime.tryParse(value);
  if (parsed == null) {
    return value;
  }

  final day = parsed.day.toString().padLeft(2, '0');
  final month = parsed.month.toString().padLeft(2, '0');
  final year = parsed.year.toString();
  return '$day/$month/$year';
}

Widget _stockStatusBadge(String status) {
  if (status == 'low') {
    return const _InventoryBadge(
      label: 'Sắp hết',
      background: AppColors.destructive,
      foreground: AppColors.destructiveForeground,
      borderColor: Colors.transparent,
    );
  }

  return const _InventoryBadge(
    label: 'Bình thường',
    background: Colors.transparent,
    foreground: AppColors.foreground,
    borderColor: AppColors.border,
  );
}

Widget _importStatusBadge(String status) {
  return switch (status) {
    'approved' => const _InventoryBadge(
      label: 'Đã duyệt',
      background: AppColors.primary,
      foreground: AppColors.primaryForeground,
      borderColor: Colors.transparent,
    ),
    'rejected' => const _InventoryBadge(
      label: 'Đã từ chối',
      background: AppColors.destructive,
      foreground: AppColors.destructiveForeground,
      borderColor: Colors.transparent,
    ),
    _ => const _InventoryBadge(
      label: 'Chờ duyệt',
      background: AppColors.secondary,
      foreground: AppColors.secondaryForeground,
      borderColor: Colors.transparent,
    ),
  };
}

Widget _exportStatusBadge(String status) {
  return switch (status) {
    'completed' => const _InventoryBadge(
      label: 'Hoàn thành',
      background: Colors.transparent,
      foreground: AppColors.foreground,
      borderColor: AppColors.border,
    ),
    _ => const _InventoryBadge(
      label: 'Chờ xuất kho',
      background: AppColors.secondary,
      foreground: AppColors.secondaryForeground,
      borderColor: Colors.transparent,
    ),
  };
}

class _InventoryTabs extends StatelessWidget {
  const _InventoryTabs({required this.activeTab, required this.onChanged});

  final _InventoryTabType activeTab;
  final ValueChanged<_InventoryTabType> onChanged;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: AppColors.muted.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _InventoryTabButton(
                label: 'Tồn kho',
                isActive: activeTab == _InventoryTabType.stock,
                onTap: () => onChanged(_InventoryTabType.stock),
              ),
              const SizedBox(width: 4),
              _InventoryTabButton(
                label: 'Nhập kho',
                isActive: activeTab == _InventoryTabType.importTickets,
                onTap: () => onChanged(_InventoryTabType.importTickets),
              ),
              const SizedBox(width: 4),
              _InventoryTabButton(
                label: 'Xuất kho',
                isActive: activeTab == _InventoryTabType.exportTickets,
                onTap: () => onChanged(_InventoryTabType.exportTickets),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InventoryTabButton extends StatefulWidget {
  const _InventoryTabButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_InventoryTabButton> createState() => _InventoryTabButtonState();
}

class _InventoryTabButtonState extends State<_InventoryTabButton> {
  bool isHovering = false;
  bool isPressing = false;

  @override
  Widget build(BuildContext context) {
    final fillColor = widget.isActive
        ? AppColors.card
        : isPressing
        ? AppColors.muted.withValues(alpha: 0.75)
        : isHovering
        ? AppColors.background.withValues(alpha: 0.92)
        : Colors.transparent;

    final borderColor = widget.isActive
        ? Colors.transparent
        : isPressing
        ? AppColors.border.withValues(alpha: 0.9)
        : isHovering
        ? AppColors.border.withValues(alpha: 0.7)
        : Colors.transparent;

    return MouseRegion(
      onEnter: (_) => setState(() => isHovering = true),
      onExit: (_) => setState(() => isHovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => isPressing = true),
        onTapUp: (_) => setState(() => isPressing = false),
        onTapCancel: () => setState(() => isPressing = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          alignment: Alignment.center,
          constraints: const BoxConstraints(minWidth: 90, minHeight: 32),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              color: widget.isActive
                  ? AppColors.foreground
                  : AppColors.mutedForeground,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _InventoryTableColumn {
  const _InventoryTableColumn({required this.title, required this.width});

  final String title;
  final double width;
}

class _InventoryTableCard extends StatelessWidget {
  const _InventoryTableCard({
    required this.title,
    required this.headerAction,
    required this.columns,
    required this.rows,
    required this.footer,
  });

  final String title;
  final Widget headerAction;
  final List<_InventoryTableColumn> columns;
  final List<List<Widget>> rows;
  final Widget footer;

  double get _baseTableWidth {
    var sum = 0.0;
    for (final column in columns) {
      sum += column.width;
    }
    return sum;
  }

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final baseTableWidth = _baseTableWidth;
          final minDesktopTableWidth = math.max(baseTableWidth, 1080.0);
          final tableWidth = constraints.maxWidth > minDesktopTableWidth
              ? constraints.maxWidth
              : minDesktopTableWidth;
          final widthScale = baseTableWidth > 0
              ? tableWidth / baseTableWidth
              : 1.0;

          final scaledColumns = [
            for (final column in columns)
              _InventoryTableColumn(
                title: column.title,
                width: column.width * widthScale,
              ),
          ];

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    headerAction,
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: Column(
                    children: [
                      Container(
                        color: AppColors.muted.withValues(alpha: 0.5),
                        child: Row(
                          children: [
                            for (final column in scaledColumns)
                              SizedBox(
                                width: column.width,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Text(
                                    column.title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      for (var index = 0; index < rows.length; index++)
                        _InventoryTableDataRow(
                          columns: scaledColumns,
                          cells: rows[index],
                          drawBottomBorder: true,
                        ),
                    ],
                  ),
                ),
              ),
              footer,
            ],
          );
        },
      ),
    );
  }
}

class _InventoryTableDataRow extends StatefulWidget {
  const _InventoryTableDataRow({
    required this.columns,
    required this.cells,
    required this.drawBottomBorder,
  });

  final List<_InventoryTableColumn> columns;
  final List<Widget> cells;
  final bool drawBottomBorder;

  @override
  State<_InventoryTableDataRow> createState() => _InventoryTableDataRowState();
}

class _InventoryTableDataRowState extends State<_InventoryTableDataRow> {
  bool isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => isHovering = true),
      onExit: (_) => setState(() => isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: isHovering
              ? AppColors.muted.withValues(alpha: 0.3)
              : Colors.transparent,
          border: Border(
            bottom: widget.drawBottomBorder
                ? const BorderSide(color: AppColors.border)
                : BorderSide.none,
          ),
        ),
        child: Row(
          children: [
            for (var i = 0; i < widget.columns.length; i++)
              SizedBox(
                width: widget.columns[i].width,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: widget.cells[i],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InventoryPaginationBar extends StatelessWidget {
  const _InventoryPaginationBar({
    required this.currentPage,
    required this.totalPages,
    required this.onPageChange,
    required this.itemsPerPage,
    required this.totalItems,
    required this.compactButtonStyle,
    required this.compactPrimaryButtonStyle,
  });

  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChange;
  final int itemsPerPage;
  final int totalItems;
  final ButtonStyle compactButtonStyle;
  final ButtonStyle compactPrimaryButtonStyle;

  List<Object> _getPageNumbers() {
    final pages = <Object>[];

    if (totalPages <= 7) {
      for (var i = 1; i <= totalPages; i++) {
        pages.add(i);
      }
      return pages;
    }

    if (currentPage <= 3) {
      pages.addAll([1, 2, 3, 4, '...', totalPages]);
      return pages;
    }

    if (currentPage >= totalPages - 2) {
      pages.addAll([
        1,
        '...',
        totalPages - 3,
        totalPages - 2,
        totalPages - 1,
        totalPages,
      ]);
      return pages;
    }

    pages.addAll([
      1,
      '...',
      currentPage - 1,
      currentPage,
      currentPage + 1,
      '...',
      totalPages,
    ]);
    return pages;
  }

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) {
      return const SizedBox.shrink();
    }

    final startItem = (currentPage - 1) * itemsPerPage + 1;
    final endItem = math.min(currentPage * itemsPerPage, totalItems);

    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton(
          onPressed: currentPage > 1
              ? () => onPageChange(currentPage - 1)
              : null,
          style: compactButtonStyle,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.chevron_left_rounded, size: 16),
              SizedBox(width: 2),
              Text('Trước'),
            ],
          ),
        ),
        const SizedBox(width: 8),
        for (final page in _getPageNumbers())
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: page == '...'
                ? const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Text(
                      '...',
                      style: TextStyle(color: AppColors.mutedForeground),
                    ),
                  )
                : (page as int) == currentPage
                ? ElevatedButton(
                    onPressed: null,
                    style: compactPrimaryButtonStyle.copyWith(
                      minimumSize: WidgetStateProperty.all(const Size(36, 32)),
                      maximumSize: WidgetStateProperty.all(const Size(36, 32)),
                      padding: WidgetStateProperty.all(EdgeInsets.zero),
                    ),
                    child: Text('$page'),
                  )
                : OutlinedButton(
                    onPressed: () => onPageChange(page),
                    style: compactButtonStyle.copyWith(
                      minimumSize: WidgetStateProperty.all(const Size(36, 32)),
                      maximumSize: WidgetStateProperty.all(const Size(36, 32)),
                      padding: WidgetStateProperty.all(EdgeInsets.zero),
                    ),
                    child: Text('$page'),
                  ),
          ),
        const SizedBox(width: 4),
        OutlinedButton(
          onPressed: currentPage < totalPages
              ? () => onPageChange(currentPage + 1)
              : null,
          style: compactButtonStyle,
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Sau'),
              SizedBox(width: 2),
              Icon(Icons.chevron_right_rounded, size: 16),
            ],
          ),
        ),
      ],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 980) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Hiển thị $startItem đến $endItem trong tổng số $totalItems mục',
                  style: const TextStyle(color: AppColors.mutedForeground),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: controls,
                ),
              ],
            );
          }

          return Row(
            children: [
              Text(
                'Hiển thị $startItem đến $endItem trong tổng số $totalItems mục',
                style: const TextStyle(color: AppColors.mutedForeground),
              ),
              const Spacer(),
              controls,
            ],
          );
        },
      ),
    );
  }
}

class _InventoryBadge extends StatelessWidget {
  const _InventoryBadge({
    required this.label,
    required this.background,
    required this.foreground,
    required this.borderColor,
  });

  final String label;
  final Color background;
  final Color foreground;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
      ),
    );
  }
}

class _InventoryStateView extends StatelessWidget {
  const _InventoryStateView({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.isError = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 64,
                color: isError
                    ? AppColors.destructive
                    : AppColors.mutedForeground,
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                message,
                style: const TextStyle(color: AppColors.mutedForeground),
                textAlign: TextAlign.center,
              ),
              if (action != null) ...[const SizedBox(height: 16), action!],
            ],
          ),
        ),
      ),
    );
  }
}

class _InventoryLoadingStateView extends StatelessWidget {
  const _InventoryLoadingStateView();

  @override
  Widget build(BuildContext context) {
    return AppPanel(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: const [
          _SkeletonBar(height: 36, widthFactor: 1),
          SizedBox(height: 12),
          _SkeletonBar(height: 46, widthFactor: 1),
          SizedBox(height: 12),
          _SkeletonBar(height: 280, widthFactor: 1),
        ],
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({required this.height, required this.widthFactor});

  final double height;
  final double widthFactor;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Align(
          alignment: Alignment.centerLeft,
          child: Container(
            width: constraints.maxWidth * widthFactor,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.muted.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      },
    );
  }
}

class _InventoryIconActionButton extends StatelessWidget {
  const _InventoryIconActionButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    const hoverBackgroundColor = AppColors.accent;
    const pressedBackgroundColor = Color(0xFFA84D00);

    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 36, height: 32),
      style: ButtonStyle(
        minimumSize: WidgetStateProperty.all(const Size(36, 32)),
        maximumSize: WidgetStateProperty.all(const Size(36, 32)),
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.pressed)) {
            return pressedBackgroundColor;
          }
          if (states.contains(WidgetState.hovered)) {
            return hoverBackgroundColor;
          }
          return Colors.transparent;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (color != null) {
            return color!;
          }

          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return AppColors.accentForeground;
          }

          return AppColors.foreground;
        }),
        overlayColor: WidgetStateProperty.all(Colors.transparent),
      ),
      icon: Icon(icon, size: 16),
    );
  }
}

class _DialogLabel extends StatelessWidget {
  const _DialogLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: AppColors.mutedForeground,
        fontWeight: FontWeight.w500,
        fontSize: 13,
      ),
    );
  }
}

class _InventoryFormDialog extends StatelessWidget {
  const _InventoryFormDialog({
    required this.title,
    required this.child,
    required this.cancelLabel,
    required this.submitLabel,
    required this.onCancel,
    required this.onSubmit,
  });

  final String title;
  final Widget child;
  final String cancelLabel;
  final String submitLabel;
  final VoidCallback onCancel;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 460,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                child,
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: onCancel,
                      child: Text(cancelLabel),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: onSubmit,
                      child: Text(submitLabel),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InventoryDetailDialog extends StatelessWidget {
  const _InventoryDetailDialog({
    required this.title,
    required this.child,
    required this.actions,
    this.maxWidth = 760,
  });

  final String title;
  final Widget child;
  final List<Widget> actions;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),
                child,
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: actions,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailGrid extends StatelessWidget {
  const _DetailGrid({required this.children});

  final List<_DetailField> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 620;
        if (isNarrow) {
          return Column(
            children: [
              for (final child in children) ...[
                child,
                const SizedBox(height: 10),
              ],
            ],
          );
        }

        return Wrap(
          spacing: 18,
          runSpacing: 10,
          children: [
            for (final child in children)
              SizedBox(
                width: child.takeFullWidth
                    ? constraints.maxWidth
                    : (constraints.maxWidth - 18) / 2,
                child: child,
              ),
          ],
        );
      },
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({
    required this.label,
    required this.value,
    this.takeFullWidth = false,
  });

  final String label;
  final String value;
  final bool takeFullWidth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _ProductLinesTable extends StatelessWidget {
  const _ProductLinesTable({required this.lines});

  final List<_InventoryLineItem> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(10),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 640),
          child: Column(
            children: [
              Container(
                color: AppColors.muted.withValues(alpha: 0.5),
                child: const Row(
                  children: [
                    _LineHeaderCell(title: 'Sản phẩm', width: 250),
                    _LineHeaderCell(title: 'Số lượng', width: 130),
                    _LineHeaderCell(title: 'Đơn giá', width: 130),
                    _LineHeaderCell(title: 'Thành tiền', width: 130),
                  ],
                ),
              ),
              for (var i = 0; i < lines.length; i++)
                Container(
                  decoration: const BoxDecoration(
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    children: [
                      _LineBodyCell(text: lines[i].name, width: 250),
                      _LineBodyCell(
                        text: '${lines[i].quantity} ${lines[i].unit}',
                        width: 130,
                      ),
                      _LineBodyCell(
                        text: formatMoney(lines[i].price),
                        width: 130,
                      ),
                      _LineBodyCell(
                        text: formatMoney(lines[i].total),
                        width: 130,
                        bold: true,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LineHeaderCell extends StatelessWidget {
  const _LineHeaderCell({required this.title, required this.width});

  final String title;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Text(
          title,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _LineBodyCell extends StatelessWidget {
  const _LineBodyCell({
    required this.text,
    required this.width,
    this.bold = false,
  });

  final String text;
  final double width;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 13,
            fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _ConfirmRow extends StatelessWidget {
  const _ConfirmRow({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mutedForeground,
            fontSize: 13,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: highlight ? AppColors.primary : AppColors.foreground,
          ),
        ),
      ],
    );
  }
}

class _StockItem {
  const _StockItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.location,
    required this.status,
  });

  factory _StockItem.fromMap(Map<String, dynamic> map) {
    final quantity = _toInt(map['quantity']);
    final rawStatus = (map['status'] ?? '').toString();

    return _StockItem(
      id: _toInt(map['id']),
      name: (map['name'] ?? '').toString(),
      quantity: quantity,
      unit: (map['unit'] ?? '').toString(),
      location: (map['location'] ?? '').toString(),
      status: rawStatus.isNotEmpty
          ? rawStatus
          : (quantity <= 100 ? 'low' : 'normal'),
    );
  }

  final int id;
  final String name;
  final int quantity;
  final String unit;
  final String location;
  final String status;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'location': location,
      'status': status,
    };
  }
}

class _InventoryLineItem {
  const _InventoryLineItem({
    required this.name,
    required this.quantity,
    required this.unit,
    required this.price,
  });

  factory _InventoryLineItem.fromMap(Map<String, dynamic> map) {
    return _InventoryLineItem(
      name: (map['name'] ?? map['productName'] ?? '').toString(),
      quantity: _toInt(map['quantity']),
      unit: (map['unit'] ?? '').toString(),
      price: _toInt(map['price']),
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

class _ImportTicket {
  const _ImportTicket({
    required this.id,
    required this.code,
    required this.date,
    required this.supplier,
    required this.supplierPhone,
    required this.supplierAddress,
    required this.items,
    required this.status,
    required this.total,
    required this.note,
    required this.createdBy,
    required this.products,
  });

  factory _ImportTicket.fromMap(Map<String, dynamic> map) {
    return _ImportTicket(
      id: _toInt(map['id']),
      code: (map['code'] ?? '').toString(),
      date: (map['date'] ?? '').toString(),
      supplier: (map['supplier'] ?? map['party'] ?? '').toString(),
      supplierPhone: (map['supplierPhone'] ?? map['supplier_phone'] ?? '')
          .toString(),
      supplierAddress: (map['supplierAddress'] ?? map['supplier_address'] ?? '')
          .toString(),
      items: _toInt(map['items']),
      status: (map['status'] ?? 'pending').toString(),
      total: _toInt(map['total']),
      note: (map['note'] ?? '').toString(),
      createdBy: (map['createdBy'] ?? map['created_by'] ?? '').toString(),
      products: _parseLineItems(map['products']),
    );
  }

  final int id;
  final String code;
  final String date;
  final String supplier;
  final String supplierPhone;
  final String supplierAddress;
  final int items;
  final String status;
  final int total;
  final String note;
  final String createdBy;
  final List<_InventoryLineItem> products;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'code': code,
      'date': date,
      'supplier': supplier,
      'supplierPhone': supplierPhone,
      'supplierAddress': supplierAddress,
      'items': items,
      'status': status,
      'total': total,
      'note': note,
      'createdBy': createdBy,
      'products': products.map((item) => item.toMap()).toList(growable: false),
    };
  }

  _ImportTicket copyWith({String? status}) {
    return _ImportTicket(
      id: id,
      code: code,
      date: date,
      supplier: supplier,
      supplierPhone: supplierPhone,
      supplierAddress: supplierAddress,
      items: items,
      status: status ?? this.status,
      total: total,
      note: note,
      createdBy: createdBy,
      products: products,
    );
  }
}

class _ExportTicket {
  const _ExportTicket({
    required this.id,
    required this.code,
    required this.date,
    required this.destination,
    required this.destinationAddress,
    required this.contactPerson,
    required this.contactPhone,
    required this.items,
    required this.status,
    required this.total,
    required this.note,
    required this.createdBy,
    required this.products,
  });

  factory _ExportTicket.fromMap(Map<String, dynamic> map) {
    return _ExportTicket(
      id: _toInt(map['id']),
      code: (map['code'] ?? '').toString(),
      date: (map['date'] ?? '').toString(),
      destination: (map['destination'] ?? map['party'] ?? '').toString(),
      destinationAddress:
          (map['destinationAddress'] ?? map['destination_address'] ?? '')
              .toString(),
      contactPerson: (map['contactPerson'] ?? map['contact_person'] ?? '')
          .toString(),
      contactPhone: (map['contactPhone'] ?? map['contact_phone'] ?? '')
          .toString(),
      items: _toInt(map['items']),
      status: (map['status'] ?? 'pending').toString(),
      total: _toInt(map['total']),
      note: (map['note'] ?? '').toString(),
      createdBy: (map['createdBy'] ?? map['created_by'] ?? '').toString(),
      products: _parseLineItems(map['products']),
    );
  }

  final int id;
  final String code;
  final String date;
  final String destination;
  final String destinationAddress;
  final String contactPerson;
  final String contactPhone;
  final int items;
  final String status;
  final int total;
  final String note;
  final String createdBy;
  final List<_InventoryLineItem> products;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'code': code,
      'date': date,
      'destination': destination,
      'destinationAddress': destinationAddress,
      'contactPerson': contactPerson,
      'contactPhone': contactPhone,
      'items': items,
      'status': status,
      'total': total,
      'note': note,
      'createdBy': createdBy,
      'products': products.map((item) => item.toMap()).toList(growable: false),
    };
  }

  _ExportTicket copyWith({String? status}) {
    return _ExportTicket(
      id: id,
      code: code,
      date: date,
      destination: destination,
      destinationAddress: destinationAddress,
      contactPerson: contactPerson,
      contactPhone: contactPhone,
      items: items,
      status: status ?? this.status,
      total: total,
      note: note,
      createdBy: createdBy,
      products: products,
    );
  }
}

int _toInt(dynamic value) {
  if (value is int) {
    return value;
  }
  if (value is double) {
    return value.round();
  }
  return int.tryParse('$value') ?? 0;
}

List<_InventoryLineItem> _parseLineItems(dynamic rawProducts) {
  final products = <_InventoryLineItem>[];

  if (rawProducts is List) {
    for (final item in rawProducts) {
      if (item is Map) {
        products.add(
          _InventoryLineItem.fromMap(Map<String, dynamic>.from(item)),
        );
      }
    }
  }

  return products;
}
