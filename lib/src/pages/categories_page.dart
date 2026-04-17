import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_toast.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key, required this.api});

  final WarehouseApi api;

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final TextEditingController searchController = TextEditingController();

  static const List<_Category> _fallbackCategories = [
    _Category(
      id: 1,
      name: 'Xi măng',
      description: 'Các loại xi măng xây dựng',
      productCount: 15,
    ),
    _Category(
      id: 2,
      name: 'Gạch',
      description: 'Gạch ống, gạch men, gạch block',
      productCount: 28,
    ),
    _Category(
      id: 3,
      name: 'Sắt thép',
      description: 'Sắt thép xây dựng các loại',
      productCount: 12,
    ),
    _Category(
      id: 4,
      name: 'Cát đá',
      description: 'Cát xây, đá xây dựng',
      productCount: 8,
    ),
    _Category(
      id: 5,
      name: 'Sơn',
      description: 'Sơn nước, sơn dầu, sơn epoxy',
      productCount: 22,
    ),
    _Category(
      id: 6,
      name: 'Ống nước',
      description: 'Ống PVC, ống PPR, ống HDPE',
      productCount: 18,
    ),
  ];

  late List<_Category> categories;
  int currentPage = 1;
  static const int itemsPerPage = 6;

  @override
  void initState() {
    super.initState();
    categories = List<_Category>.of(_fallbackCategories);
    _syncCategoriesCache();
    _loadCategories();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    final response = await widget.api.fetchCategories();
    final mapped = response
        .map(_Category.fromMap)
        .where((item) => item.name.isNotEmpty)
        .toList();

    final normalized = _normalizeCategoryIds(mapped);

    if (!mounted) {
      return;
    }

    setState(() {
      if (normalized.isNotEmpty) {
        categories = normalized;
      }
      currentPage = 1;
    });

    _syncCategoriesCache();
  }

  void _syncCategoriesCache() {
    widget.api.setCategoriesCache(
      categories.map((item) => item.toMap()).toList(growable: false),
    );
  }

  Future<int> _countProductsByCategory(String categoryName) async {
    final normalizedName = categoryName.trim().toLowerCase();
    if (normalizedName.isEmpty) {
      return 0;
    }

    var products = widget.api.getCachedProducts();
    if (products.isEmpty) {
      products = await widget.api.fetchProducts();
    }

    return products.where((item) {
      final category = widget.api.toStr(item['category']).trim().toLowerCase();
      return category == normalizedName;
    }).length;
  }

  List<_Category> _normalizeCategoryIds(List<_Category> source) {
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

  int _nextCategoryId() {
    var maxId = 0;
    for (final item in categories) {
      if (item.id > maxId) {
        maxId = item.id;
      }
    }
    return maxId + 1;
  }

  bool _isDuplicateCategoryName(String name, {int? excludeId}) {
    final normalized = name.trim().toLowerCase();
    if (normalized.isEmpty) {
      return false;
    }

    return categories.any((item) {
      if (excludeId != null && item.id == excludeId) {
        return false;
      }
      return item.name.trim().toLowerCase() == normalized;
    });
  }

  void _showSnack(String message, {bool isError = false}) {
    if (isError) {
      AppToast.error(context, message);
      return;
    }
    AppToast.success(context, message);
  }

  Future<_CategoryDraft?> _showCategoryFormDialog({
    required String title,
    _Category? initialCategory,
  }) {
    return showDialog<_CategoryDraft>(
      context: context,
      builder: (context) {
        return _CategoryFormDialog(
          title: title,
          initialDraft: _CategoryDraft.fromCategory(initialCategory),
        );
      },
    );
  }

  Future<void> _createCategory() async {
    final draft = await _showCategoryFormDialog(title: 'Thêm danh mục mới');
    if (draft == null) {
      return;
    }

    if (_isDuplicateCategoryName(draft.name)) {
      _showSnack('Tên danh mục đã tồn tại.', isError: true);
      return;
    }

    final created = _Category(
      id: _nextCategoryId(),
      name: draft.name,
      description: draft.description,
      productCount: 0,
    );

    final remoteOk = await widget.api.postAction(
      '/categories',
      body: created.toPayload(),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      categories = [created, ...categories];
      currentPage = 1;
    });

    _syncCategoriesCache();

    if (remoteOk) {
      _showSnack('Đã thêm danh mục mới.');
    } else {
      _showSnack('Đã thêm danh mục (chế độ cục bộ, backend chưa sẵn sàng).');
    }
  }

  Future<void> _editCategory(_Category category) async {
    final draft = await _showCategoryFormDialog(
      title: 'Chỉnh sửa danh mục',
      initialCategory: category,
    );
    if (draft == null) {
      return;
    }

    if (_isDuplicateCategoryName(draft.name, excludeId: category.id)) {
      _showSnack('Tên danh mục đã tồn tại.', isError: true);
      return;
    }

    final updated = category.copyWith(
      name: draft.name,
      description: draft.description,
    );

    final remoteOk = await widget.api.putAction(
      '/categories/${category.id}',
      body: updated.toPayload(),
    );

    if (!mounted) {
      return;
    }

    setState(() {
      categories = categories
          .map((item) => item.id == category.id ? updated : item)
          .toList();
    });

    _syncCategoriesCache();

    if (remoteOk) {
      _showSnack('Đã cập nhật danh mục.');
    } else {
      _showSnack('Đã cập nhật cục bộ (backend chưa sẵn sàng).');
    }
  }

  Future<void> _deleteCategory(_Category category) async {
    final productsUsingCategory = await _countProductsByCategory(category.name);

    if (!mounted) {
      return;
    }

    final blockedCount = productsUsingCategory > category.productCount
        ? productsUsingCategory
        : category.productCount;

    if (blockedCount > 0) {
      _showSnack(
        'Không thể xóa danh mục đang được dùng bởi $blockedCount sản phẩm.',
        isError: true,
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xóa danh mục'),
          content: Text('Bạn có chắc muốn xóa danh mục ${category.name}?'),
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

    final remoteOk = await widget.api.deleteAction(
      '/categories/${category.id}',
    );

    if (!mounted) {
      return;
    }

    setState(() {
      categories = categories.where((item) => item.id != category.id).toList();
      final totalPages = (categories.length / itemsPerPage).ceil().clamp(
        1,
        999,
      );
      if (currentPage > totalPages) {
        currentPage = totalPages;
      }
    });

    _syncCategoriesCache();

    if (remoteOk) {
      _showSnack('Đã xóa danh mục.');
    } else {
      _showSnack('Đã xóa cục bộ (backend chưa sẵn sàng).');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final columns = width >= 1100
        ? 3
        : width >= 760
        ? 2
        : 1;

    final query = searchController.text.trim().toLowerCase();
    final filtered = categories.where((item) {
      return query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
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
          title: 'Quản lý danh mục',
          subtitle: 'Phân loại vật liệu xây dựng',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ElevatedButton.icon(
                onPressed: _createCategory,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Thêm danh mục'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (filtered.isEmpty)
          AppPanel(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 34),
              child: Column(
                children: [
                  const Icon(
                    Icons.category_outlined,
                    size: 50,
                    color: AppColors.mutedForeground,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Không tìm thấy danh mục',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Thử tìm kiếm với từ khóa khác hoặc thêm danh mục mới',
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
              childAspectRatio: columns == 1
                  ? 2.65
                  : columns == 2
                  ? 1.95
                  : 2.05,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemBuilder: (context, index) {
              final item = pageData[index];
              return AppPanel(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.infoSoft,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.account_tree_outlined,
                            color: AppColors.primary,
                            size: 21,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: () => _editCategory(item),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          visualDensity: VisualDensity.compact,
                          splashRadius: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: 26,
                            height: 26,
                          ),
                        ),
                        const SizedBox(width: 10),
                        IconButton(
                          onPressed: () => _deleteCategory(item),
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 18,
                          ),
                          visualDensity: VisualDensity.compact,
                          splashRadius: 18,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: 26,
                            height: 26,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedForeground,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    RichText(
                      text: TextSpan(
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.foreground,
                          fontWeight: FontWeight.w500,
                        ),
                        children: [
                          TextSpan(
                            text: '${item.productCount}',
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const TextSpan(text: ' sản phẩm'),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        if (filtered.length > itemsPerPage) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: Row(
              children: [
                Text(
                  'Hiển thị ${(currentPage - 1) * itemsPerPage + 1} đến ${((currentPage - 1) * itemsPerPage + pageData.length)} trong tổng số ${filtered.length} danh mục',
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

class _Category {
  const _Category({
    required this.id,
    required this.name,
    required this.description,
    required this.productCount,
  });

  factory _Category.fromMap(Map<String, dynamic> map) {
    int toInt(dynamic value) {
      if (value is int) {
        return value;
      }
      if (value is double) {
        return value.round();
      }
      return int.tryParse('$value') ?? 0;
    }

    return _Category(
      id: toInt(map['id'] ?? map['categoryId']),
      name: (map['name'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      productCount: toInt(
        map['productCount'] ?? map['product_count'] ?? map['count'],
      ),
    );
  }

  final int id;
  final String name;
  final String description;
  final int productCount;

  _Category copyWith({
    int? id,
    String? name,
    String? description,
    int? productCount,
  }) {
    return _Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      productCount: productCount ?? this.productCount,
    );
  }

  Map<String, dynamic> toPayload() {
    return {
      'name': name,
      'description': description,
      'productCount': productCount,
    };
  }

  Map<String, dynamic> toMap() {
    return {'id': id, ...toPayload()};
  }
}

class _CategoryDraft {
  const _CategoryDraft({required this.name, required this.description});

  factory _CategoryDraft.fromCategory(_Category? category) {
    if (category == null) {
      return const _CategoryDraft(name: '', description: '');
    }

    return _CategoryDraft(
      name: category.name,
      description: category.description,
    );
  }

  final String name;
  final String description;
}

class _CategoryFormDialog extends StatefulWidget {
  const _CategoryFormDialog({required this.title, required this.initialDraft});

  final String title;
  final _CategoryDraft initialDraft;

  @override
  State<_CategoryFormDialog> createState() => _CategoryFormDialogState();
}

class _CategoryFormDialogState extends State<_CategoryFormDialog> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  late final TextEditingController nameController;
  late final TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.initialDraft.name);
    descriptionController = TextEditingController(
      text: widget.initialDraft.description,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!formKey.currentState!.validate()) {
      return;
    }

    Navigator.pop(
      context,
      _CategoryDraft(
        name: nameController.text.trim(),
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
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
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
                  const Text('Tên danh mục'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: 'Nhập tên danh mục',
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) {
                        return 'Vui lòng nhập tên danh mục';
                      }
                      if (text.length < 2) {
                        return 'Tên danh mục cần ít nhất 2 ký tự';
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
                      hintText: 'Nhập mô tả danh mục',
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
                            isCreateMode ? 'Tạo danh mục' : 'Lưu thay đổi',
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
