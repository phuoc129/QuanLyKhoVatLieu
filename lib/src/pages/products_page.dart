import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../core/formatters.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';
import '../widgets/app_toast.dart';

enum _ProductMenuAction { copyCode, duplicate, viewDetail, edit, delete, close }

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key, required this.api});

  final WarehouseApi api;

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  final TextEditingController searchController = TextEditingController();

  static const List<_Product> _fallbackProducts = [
    _Product(
      id: 1,
      name: 'Xi măng PCB40',
      category: 'Xi măng',
      price: 85000,
      quantity: 1200,
      unit: 'Bao',
      status: 'in_stock',
      bestSeller: true,
      margin: 25,
    ),
    _Product(
      id: 2,
      name: 'Gạch ống 4 lỗ',
      category: 'Gạch',
      price: 1200,
      quantity: 5000,
      unit: 'Viên',
      status: 'in_stock',
      fastMoving: true,
      margin: 18,
    ),
    _Product(
      id: 3,
      name: 'Sắt thép D10',
      category: 'Sắt thép',
      price: 175000,
      quantity: 300,
      unit: 'Cây',
      status: 'low_stock',
      needReorder: true,
      margin: 15,
    ),
    _Product(
      id: 4,
      name: 'Cát xây dựng',
      category: 'Cát đá',
      price: 450000,
      quantity: 50,
      unit: 'Khối',
      status: 'in_stock',
      lowProfit: true,
      margin: 8,
    ),
    _Product(
      id: 5,
      name: 'Đá 1x2',
      category: 'Cát đá',
      price: 380000,
      quantity: 80,
      unit: 'Khối',
      status: 'in_stock',
      margin: 22,
    ),
    _Product(
      id: 6,
      name: 'Gạch men 60x60',
      category: 'Gạch',
      price: 85000,
      quantity: 800,
      unit: 'Viên',
      status: 'in_stock',
      bestSeller: true,
      fastMoving: true,
      margin: 28,
    ),
    _Product(
      id: 7,
      name: 'Sơn Nippon nội thất',
      category: 'Sơn',
      price: 325000,
      quantity: 140,
      unit: 'Thùng',
      status: 'in_stock',
      margin: 19,
    ),
    _Product(
      id: 8,
      name: 'Ống PVC phi 90',
      category: 'Ống nước',
      price: 185000,
      quantity: 260,
      unit: 'Cây',
      status: 'in_stock',
      margin: 17,
    ),
    _Product(
      id: 9,
      name: 'Dây điện Cadivi 2.5',
      category: 'Điện nước',
      price: 1450000,
      quantity: 35,
      unit: 'Cuộn',
      status: 'low_stock',
      needReorder: true,
      margin: 12,
    ),
    _Product(
      id: 10,
      name: 'Keo dán gạch Weber',
      category: 'Vật tư hoàn thiện',
      price: 98000,
      quantity: 0,
      unit: 'Bao',
      status: 'out_of_stock',
      needReorder: true,
      margin: 11,
    ),
    _Product(
      id: 11,
      name: 'Gạch granite 80x80',
      category: 'Gạch',
      price: 165000,
      quantity: 420,
      unit: 'Viên',
      status: 'in_stock',
      fastMoving: true,
      margin: 24,
    ),
    _Product(
      id: 12,
      name: 'Thép hộp 40x80',
      category: 'Sắt thép',
      price: 265000,
      quantity: 180,
      unit: 'Cây',
      status: 'low_stock',
      needReorder: true,
      margin: 14,
    ),
    _Product(
      id: 13,
      name: 'Bột bả tường',
      category: 'Sơn',
      price: 92000,
      quantity: 650,
      unit: 'Bao',
      status: 'in_stock',
      margin: 21,
    ),
    _Product(
      id: 14,
      name: 'Sơn chống thấm Kova',
      category: 'Sơn',
      price: 780000,
      quantity: 95,
      unit: 'Thùng',
      status: 'low_stock',
      needReorder: true,
      margin: 16,
    ),
  ];

  static const List<String> _defaultCategories = [
    'Xi măng',
    'Gạch',
    'Sắt thép',
    'Cát đá',
    'Sơn',
    'Ống nước',
  ];

  static const List<String> _defaultUnits = [
    'Bao',
    'Viên',
    'Cây',
    'Khối',
    'Thùng',
    'Kg',
    'Tấn',
    'Mét',
  ];

  late List<_Product> products;

  String statusFilter = 'all';
  String categoryFilter = 'all';
  String draftStatusFilter = 'all';
  String draftCategoryFilter = 'all';
  int? minPriceFilter;
  int? maxPriceFilter;

  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();

  bool showFilter = false;
  int currentPage = 1;
  static const int itemsPerPage = 5;

  @override
  void initState() {
    super.initState();
    products = _recalculateProductInsights(
      List<_Product>.of(_fallbackProducts),
    );
    _syncProductsCache();
    _loadProducts();
  }

  @override
  void dispose() {
    searchController.dispose();
    minPriceController.dispose();
    maxPriceController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    final response = await widget.api.fetchProducts();
    final mapped = response
        .map(_Product.fromMap)
        .where((item) => item.name.isNotEmpty)
        .toList();

    if (!mounted) {
      return;
    }

    setState(() {
      if (mapped.isNotEmpty) {
        products = _recalculateProductInsights(mapped);
      }
      _clampCurrentPage();
    });

    _syncProductsCache();
  }

  void _syncProductsCache() {
    widget.api.setProductsCache(
      products.map((item) => item.toMap()).toList(growable: false),
    );
  }

  Future<List<String>> _buildCategoryOptions(_Product? initialProduct) async {
    final categoryMaps = await widget.api.fetchCategories();
    final fromApi = categoryMaps
        .map((item) => widget.api.toStr(item['name']).trim())
        .where((item) => item.isNotEmpty);

    final fromProducts = products
        .map((item) => item.category.trim())
        .where((item) => item.isNotEmpty);

    final merged = <String>{
      ..._defaultCategories,
      ...fromApi,
      ...fromProducts,
      if (initialProduct != null && initialProduct.category.trim().isNotEmpty)
        initialProduct.category.trim(),
    }.toList();

    merged.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return merged;
  }

  Future<List<String>> _buildUnitOptions(_Product? initialProduct) async {
    final unitMaps = await widget.api.fetchUnits();
    final fromApi = unitMaps
        .map((item) => widget.api.toStr(item['name']).trim())
        .where((item) => item.isNotEmpty);

    final fromProducts = products
        .map((item) => item.unit.trim())
        .where((item) => item.isNotEmpty);

    final merged = <String>{
      ..._defaultUnits,
      ...fromApi,
      ...fromProducts,
      if (initialProduct != null && initialProduct.unit.trim().isNotEmpty)
        initialProduct.unit.trim(),
    }.toList();

    merged.sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return merged;
  }

  int _nextProductId() {
    var maxId = 0;
    for (final product in products) {
      if (product.id > maxId) {
        maxId = product.id;
      }
    }
    return maxId + 1;
  }

  void _clampCurrentPage() {
    final maxPage = (products.length / itemsPerPage).ceil().clamp(1, 999);
    if (currentPage > maxPage) {
      currentPage = maxPage;
    }
    if (currentPage < 1) {
      currentPage = 1;
    }
  }

  int? _parseOptionalPrice(String value) {
    final normalized = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (normalized.isEmpty) {
      return null;
    }
    return int.tryParse(normalized);
  }

  void _toggleFilterPanel() {
    setState(() {
      if (!showFilter) {
        draftCategoryFilter = categoryFilter;
        draftStatusFilter = statusFilter;
        minPriceController.text = minPriceFilter?.toString() ?? '';
        maxPriceController.text = maxPriceFilter?.toString() ?? '';
      }
      showFilter = !showFilter;
    });
  }

  bool _applyFilters() {
    final nextMin = _parseOptionalPrice(minPriceController.text);
    final nextMax = _parseOptionalPrice(maxPriceController.text);

    if (nextMin != null && nextMax != null && nextMin > nextMax) {
      _showSnack(
        'Khoảng giá không hợp lệ: giá từ phải nhỏ hơn hoặc bằng giá đến.',
        isError: true,
      );
      return false;
    }

    setState(() {
      categoryFilter = draftCategoryFilter;
      statusFilter = draftStatusFilter;
      minPriceFilter = nextMin;
      maxPriceFilter = nextMax;
      currentPage = 1;
    });

    return true;
  }

  void _clearFilters() {
    setState(() {
      categoryFilter = 'all';
      statusFilter = 'all';
      draftCategoryFilter = 'all';
      draftStatusFilter = 'all';
      minPriceFilter = null;
      maxPriceFilter = null;
      searchController.clear();
      minPriceController.clear();
      maxPriceController.clear();
      currentPage = 1;
    });
  }

  InputDecoration _filterInputDecoration({required String hintText}) {
    return InputDecoration(
      hintText: hintText,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.2),
      ),
    );
  }

  ButtonStyle _filterToggleButtonStyle() {
    const openHoverColor = Color(0xFF0F68CA);
    const openPressedColor = Color(0xFF0C5EB9);

    return ButtonStyle(
      minimumSize: WidgetStateProperty.all(const Size(0, 36)),
      padding: WidgetStateProperty.all(
        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      ),
      shape: WidgetStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (showFilter) {
          if (states.contains(WidgetState.pressed)) {
            return openPressedColor;
          }
          if (states.contains(WidgetState.hovered)) {
            return openHoverColor;
          }
          return AppColors.primary;
        }

        if (states.contains(WidgetState.pressed)) {
          return AppColors.accent.withValues(alpha: 0.92);
        }
        if (states.contains(WidgetState.hovered)) {
          return AppColors.accent;
        }
        return Colors.transparent;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (showFilter) {
          return AppColors.primaryForeground;
        }

        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)) {
          return AppColors.accentForeground;
        }
        return AppColors.foreground;
      }),
      side: WidgetStateProperty.resolveWith((states) {
        if (showFilter) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.pressed)) {
            return const BorderSide(color: openHoverColor);
          }
          return const BorderSide(color: AppColors.primary);
        }

        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)) {
          return const BorderSide(color: AppColors.accent);
        }
        return const BorderSide(color: AppColors.border);
      }),
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) {
          return Colors.black.withValues(alpha: 0.08);
        }
        return Colors.transparent;
      }),
    );
  }

  void _showSnack(String message, {bool isError = false}) {
    if (isError) {
      AppToast.error(context, message);
      return;
    }
    AppToast.success(context, message);
  }

  int _estimateMargin(int price, int quantity) {
    var margin = switch (price) {
      < 5000 => 14,
      < 50000 => 17,
      < 150000 => 20,
      _ => 23,
    };

    if (quantity < 80) {
      margin -= 12;
    } else if (quantity < 300) {
      margin -= 6;
    } else if (quantity > 2500) {
      margin += 2;
    }

    return margin.clamp(5, 35);
  }

  int _reorderThresholdByCategory(String category) {
    final normalized = category.trim().toLowerCase();
    if (normalized.contains('sắt') || normalized.contains('thép')) {
      return 400;
    }
    if (normalized.contains('gạch')) {
      return 600;
    }
    if (normalized.contains('xi măng')) {
      return 200;
    }
    if (normalized.contains('cát') || normalized.contains('đá')) {
      return 40;
    }
    return 120;
  }

  _Product _applyAutoInsights(_Product product) {
    final margin = _estimateMargin(product.price, product.quantity);
    final threshold = _reorderThresholdByCategory(product.category);
    final needReorder = product.quantity > 0 && product.quantity <= threshold;
    final status = product.quantity <= 0
        ? 'out_of_stock'
        : needReorder
        ? 'low_stock'
        : 'in_stock';

    final bestSeller = product.quantity >= 1000 && product.price >= 50000;
    final fastMoving =
        !bestSeller &&
        product.quantity >= 700 &&
        product.price <= 100000 &&
        status == 'in_stock';
    final lowProfit =
        margin <= 10 || (product.price >= 300000 && product.quantity < 80);

    return product.copyWith(
      status: status,
      bestSeller: bestSeller,
      fastMoving: fastMoving,
      needReorder: needReorder,
      lowProfit: lowProfit,
      margin: margin,
    );
  }

  List<_Product> _recalculateProductInsights(List<_Product> source) {
    return source.map(_applyAutoInsights).toList();
  }

  Future<void> _createProduct() async {
    final draft = await _showProductFormDialog(title: 'Thêm sản phẩm mới');
    if (draft == null) {
      return;
    }

    final created = _applyAutoInsights(draft.toProduct(id: _nextProductId()));
    final remoteOk = await widget.api.createProduct(created.toPayload());

    if (!mounted) {
      return;
    }

    setState(() {
      products = [created, ...products];
      currentPage = 1;
    });

    _syncProductsCache();

    if (remoteOk) {
      _showSnack('Đã thêm sản phẩm thành công.');
    } else {
      _showSnack('Đã thêm sản phẩm (chế độ cục bộ, backend chưa sẵn sàng).');
    }
  }

  Future<void> _editProduct(_Product product) async {
    final draft = await _showProductFormDialog(
      title: 'Chỉnh sửa sản phẩm',
      initialProduct: product,
    );
    if (draft == null) {
      return;
    }

    final updated = product.copyWith(
      name: draft.name,
      category: draft.category,
      price: draft.price,
      quantity: draft.quantity,
      unit: draft.unit,
    );

    final computedUpdated = _applyAutoInsights(updated);

    final remoteOk = await widget.api.updateProduct(
      product.id,
      computedUpdated.toPayload(),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      products = products
          .map((item) => item.id == product.id ? computedUpdated : item)
          .toList();
    });

    _syncProductsCache();

    if (remoteOk) {
      _showSnack('Đã cập nhật sản phẩm.');
    } else {
      _showSnack('Đã cập nhật cục bộ (backend chưa sẵn sàng).');
    }
  }

  Future<void> _duplicateProduct(_Product product) async {
    final duplicated = _applyAutoInsights(
      product.copyWith(id: _nextProductId(), name: '${product.name} (Bản sao)'),
    );

    final remoteOk = await widget.api.createProduct(duplicated.toPayload());

    if (!mounted) {
      return;
    }

    setState(() {
      products = [duplicated, ...products];
      currentPage = 1;
    });

    _syncProductsCache();

    if (remoteOk) {
      _showSnack('Nhân bản sản phẩm thành công.');
    } else {
      _showSnack('Đã nhân bản cục bộ (backend chưa sẵn sàng).');
    }
  }

  Future<void> _copyCode(_Product product) async {
    await Clipboard.setData(ClipboardData(text: product.displayCode));
    if (!mounted) {
      return;
    }
    _showSnack('Đã sao chép mã ${product.displayCode}.');
  }

  Future<void> _viewDetails(_Product product) async {
    await showDialog<void>(
      context: context,
      builder: (context) {
        return Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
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
                          'Chi tiết sản phẩm',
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
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F8FA),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      children: [
                        _infoRow('Mã', product.displayCode),
                        _infoRow('Tên sản phẩm', product.name),
                        _infoRow('Danh mục', product.category),
                        _infoRow('Đơn vị', product.unit),
                        _infoRow('Giá', formatMoney(product.price)),
                        _infoRow('Số lượng', formatNumber(product.quantity)),
                        _infoRow('Trạng thái', _statusText(product.status)),
                        _infoRow('Biên lợi nhuận', '${product.margin}%'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (product.bestSeller)
                        _ProductTable.miniTag(
                          'Bán chạy',
                          const Color(0xFFFFF1E5),
                          AppColors.warning,
                        ),
                      if (product.fastMoving)
                        _ProductTable.miniTag(
                          'Xuất nhanh',
                          AppColors.infoSoft,
                          AppColors.primary,
                        ),
                      if (product.needReorder)
                        _ProductTable.miniTag(
                          'Cần đặt hàng',
                          const Color(0xFFFFE9EE),
                          AppColors.destructive,
                        ),
                      if (product.lowProfit)
                        _ProductTable.miniTag(
                          'Lợi nhuận thấp',
                          const Color(0xFFFFF6D9),
                          const Color(0xFF9D6A00),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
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

  Future<void> _deleteProduct(_Product product) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xóa sản phẩm'),
          content: Text('Bạn có chắc muốn xóa ${product.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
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

    if (confirm != true) {
      return;
    }

    final remoteOk = await widget.api.deleteProduct(product.id);

    if (!mounted) {
      return;
    }

    setState(() {
      products = products.where((item) => item.id != product.id).toList();
      _clampCurrentPage();
    });

    _syncProductsCache();

    if (remoteOk) {
      _showSnack('Đã xóa sản phẩm.');
    } else {
      _showSnack('Đã xóa cục bộ (backend chưa sẵn sàng).');
    }
  }

  Future<void> _handleAction(
    _Product product,
    _ProductMenuAction action,
  ) async {
    switch (action) {
      case _ProductMenuAction.copyCode:
        await _copyCode(product);
        break;
      case _ProductMenuAction.duplicate:
        await _duplicateProduct(product);
        break;
      case _ProductMenuAction.viewDetail:
        await _viewDetails(product);
        break;
      case _ProductMenuAction.edit:
        await _editProduct(product);
        break;
      case _ProductMenuAction.delete:
        await _deleteProduct(product);
        break;
      case _ProductMenuAction.close:
        break;
    }
  }

  Future<_ProductDraft?> _showProductFormDialog({
    required String title,
    _Product? initialProduct,
  }) async {
    final initialDraft = initialProduct == null
        ? const _ProductDraft.empty()
        : _ProductDraft.fromProduct(initialProduct);

    final categoryOptions = await _buildCategoryOptions(initialProduct);
    final unitOptions = await _buildUnitOptions(initialProduct);

    if (!mounted) {
      return null;
    }

    return showDialog<_ProductDraft>(
      context: context,
      builder: (context) {
        return _ProductFormDialog(
          title: title,
          initialDraft: initialDraft,
          categoryOptions: categoryOptions,
          unitOptions: unitOptions,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = <String>{
      'all',
      ...products.map((item) => item.category),
    }.toList();

    final effectiveCategoryFilter = categories.contains(categoryFilter)
        ? categoryFilter
        : 'all';

    final effectiveDraftCategoryFilter =
        categories.contains(draftCategoryFilter) ? draftCategoryFilter : 'all';

    const statusOptions = ['all', 'in_stock', 'low_stock', 'out_of_stock'];
    final effectiveDraftStatusFilter = statusOptions.contains(draftStatusFilter)
        ? draftStatusFilter
        : 'all';

    final hasActiveFilters =
        effectiveCategoryFilter != 'all' ||
        statusFilter != 'all' ||
        minPriceFilter != null ||
        maxPriceFilter != null;

    final query = searchController.text.trim().toLowerCase();
    final filtered = products.where((item) {
      final matchQuery =
          query.isEmpty || item.name.toLowerCase().contains(query);
      final matchStatus = statusFilter == 'all' || item.status == statusFilter;
      final matchCategory =
          effectiveCategoryFilter == 'all' ||
          item.category == effectiveCategoryFilter;
      final matchMinPrice =
          minPriceFilter == null || item.price >= minPriceFilter!;
      final matchMaxPrice =
          maxPriceFilter == null || item.price <= maxPriceFilter!;

      return matchQuery &&
          matchStatus &&
          matchCategory &&
          matchMinPrice &&
          matchMaxPrice;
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
          title: 'Quản lý sản phẩm',
          subtitle: 'Danh sách vật liệu xây dựng',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: _loadProducts,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(40, 40),
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.refresh_rounded, size: 18),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _createProduct,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Thêm sản phẩm'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppPanel(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: searchController,
                      onChanged: (_) => setState(() => currentPage = 1),
                      decoration: const InputDecoration(
                        hintText: 'Tìm kiếm sản phẩm...',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: _toggleFilterPanel,
                    icon: AnimatedRotation(
                      turns: showFilter ? 0.5 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: const Icon(Icons.filter_alt_outlined, size: 18),
                    ),
                    label: Text(hasActiveFilters ? 'Đang lọc' : 'Bộ lọc'),
                    style: _filterToggleButtonStyle(),
                  ),
                ],
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SizeTransition(
                      sizeFactor: animation,
                      axisAlignment: -1,
                      child: child,
                    ),
                  );
                },
                child: showFilter
                    ? Padding(
                        key: const ValueKey('filter-open'),
                        padding: const EdgeInsets.only(top: 16),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.muted.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    'Bộ lọc sản phẩm',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontWeight: FontWeight.w500),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    onPressed: _toggleFilterPanel,
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 16,
                                    ),
                                    visualDensity: VisualDensity.compact,
                                    splashRadius: 14,
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints.tightFor(
                                      width: 24,
                                      height: 24,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  final columns = constraints.maxWidth >= 1000
                                      ? 3
                                      : constraints.maxWidth >= 680
                                      ? 2
                                      : 1;
                                  final itemWidth =
                                      (constraints.maxWidth -
                                          (columns - 1) * 16) /
                                      columns;

                                  return Wrap(
                                    spacing: 16,
                                    runSpacing: 16,
                                    children: [
                                      SizedBox(
                                        width: itemWidth,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Danh mục',
                                              style: TextStyle(fontSize: 14),
                                            ),
                                            const SizedBox(height: 8),
                                            SizedBox(
                                              height: 36,
                                              child: DropdownButtonFormField<String>(
                                                isDense: true,
                                                initialValue:
                                                    effectiveDraftCategoryFilter,
                                                decoration:
                                                    _filterInputDecoration(
                                                      hintText: '',
                                                    ),
                                                items: categories
                                                    .map(
                                                      (
                                                        value,
                                                      ) => DropdownMenuItem<String>(
                                                        value: value,
                                                        child: Text(
                                                          value == 'all'
                                                              ? 'Tất cả danh mục'
                                                              : value,
                                                        ),
                                                      ),
                                                    )
                                                    .toList(),
                                                onChanged: (value) {
                                                  setState(() {
                                                    draftCategoryFilter =
                                                        value ?? 'all';
                                                  });
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        width: itemWidth,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Trạng thái',
                                              style: TextStyle(fontSize: 14),
                                            ),
                                            const SizedBox(height: 8),
                                            SizedBox(
                                              height: 36,
                                              child:
                                                  DropdownButtonFormField<
                                                    String
                                                  >(
                                                    isDense: true,
                                                    initialValue:
                                                        effectiveDraftStatusFilter,
                                                    decoration:
                                                        _filterInputDecoration(
                                                          hintText: '',
                                                        ),
                                                    items: const [
                                                      DropdownMenuItem(
                                                        value: 'all',
                                                        child: Text('Tất cả'),
                                                      ),
                                                      DropdownMenuItem(
                                                        value: 'in_stock',
                                                        child: Text('Còn hàng'),
                                                      ),
                                                      DropdownMenuItem(
                                                        value: 'low_stock',
                                                        child: Text('Sắp hết'),
                                                      ),
                                                      DropdownMenuItem(
                                                        value: 'out_of_stock',
                                                        child: Text('Hết hàng'),
                                                      ),
                                                    ],
                                                    onChanged: (value) {
                                                      setState(() {
                                                        draftStatusFilter =
                                                            value ?? 'all';
                                                      });
                                                    },
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(
                                        width: itemWidth,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            const Text(
                                              'Khoảng giá',
                                              style: TextStyle(fontSize: 14),
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: SizedBox(
                                                    height: 36,
                                                    child: TextField(
                                                      controller:
                                                          minPriceController,
                                                      keyboardType:
                                                          TextInputType.number,
                                                      decoration:
                                                          _filterInputDecoration(
                                                            hintText: 'Từ',
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                const Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                  ),
                                                  child: Text('-'),
                                                ),
                                                Expanded(
                                                  child: SizedBox(
                                                    height: 36,
                                                    child: TextField(
                                                      controller:
                                                          maxPriceController,
                                                      keyboardType:
                                                          TextInputType.number,
                                                      decoration:
                                                          _filterInputDecoration(
                                                            hintText: 'Đến',
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  OutlinedButton(
                                    onPressed: _clearFilters,
                                    style: OutlinedButton.styleFrom(
                                      minimumSize: const Size(0, 32),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w500,
                                          ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text('Xóa bộ lọc'),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () {
                                      final applied = _applyFilters();
                                      if (applied) {
                                        setState(() => showFilter = false);
                                      }
                                    },
                                    style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(0, 32),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w500,
                                          ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    child: const Text('Áp dụng'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(key: ValueKey('filter-closed')),
              ),
              const SizedBox(height: 14),
              if (pageData.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 48,
                        color: AppColors.mutedForeground,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Không tìm thấy sản phẩm',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Thử thay đổi bộ lọc hoặc từ khóa tìm kiếm',
                        style: TextStyle(color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                )
              else
                _ProductTable(products: pageData, onAction: _handleAction),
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
                      onChanged: (next) => setState(() => currentPage = next),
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

  static String _statusText(String status) {
    return switch (status) {
      'in_stock' => 'Còn hàng',
      'low_stock' => 'Sắp hết',
      'out_of_stock' => 'Hết hàng',
      _ => status,
    };
  }
}

class _ProductTable extends StatefulWidget {
  const _ProductTable({required this.products, required this.onAction});

  final List<_Product> products;
  final void Function(_Product product, _ProductMenuAction action) onAction;

  @override
  State<_ProductTable> createState() => _ProductTableState();

  static Widget _bestSellerTag() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6EE),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFFFCDA7)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.trending_up_rounded, size: 11, color: AppColors.warning),
          SizedBox(width: 4),
          Text(
            'Bán chạy',
            style: TextStyle(
              color: AppColors.warning,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  static Widget miniTag(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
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
}

class _ProductTableState extends State<_ProductTable> {
  int? hoveredProductId;

  void _setHoveredProduct(int? productId) {
    if (hoveredProductId == productId) {
      return;
    }
    setState(() => hoveredProductId = productId);
  }

  DataCell _hoverableCell({
    required int productId,
    required Widget child,
    AlignmentGeometry alignment = Alignment.centerLeft,
  }) {
    return DataCell(
      MouseRegion(
        onEnter: (_) => _setHoveredProduct(productId),
        onExit: (_) {
          if (hoveredProductId == productId) {
            _setHoveredProduct(null);
          }
        },
        child: SizedBox.expand(
          child: Align(alignment: alignment, child: child),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: constraints.maxWidth),
            child: DataTable(
              headingRowHeight: 44,
              dataRowMinHeight: 54,
              dataRowMaxHeight: 70,
              horizontalMargin: 12,
              columnSpacing: 40,
              headingTextStyle: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(
                    color: AppColors.mutedForeground,
                    fontWeight: FontWeight.w600,
                  ),
              columns: const [
                DataColumn(label: Text('Mã')),
                DataColumn(label: Text('Tên sản phẩm')),
                DataColumn(label: Text('Danh mục')),
                DataColumn(label: Text('Giá')),
                DataColumn(label: Text('Số lượng')),
                DataColumn(label: Text('Đơn vị')),
                DataColumn(label: Text('Trạng thái')),
                DataColumn(label: Text('Thao tác')),
              ],
              rows: widget.products.map((item) {
                final showInsightTags = hoveredProductId == item.id;

                return DataRow(
                  cells: [
                    _hoverableCell(
                      productId: item.id,
                      child: Text(
                        item.displayCode,
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ),
                    _hoverableCell(
                      productId: item.id,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          if (showInsightTags && item.bestSeller)
                            _ProductTable._bestSellerTag(),
                        ],
                      ),
                    ),
                    _hoverableCell(
                      productId: item.id,
                      child: Text(item.category),
                    ),
                    _hoverableCell(
                      productId: item.id,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(formatMoney(item.price)),
                          if (showInsightTags && item.lowProfit)
                            _ProductTable.miniTag(
                              'Lợi nhuận thấp (${item.margin}%)',
                              const Color(0xFFFFF6D9),
                              const Color(0xFF9D6A00),
                            ),
                        ],
                      ),
                    ),
                    _hoverableCell(
                      productId: item.id,
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(formatNumber(item.quantity)),
                          if (showInsightTags && item.fastMoving)
                            _ProductTable.miniTag(
                              'Xuất nhanh',
                              AppColors.infoSoft,
                              AppColors.primary,
                            ),
                          if (showInsightTags && item.needReorder)
                            _ProductTable.miniTag(
                              'Cần đặt hàng',
                              const Color(0xFFFFE9EE),
                              AppColors.destructive,
                            ),
                        ],
                      ),
                    ),
                    _hoverableCell(productId: item.id, child: Text(item.unit)),
                    _hoverableCell(productId: item.id, child: _statusTag(item)),
                    _hoverableCell(
                      productId: item.id,
                      child: _ProductActionMenu(
                        onSelected: (action) => widget.onAction(item, action),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  Widget _statusTag(_Product item) {
    if (item.quantity == 0 || item.status == 'out_of_stock') {
      return _ProductTable.miniTag(
        'Hết hàng',
        const Color(0xFFFFE9EE),
        AppColors.destructive,
      );
    }
    if (item.status == 'low_stock') {
      return _ProductTable.miniTag(
        'Sắp hết',
        const Color(0xFFFFE9EE),
        AppColors.destructive,
      );
    }
    return _ProductTable.miniTag(
      'Còn hàng',
      AppColors.primary,
      AppColors.primaryForeground,
    );
  }
}

class _ProductActionMenu extends StatelessWidget {
  const _ProductActionMenu({required this.onSelected});

  final ValueChanged<_ProductMenuAction> onSelected;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => _openMenu(context),
      icon: const Icon(Icons.more_vert_rounded, size: 18),
      splashRadius: 18,
      visualDensity: VisualDensity.compact,
    );
  }

  Future<void> _openMenu(BuildContext context) async {
    final button = context.findRenderObject();
    final overlay = Overlay.of(context).context.findRenderObject();
    if (button is! RenderBox || overlay is! RenderBox) {
      return;
    }

    final position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(
          button.size.bottomRight(Offset.zero),
          ancestor: overlay,
        ),
      ),
      Offset.zero & overlay.size,
    );

    final selected = await showMenu<_ProductMenuAction>(
      context: context,
      position: position,
      color: Colors.white,
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.border),
      ),
      items: [
        _menuSection('Thao tác nhanh'),
        _menuItem(
          action: _ProductMenuAction.copyCode,
          label: 'Sao chép mã',
          shortcut: 'Ctrl+C',
          icon: Icons.content_copy_outlined,
        ),
        _menuItem(
          action: _ProductMenuAction.duplicate,
          label: 'Nhân bản',
          shortcut: 'Ctrl+D',
          icon: Icons.copy_all_outlined,
        ),
        const PopupMenuDivider(height: 8),
        _menuSection('Chỉnh sửa'),
        _menuItem(
          action: _ProductMenuAction.viewDetail,
          label: 'Xem chi tiết',
          shortcut: 'Ctrl+I',
          icon: Icons.remove_red_eye_outlined,
        ),
        _menuItem(
          action: _ProductMenuAction.edit,
          label: 'Chỉnh sửa',
          shortcut: 'Ctrl+E',
          icon: Icons.edit_outlined,
        ),
        const PopupMenuDivider(height: 8),
        _menuItem(
          action: _ProductMenuAction.delete,
          label: 'Xóa',
          shortcut: 'Del',
          icon: Icons.delete_outline_rounded,
          color: AppColors.destructive,
        ),
        const PopupMenuDivider(height: 8),
        _menuItem(
          action: _ProductMenuAction.close,
          label: 'Đóng menu',
          shortcut: 'Esc',
          icon: Icons.close_rounded,
          color: AppColors.mutedForeground,
        ),
      ],
    );

    if (selected == null || selected == _ProductMenuAction.close) {
      return;
    }

    onSelected(selected);
  }

  static PopupMenuEntry<_ProductMenuAction> _menuSection(String title) {
    return PopupMenuItem<_ProductMenuAction>(
      enabled: false,
      height: 26,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 4),
      child: Text(
        title,
        style: const TextStyle(
          color: AppColors.mutedForeground,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static PopupMenuEntry<_ProductMenuAction> _menuItem({
    required _ProductMenuAction action,
    required String label,
    required String shortcut,
    required IconData icon,
    Color color = AppColors.foreground,
  }) {
    return PopupMenuItem<_ProductMenuAction>(
      value: action,
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
          ),
          Text(
            shortcut,
            style: const TextStyle(
              color: AppColors.mutedForeground,
              fontSize: 12,
            ),
          ),
        ],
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

class _ProductFormDialog extends StatefulWidget {
  const _ProductFormDialog({
    required this.title,
    required this.initialDraft,
    required this.categoryOptions,
    required this.unitOptions,
  });

  final String title;
  final _ProductDraft initialDraft;
  final List<String> categoryOptions;
  final List<String> unitOptions;

  @override
  State<_ProductFormDialog> createState() => _ProductFormDialogState();
}

class _ProductFormDialogState extends State<_ProductFormDialog> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final TextEditingController nameCtrl;
  late final TextEditingController priceCtrl;
  late final TextEditingController quantityCtrl;

  late String selectedCategory;
  late String selectedUnit;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialDraft;
    nameCtrl = TextEditingController(text: initial.name);
    priceCtrl = TextEditingController(text: '${initial.price}');
    quantityCtrl = TextEditingController(text: '${initial.quantity}');

    selectedCategory = widget.categoryOptions.contains(initial.category)
        ? initial.category
        : '';

    selectedUnit = widget.unitOptions.contains(initial.unit)
        ? initial.unit
        : '';
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    priceCtrl.dispose();
    quantityCtrl.dispose();
    super.dispose();
  }

  int _parseIntText(String value) {
    final normalized = value.replaceAll(RegExp(r'[^0-9]'), '');
    return int.tryParse(normalized) ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final isCreateMode = widget.initialDraft.name.isEmpty;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 560,
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Tên sản phẩm'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Nhập tên sản phẩm',
                    ),
                    validator: (value) {
                      final text = (value ?? '').trim();
                      if (text.isEmpty) {
                        return 'Vui lòng nhập tên sản phẩm';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  const Text('Danh mục'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory.isEmpty
                        ? null
                        : selectedCategory,
                    decoration: const InputDecoration(
                      hintText: 'Chọn danh mục',
                    ),
                    items: widget.categoryOptions
                        .map(
                          (value) => DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng chọn danh mục';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value ?? '';
                      });
                    },
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Giá (VNĐ)'),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: priceCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(hintText: '0'),
                              validator: (value) {
                                final parsed = _parseIntText(value ?? '');
                                if (parsed < 0) {
                                  return 'Giá không hợp lệ';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Số lượng'),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: quantityCtrl,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(hintText: '0'),
                              validator: (value) {
                                final parsed = _parseIntText(value ?? '');
                                if (parsed < 0) {
                                  return 'Số lượng không hợp lệ';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text('Đơn vị'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedUnit.isEmpty ? null : selectedUnit,
                    decoration: const InputDecoration(hintText: 'Chọn đơn vị'),
                    items: widget.unitOptions
                        .map(
                          (value) => DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Vui lòng chọn đơn vị';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        selectedUnit = value ?? '';
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Hủy'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _onSubmit,
                          child: Text(
                            isCreateMode ? 'Tạo sản phẩm' : 'Lưu thay đổi',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onSubmit() {
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    final result = _ProductDraft(
      name: nameCtrl.text.trim(),
      category: selectedCategory,
      price: _parseIntText(priceCtrl.text),
      quantity: _parseIntText(quantityCtrl.text),
      unit: selectedUnit,
    );

    Navigator.pop(context, result);
  }
}

class _ProductDraft {
  const _ProductDraft({
    required this.name,
    required this.category,
    required this.price,
    required this.quantity,
    required this.unit,
  });

  const _ProductDraft.empty()
    : name = '',
      category = '',
      price = 0,
      quantity = 0,
      unit = '';

  factory _ProductDraft.fromProduct(_Product product) {
    return _ProductDraft(
      name: product.name,
      category: product.category,
      price: product.price,
      quantity: product.quantity,
      unit: product.unit,
    );
  }

  final String name;
  final String category;
  final int price;
  final int quantity;
  final String unit;

  _Product toProduct({required int id}) {
    return _Product(
      id: id,
      name: name,
      category: category,
      price: price,
      quantity: quantity,
      unit: unit,
      status: 'in_stock',
    );
  }
}

class _Product {
  const _Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.quantity,
    required this.unit,
    required this.status,
    this.bestSeller = false,
    this.fastMoving = false,
    this.needReorder = false,
    this.lowProfit = false,
    this.margin = 0,
  });

  factory _Product.fromMap(Map<String, dynamic> map) {
    int toInt(dynamic value, {int defaultValue = 0}) {
      if (value is int) {
        return value;
      }
      if (value is double) {
        return value.round();
      }
      return int.tryParse('$value') ?? defaultValue;
    }

    bool toBool(dynamic value) {
      return value == true || value == 1 || value == '1' || value == 'true';
    }

    return _Product(
      id: toInt(map['id']),
      name: (map['name'] ?? '').toString(),
      category: (map['category'] ?? '').toString(),
      price: toInt(map['price']),
      quantity: toInt(map['quantity']),
      unit: (map['unit'] ?? '').toString(),
      status: (map['status'] ?? 'in_stock').toString(),
      bestSeller: toBool(map['bestSeller']),
      fastMoving: toBool(map['fastMoving']),
      needReorder: toBool(map['needReorder']),
      lowProfit: toBool(map['lowProfit']),
      margin: toInt(map['margin']),
    );
  }

  final int id;
  final String name;
  final String category;
  final int price;
  final int quantity;
  final String unit;
  final String status;
  final bool bestSeller;
  final bool fastMoving;
  final bool needReorder;
  final bool lowProfit;
  final int margin;

  String get displayCode => '#${id.toString().padLeft(3, '0')}';

  _Product copyWith({
    int? id,
    String? name,
    String? category,
    int? price,
    int? quantity,
    String? unit,
    String? status,
    bool? bestSeller,
    bool? fastMoving,
    bool? needReorder,
    bool? lowProfit,
    int? margin,
  }) {
    return _Product(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      bestSeller: bestSeller ?? this.bestSeller,
      fastMoving: fastMoving ?? this.fastMoving,
      needReorder: needReorder ?? this.needReorder,
      lowProfit: lowProfit ?? this.lowProfit,
      margin: margin ?? this.margin,
    );
  }

  Map<String, dynamic> toPayload() {
    return <String, dynamic>{
      'name': name,
      'category': category,
      'price': price,
      'quantity': quantity,
      'unit': unit,
      'status': status,
      'bestSeller': bestSeller,
      'fastMoving': fastMoving,
      'needReorder': needReorder,
      'lowProfit': lowProfit,
      'margin': margin,
    };
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{'id': id, ...toPayload()};
  }
}
