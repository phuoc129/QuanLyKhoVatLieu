import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_toast.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';

class UnitsPage extends StatefulWidget {
  const UnitsPage({super.key, required this.api});

  final WarehouseApi api;

  @override
  State<UnitsPage> createState() => _UnitsPageState();
}

class _UnitsPageState extends State<UnitsPage> {
  final TextEditingController searchController = TextEditingController();

  static const List<_Unit> _fallbackUnits = [
    _Unit(
      id: 1,
      name: 'Bao',
      symbol: 'bao',
      description: 'Dùng cho xi măng, vôi',
    ),
    _Unit(
      id: 2,
      name: 'Viên',
      symbol: 'viên',
      description: 'Dùng cho gạch các loại',
    ),
    _Unit(
      id: 3,
      name: 'Cây',
      symbol: 'cây',
      description: 'Dùng cho sắt thép, ống',
    ),
    _Unit(
      id: 4,
      name: 'Khối',
      symbol: 'm3',
      description: 'Dùng cho cát, đá, gỗ',
    ),
    _Unit(
      id: 5,
      name: 'Tấn',
      symbol: 'tấn',
      description: 'Đơn vị khối lượng lớn',
    ),
    _Unit(
      id: 6,
      name: 'Kg',
      symbol: 'kg',
      description: 'Đơn vị khối lượng nhỏ',
    ),
    _Unit(id: 7, name: 'Mét', symbol: 'm', description: 'Đơn vị chiều dài'),
    _Unit(
      id: 8,
      name: 'Thùng',
      symbol: 'thùng',
      description: 'Dùng cho sơn, keo',
    ),
  ];

  late List<_Unit> units;
  int currentPage = 1;
  static const int itemsPerPage = 6;

  @override
  void initState() {
    super.initState();
    units = List<_Unit>.of(_fallbackUnits);
    _syncUnitsCache();
    _loadUnits();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUnits() async {
    final response = await widget.api.fetchUnits();
    final mapped = response
        .map(_Unit.fromMap)
        .where((item) => item.name.isNotEmpty)
        .toList();

    final normalized = _normalizeUnitIds(mapped);

    if (!mounted) {
      return;
    }

    setState(() {
      if (normalized.isNotEmpty) {
        units = normalized;
      }
      currentPage = 1;
    });

    _syncUnitsCache();
  }

  void _syncUnitsCache() {
    widget.api.setUnitsCache(
      units.map((item) => item.toMap()).toList(growable: false),
    );
  }

  Future<int> _countProductsByUnit(String unitName) async {
    final normalizedName = unitName.trim().toLowerCase();
    if (normalizedName.isEmpty) {
      return 0;
    }

    var products = widget.api.getCachedProducts();
    if (products.isEmpty) {
      products = await widget.api.fetchProducts();
    }

    return products.where((item) {
      final unit = widget.api.toStr(item['unit']).trim().toLowerCase();
      return unit == normalizedName;
    }).length;
  }

  List<_Unit> _normalizeUnitIds(List<_Unit> source) {
    if (source.isEmpty) {
      return source;
    }

    final used = <int>{};
    var fallbackId = 1;

    return source.map((item) {
      var id = item.id;
      if (id <= 0 || used.contains(id)) {
        while (used.contains(fallbackId)) {
          fallbackId++;
        }
        id = fallbackId;
        fallbackId++;
      }

      used.add(id);
      if (id == item.id) {
        return item;
      }
      return item.copyWith(id: id);
    }).toList();
  }

  int _nextUnitId() {
    var maxId = 0;
    for (final item in units) {
      if (item.id > maxId) {
        maxId = item.id;
      }
    }
    return maxId + 1;
  }

  bool _isDuplicateName(String name, {int? excludeId}) {
    final normalized = name.trim().toLowerCase();
    if (normalized.isEmpty) {
      return false;
    }

    return units.any((item) {
      if (excludeId != null && item.id == excludeId) {
        return false;
      }
      return item.name.trim().toLowerCase() == normalized;
    });
  }

  bool _isDuplicateSymbol(String symbol, {int? excludeId}) {
    final normalized = symbol.trim().toLowerCase();
    if (normalized.isEmpty) {
      return false;
    }

    return units.any((item) {
      if (excludeId != null && item.id == excludeId) {
        return false;
      }
      return item.symbol.trim().toLowerCase() == normalized;
    });
  }

  void _showSnack(String message, {bool isError = false}) {
    if (isError) {
      AppToast.error(context, message);
      return;
    }
    AppToast.success(context, message);
  }

  Future<_UnitDraft?> _showUnitFormDialog({
    required String title,
    _Unit? initialUnit,
  }) {
    return showDialog<_UnitDraft>(
      context: context,
      builder: (context) {
        return _UnitFormDialog(
          title: title,
          initialDraft: _UnitDraft.fromUnit(initialUnit),
        );
      },
    );
  }

  Future<void> _createUnit() async {
    final draft = await _showUnitFormDialog(title: 'Thêm đơn vị mới');
    if (draft == null) {
      return;
    }

    if (_isDuplicateName(draft.name)) {
      _showSnack('Tên đơn vị đã tồn tại.', isError: true);
      return;
    }

    if (_isDuplicateSymbol(draft.symbol)) {
      _showSnack('Ký hiệu đơn vị đã tồn tại.', isError: true);
      return;
    }

    final created = _Unit(
      id: _nextUnitId(),
      name: draft.name,
      symbol: draft.symbol,
      description: draft.description,
    );

    final remoteOk = await widget.api.postAction(
      '/units',
      body: created.toPayload(),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      units = [created, ...units];
      currentPage = 1;
    });

    _syncUnitsCache();

    if (remoteOk) {
      _showSnack('Đã thêm đơn vị mới.');
    } else {
      _showSnack('Đã thêm đơn vị (chế độ cục bộ, backend chưa sẵn sàng).');
    }
  }

