import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_toast.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';

class StaffPage extends StatefulWidget {
  const StaffPage({super.key, required this.api});

  final WarehouseApi api;

  @override
  State<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends State<StaffPage> {
  final TextEditingController searchController = TextEditingController();
  int currentPage = 1;
  static const int itemsPerPage = 5;
  String selectedStatusFilter = 'all';
  bool isStaffDialogOpen = false;

  static const List<MapEntry<String, String>> _statusFilters = [
    MapEntry('all', 'Tất cả'),
    MapEntry('active', 'Đang làm việc'),
    MapEntry('probation', 'Thử việc'),
    MapEntry('resigned', 'Đã nghỉ việc'),
  ];

  static const List<_Staff> _fallbackStaffData = [
    _Staff(
      'Nguyễn Văn A',
      'Quản lý kho',
      'nguyenvana@example.com',
      '0901234567',
      'active',
    ),
    _Staff(
      'Trần Thị B',
      'Nhân viên kho',
      'tranthib@example.com',
      '0902234567',
      'active',
    ),
    _Staff('Lê Văn C', 'Lái xe', 'levanc@example.com', '0903234567', 'active'),
    _Staff(
      'Phạm Thị D',
      'Kế toán',
      'phamthid@example.com',
      '0904234567',
      'active',
    ),
    _Staff(
      'Hoàng Văn E',
      'Nhân viên kho',
      'hoangvane@example.com',
      '0905234567',
      'probation',
    ),
    _Staff(
      'Ngô Thị F',
      'Kế toán',
      'ngothif@example.com',
      '0906234567',
      'active',
    ),
    _Staff(
      'Đặng Văn G',
      'Lái xe',
      'dangvang@example.com',
      '0907234567',
      'resigned',
    ),
    _Staff(
      'Bùi Thị H',
      'Bảo vệ',
      'buithih@example.com',
      '0908234567',
      'active',
    ),
  ];

  late List<_Staff> staffData;

  @override
  void initState() {
    super.initState();
    staffData = List<_Staff>.of(_fallbackStaffData);
    _loadStaff();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> _loadStaff() async {
    final response = await widget.api.fetchStaff();
    final mapped = response
        .map(_Staff.fromMap)
        .where((item) => item.name.isNotEmpty)
        .toList();

    if (!mounted) {
      return;
    }

    setState(() {
      if (mapped.isNotEmpty) {
        staffData = mapped;
      }
      currentPage = 1;
    });
  }

  void _showSnack(String message, {bool isError = false}) {
    if (isError) {
      AppToast.error(context, message);
      return;
    }
    AppToast.success(context, message);
  }

  Future<void> _onAddStaff() async {
    if (isStaffDialogOpen) {
      return;
    }
    isStaffDialogOpen = true;
    final created = await _showStaffFormDialog().whenComplete(() {
      isStaffDialogOpen = false;
    });
    if (created == null || !mounted) {
      return;
    }

    setState(() {
      staffData = [created, ...staffData];
      currentPage = 1;
    });
    _showSnack('Đã thêm nhân viên ${created.name}.');
  }

  Future<void> _onEditStaff(_Staff staff) async {
    if (isStaffDialogOpen) {
      return;
    }

    final index = staffData.indexOf(staff);
    if (index == -1) {
      return;
    }

    isStaffDialogOpen = true;
    final updated = await _showStaffFormDialog(initialStaff: staff)
        .whenComplete(() {
          isStaffDialogOpen = false;
        });
    if (updated == null || !mounted) {
      return;
    }

    setState(() {
      staffData[index] = updated;
    });
    _showSnack('Đã cập nhật thông tin ${updated.name}.');
  }

  Future<void> _onDeleteStaff(_Staff staff) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xóa nhân viên'),
          content: Text('Bạn có chắc chắn muốn xóa ${staff.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.destructive,
                foregroundColor: AppColors.destructiveForeground,
              ),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      staffData.remove(staff);
      currentPage = 1;
    });
    _showSnack('Đã xóa nhân viên ${staff.name}.');
  }

  void _onChangeStatus(_Staff staff, String nextStatus) {
    final index = staffData.indexOf(staff);
    if (index == -1 || staff.status == nextStatus) {
      return;
    }

    setState(() {
      staffData[index] = staff.copyWith(status: nextStatus);
      currentPage = 1;
    });

    final label = switch (nextStatus) {
      'active' => 'Đang làm việc',
      'probation' => 'Thử việc',
      _ => 'Đã nghỉ việc',
    };
    _showSnack('Đã cập nhật trạng thái ${staff.name}: $label.');
  }

  Future<_Staff?> _showStaffFormDialog({_Staff? initialStaff}) async {
    final formKey = GlobalKey<FormState>();
    var name = initialStaff?.name ?? '';
    var role = initialStaff?.role ?? '';
    var email = initialStaff?.email ?? '';
    var phone = initialStaff?.phone ?? '';
    var status = initialStaff?.status ?? 'active';

    final result = await showDialog<_Staff>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return AlertDialog(
              title: Text(
                initialStaff == null ? 'Thêm nhân viên' : 'Cập nhật nhân viên',
              ),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextFormField(
                          initialValue: name,
                          decoration: const InputDecoration(
                            labelText: 'Họ và tên',
                          ),
                          onChanged: (value) => name = value,
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) {
                              return 'Vui lòng nhập họ tên';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          initialValue: role,
                          decoration: const InputDecoration(
                            labelText: 'Chức vụ',
                          ),
                          onChanged: (value) => role = value,
                          validator: (value) {
                            if ((value ?? '').trim().isEmpty) {
                              return 'Vui lòng nhập chức vụ';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          initialValue: email,
                          decoration: const InputDecoration(labelText: 'Email'),
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (value) => email = value,
                          validator: (value) {
                            final email = (value ?? '').trim();
                            if (email.isEmpty) {
                              return 'Vui lòng nhập email';
                            }
                            final valid = RegExp(
                              r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                            ).hasMatch(email);
                            if (!valid) {
                              return 'Email không hợp lệ';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          initialValue: phone,
                          decoration: const InputDecoration(
                            labelText: 'Số điện thoại',
                          ),
                          keyboardType: TextInputType.phone,
                          onChanged: (value) => phone = value,
                          validator: (value) {
                            final phone = (value ?? '').trim();
                            if (phone.isEmpty) {
                              return 'Vui lòng nhập số điện thoại';
                            }
                            final valid = RegExp(
                              r'^[0-9]{9,15}$',
                            ).hasMatch(phone);
                            if (!valid) {
                              return 'Số điện thoại không hợp lệ';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          initialValue: status,
                          decoration: const InputDecoration(
                            labelText: 'Trạng thái',
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'active',
                              child: Text('Đang làm việc'),
                            ),
                            DropdownMenuItem(
                              value: 'probation',
                              child: Text('Thử việc'),
                            ),
                            DropdownMenuItem(
                              value: 'resigned',
                              child: Text('Đã nghỉ việc'),
                            ),
                          ],
                          onChanged: (value) {
                            if (value == null) {
                              return;
                            }
                            setDialogState(() {
                              status = value;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Hủy'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (!(formKey.currentState?.validate() ?? false)) {
                      return;
                    }

                    Navigator.pop(
                      dialogContext,
                      _Staff(
                        name.trim(),
                        role.trim(),
                        email.trim(),
                        phone.trim(),
                        status,
                      ),
                    );
                  },
                  child: Text(initialStaff == null ? 'Thêm' : 'Cập nhật'),
                ),
              ],
            );
          },
        );
      },
    );
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final query = searchController.text.trim().toLowerCase();

    final filtered = staffData.where((item) {
      final matchesQuery =
          query.isEmpty ||
          item.name.toLowerCase().contains(query) ||
          item.email.toLowerCase().contains(query) ||
          item.role.toLowerCase().contains(query) ||
          item.phone.contains(query);

      final matchesStatus =
          selectedStatusFilter == 'all' || item.status == selectedStatusFilter;

      return matchesQuery && matchesStatus;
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
          title: 'Quản lý nhân viên',
          subtitle: 'Danh sách và thông tin nhân viên',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: _loadStaff,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(40, 40),
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.refresh_rounded, size: 18),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _onAddStaff,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Thêm nhân viên'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AppPanel(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: searchController,
                onChanged: (_) => setState(() => currentPage = 1),
                decoration: const InputDecoration(
                  hintText: 'Tìm kiếm theo tên, email hoặc chức vụ...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in _statusFilters)
                    ChoiceChip(
                      label: Text(status.value),
                      selected: selectedStatusFilter == status.key,
                      onSelected: (_) {
                        setState(() {
                          selectedStatusFilter = status.key;
                          currentPage = 1;
                        });
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        AppPanel(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 0),
          child: Column(
            children: [
              if (pageData.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 44),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.groups_outlined,
                        size: 50,
                        color: AppColors.mutedForeground,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Không tìm thấy nhân viên',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Thử tìm kiếm với từ khóa khác',
                        style: TextStyle(color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                )
              else
                _StaffTable(
                  staff: pageData,
                  onEdit: _onEditStaff,
                  onDelete: _onDeleteStaff,
                  onChangeStatus: _onChangeStatus,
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
}

class _StaffTable extends StatelessWidget {
  const _StaffTable({
    required this.staff,
    required this.onEdit,
    required this.onDelete,
    required this.onChangeStatus,
  });

  final List<_Staff> staff;
  final ValueChanged<_Staff> onEdit;
  final ValueChanged<_Staff> onDelete;
  final void Function(_Staff staff, String status) onChangeStatus;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final minTableWidth = constraints.maxWidth > 1080
            ? constraints.maxWidth
            : 1080.0;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: minTableWidth),
            child: DataTable(
              headingRowHeight: 46,
              dataRowMinHeight: 64,
              dataRowMaxHeight: 84,
              horizontalMargin: 12,
              columnSpacing: 42,
              columns: const [
                DataColumn(label: Text('Nhân viên')),
                DataColumn(label: Text('Chức vụ')),
                DataColumn(label: Text('Liên hệ')),
                DataColumn(label: Text('Trạng thái')),
                DataColumn(label: Text('Thao tác')),
              ],
              rows: staff.map((item) {
                return DataRow(
                  cells: [
                    DataCell(
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.infoSoft,
                            foregroundColor: AppColors.primary,
                            child: Text(
                              item.name.substring(0, 1).toUpperCase(),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            item.name,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      Text(
                        item.role,
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ),
                    DataCell(
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.mail_outline_rounded,
                                size: 14,
                                color: AppColors.mutedForeground,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                item.email,
                                style: const TextStyle(
                                  color: AppColors.mutedForeground,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.phone_outlined,
                                size: 14,
                                color: AppColors.mutedForeground,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                item.phone,
                                style: const TextStyle(
                                  color: AppColors.mutedForeground,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    DataCell(
                      PopupMenuButton<String>(
                        onSelected: (value) => onChangeStatus(item, value),
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'active',
                            child: Text('Đang làm việc'),
                          ),
                          PopupMenuItem(
                            value: 'probation',
                            child: Text('Thử việc'),
                          ),
                          PopupMenuItem(
                            value: 'resigned',
                            child: Text('Đã nghỉ việc'),
                          ),
                        ],
                        child: _statusChip(item.status),
                      ),
                    ),
                    DataCell(
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => onEdit(item),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                          ),
                          IconButton(
                            onPressed: () => onDelete(item),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                          ),
                        ],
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

  Widget _statusChip(String status) {
    final (label, bg, fg) = switch (status) {
      'active' => ('Đang làm việc', const Color(0xFFEAF8EC), AppColors.success),
      'probation' => (
        'Thử việc',
        const Color(0xFFFFF6D9),
        const Color(0xFF9D6A00),
      ),
      _ => ('Đã nghỉ việc', const Color(0xFFF2F3F5), const Color(0xFF667085)),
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

class _Staff {
  const _Staff(this.name, this.role, this.email, this.phone, this.status);

  factory _Staff.fromMap(Map<String, dynamic> map) {
    return _Staff(
      (map['name'] ?? '').toString(),
      (map['role'] ?? '').toString(),
      (map['email'] ?? '').toString(),
      (map['phone'] ?? '').toString(),
      (map['status'] ?? 'active').toString(),
    );
  }

  final String name;
  final String role;
  final String email;
  final String phone;
  final String status;

  _Staff copyWith({
    String? name,
    String? role,
    String? email,
    String? phone,
    String? status,
  }) {
    return _Staff(
      name ?? this.name,
      role ?? this.role,
      email ?? this.email,
      phone ?? this.phone,
      status ?? this.status,
    );
  }
}