  Future<void> _editUnit(_Unit unit) async {
    final draft = await _showUnitFormDialog(
      title: 'Chỉnh sửa đơn vị',
      initialUnit: unit,
    );
    if (draft == null) {
      return;
    }

    if (_isDuplicateName(draft.name, excludeId: unit.id)) {
      _showSnack('Tên đơn vị đã tồn tại.', isError: true);
      return;
    }

    if (_isDuplicateSymbol(draft.symbol, excludeId: unit.id)) {
      _showSnack('Ký hiệu đơn vị đã tồn tại.', isError: true);
      return;
    }

    final updated = unit.copyWith(
      name: draft.name,
      symbol: draft.symbol,
      description: draft.description,
    );

    final remoteOk = await widget.api.putAction(
      '/units/${unit.id}',
      body: updated.toPayload(),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      units = units.map((item) => item.id == unit.id ? updated : item).toList();
    });

    _syncUnitsCache();

    if (remoteOk) {
      _showSnack('Đã cập nhật đơn vị.');
    } else {
      _showSnack('Đã cập nhật cục bộ (backend chưa sẵn sàng).');
    }
  }

  Future<void> _deleteUnit(_Unit unit) async {
    final productsUsingUnit = await _countProductsByUnit(unit.name);

    if (!mounted) {
      return;
    }

    if (productsUsingUnit > 0) {
      _showSnack(
        'Không thể xóa đơn vị đang được dùng bởi $productsUsingUnit sản phẩm.',
        isError: true,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xóa đơn vị'),
          content: Text('Bạn có chắc muốn xóa đơn vị ${unit.name}?'),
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

    if (confirmed != true) {
      return;
    }

    final remoteOk = await widget.api.deleteAction('/units/${unit.id}');

    if (!mounted) {
      return;
    }

    setState(() {
      units = units.where((item) => item.id != unit.id).toList();
      final totalPages = (units.length / itemsPerPage).ceil().clamp(1, 999);
      if (currentPage > totalPages) {
        currentPage = totalPages;
      }
    });

    _syncUnitsCache();

    if (remoteOk) {
      _showSnack('Đã xóa đơn vị.');
    } else {
      _showSnack('Đã xóa cục bộ (backend chưa sẵn sàng).');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1500
        ? 4
        : width >= 1200
        ? 3
        : width >= 900
        ? 2
        : 1;

    final query = searchController.text.trim().toLowerCase();
    final filtered = units.where((item) {
      return query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.symbol.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query);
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
          title: 'Quản lý đơn vị tính',
          subtitle: 'Đơn vị đo lường sản phẩm',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: _loadUnits,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(40, 40),
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.refresh_rounded, size: 18),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _createUnit,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Thêm đơn vị'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppPanel(
          padding: const EdgeInsets.all(14),
          child: TextField(
            controller: searchController,
            onChanged: (_) => setState(() => currentPage = 1),
            decoration: const InputDecoration(
              hintText: 'Tìm đơn vị theo tên, ký hiệu hoặc mô tả...',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          AppPanel(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 34),
              child: Column(
                children: [
                  const Icon(
                    Icons.straighten_rounded,
                    size: 50,
                    color: AppColors.mutedForeground,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Không tìm thấy đơn vị',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Thử tìm kiếm với từ khóa khác hoặc thêm đơn vị mới',
                    style: TextStyle(color: AppColors.mutedForeground),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          GridView.builder(
            itemCount: pageData.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              childAspectRatio: columns == 1 ? 2.8 : 1.4,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
            ),
            itemBuilder: (context, index) {
              final item = pageData[index];
              return AppPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7EDF7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.straighten_rounded,
                            size: 20,
                            color: AppColors.secondary,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => _editUnit(item),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                        ),
                        IconButton(
                          onPressed: () => _deleteUnit(item),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Ký hiệu: ${item.symbol}',
                      style: const TextStyle(color: AppColors.mutedForeground),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.description,
                      style: const TextStyle(
                        color: AppColors.mutedForeground,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        if (filtered.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Text(
                  'Hiển thị ${(currentPage - 1) * itemsPerPage + 1} đến ${((currentPage - 1) * itemsPerPage + pageData.length)} trong tổng số ${filtered.length} đơn vị',
                  style: const TextStyle(color: AppColors.mutedForeground),
                ),
                const Spacer(),
                _GridPagination(
                  currentPage: currentPage,
                  totalPages: totalPages,
                  onChanged: (nextPage) {
                    setState(() => currentPage = nextPage);
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _GridPagination extends StatelessWidget {
  const _GridPagination({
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

class _Unit {
  const _Unit({
    required this.id,
    required this.name,
    required this.symbol,
    required this.description,
  });

  factory _Unit.fromMap(Map<String, dynamic> map) {
    int toInt(dynamic value) {
      if (value is int) {
        return value;
      }
      if (value is double) {
        return value.round();
      }
      return int.tryParse('$value') ?? 0;
    }

    return _Unit(
      id: toInt(map['id'] ?? map['unitId']),
      name: (map['name'] ?? '').toString(),
      symbol: (map['symbol'] ?? map['code'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
    );
  }

  final int id;
  final String name;
  final String symbol;
  final String description;

  _Unit copyWith({int? id, String? name, String? symbol, String? description}) {
    return _Unit(
      id: id ?? this.id,
      name: name ?? this.name,
      symbol: symbol ?? this.symbol,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toPayload() {
    return {'name': name, 'symbol': symbol, 'description': description};
  }

  Map<String, dynamic> toMap() {
    return {'id': id, ...toPayload()};
  }
}

class _UnitDraft {
  const _UnitDraft({
    required this.name,
    required this.symbol,
    required this.description,
  });

  factory _UnitDraft.fromUnit(_Unit? unit) {
    if (unit == null) {
      return const _UnitDraft(name: '', symbol: '', description: '');
    }

    return _UnitDraft(
      name: unit.name,
      symbol: unit.symbol,
      description: unit.description,
    );
  }

  final String name;
  final String symbol;
  final String description;
}

class _UnitFormDialog extends StatefulWidget {
  const _UnitFormDialog({required this.title, required this.initialDraft});

  final String title;
  final _UnitDraft initialDraft;

  @override
  State<_UnitFormDialog> createState() => _UnitFormDialogState();
}

class _UnitFormDialogState extends State<_UnitFormDialog> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController symbolController;
  late final TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.initialDraft.name);
    symbolController = TextEditingController(text: widget.initialDraft.symbol);
    descriptionController = TextEditingController(
      text: widget.initialDraft.description,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    symbolController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    Navigator.pop(
      context,
      _UnitDraft(
        name: nameController.text.trim(),
        symbol: symbolController.text.trim(),
        description: descriptionController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCreateMode = widget.initialDraft.name.trim().isEmpty;

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 420,
          maxHeight: MediaQuery.sizeOf(context).height * 0.88,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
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
                  const SizedBox(height: 6),
                  const Text('Tên đơn vị'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Nhập tên đơn vị',
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) {
                        return 'Vui lòng nhập tên đơn vị';
                      }
                      if (text.length < 2) {
                        return 'Tên đơn vị cần ít nhất 2 ký tự';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  const Text('Ký hiệu'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: symbolController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(hintText: 'Nhập ký hiệu'),
                    validator: (value) {
                      if ((value?.trim() ?? '').isEmpty) {
                        return 'Vui lòng nhập ký hiệu';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),
                  const Text('Mô tả'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: descriptionController,
                    minLines: 3,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Nhập mô tả đơn vị',
                    ),
                    validator: (value) {
                      if ((value?.trim() ?? '').isEmpty) {
                        return 'Vui lòng nhập mô tả';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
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
                          onPressed: _submit,
                          child: Text(
                            isCreateMode ? 'Tạo đơn vị' : 'Lưu thay đổi',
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
}
