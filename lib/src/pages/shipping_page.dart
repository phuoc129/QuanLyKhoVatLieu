import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';

class ShippingPage extends StatefulWidget {
  const ShippingPage({super.key, required this.api});

  final WarehouseApi api;

  @override
  State<ShippingPage> createState() => _ShippingPageState();
}

class _ShippingPageState extends State<ShippingPage> {
  static const List<_Shipment> _fallbackShipments = [
    _Shipment(
      'VC001',
      'DH001',
      'Công trường Tân Bình',
      'Lê Văn C',
      'delivering',
      60,
    ),
    _Shipment(
      'VC002',
      'DH003',
      'Dự án Phú Nhuận',
      'Nguyễn Văn D',
      'completed',
      100,
    ),
    _Shipment('VC003', 'DH004', 'Kho Bình Thạnh', 'Trần Văn E', 'pending', 0),
  ];

  late List<_Shipment> shipments;

  @override
  void initState() {
    super.initState();
    shipments = List<_Shipment>.of(_fallbackShipments);
    _loadShipments();
  }

  Future<void> _loadShipments() async {
    final response = await widget.api.fetchShipments();
    final mapped = response
        .map(_Shipment.fromMap)
        .where((item) => item.code.isNotEmpty)
        .toList();

    if (!mounted) {
      return;
    }

    setState(() {
      if (mapped.isNotEmpty) {
        shipments = mapped;
      }
    });
  }

  void _showAddShippingDialog() {
    showDialog(
      context: context,
      builder: (context) => _AddShippingDialog(
        onAdd: (shipment) {
          setState(() {
            shipments.add(shipment);
          });
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _showEditShippingDialog(_Shipment shipment) {
    showDialog(
      context: context,
      builder: (context) => _EditShippingDialog(
        shipment: shipment,
        onUpdate: (updatedShipment) {
          setState(() {
            final index = shipments.indexWhere((s) => s.code == shipment.code);
            if (index != -1) {
              shipments[index] = updatedShipment;
            }
          });
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _deleteShipment(_Shipment shipment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa vận chuyên'),
        content: Text('Bạn có chắc chắn muốn xóa vận chuyên ${shipment.code}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                shipments.removeWhere((s) => s.code == shipment.code);
              });
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageHeader(
          title: 'Quản lý vận chuyển',
          subtitle: 'Theo dõi tiến trình giao hàng',
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: _loadShipments,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(40, 40),
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(Icons.refresh_rounded, size: 18),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: _showAddShippingDialog,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Thêm vận chuyển'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...shipments.map(
          (item) => _ShipmentCard(
            item: item,
            onEdit: () => _showEditShippingDialog(item),
            onDelete: () => _deleteShipment(item),
          ),
        ),
      ],
    );
  }
}

class _ShipmentCard extends StatelessWidget {
  const _ShipmentCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final _Shipment item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final status = switch (item.status) {
      'pending' => (
        'Chờ vận chuyển',
        const Color(0xFFFFF7DB),
        AppColors.warning,
      ),
      'delivering' => ('Đang giao', AppColors.infoSoft, AppColors.primary),
      _ => ('Hoàn thành', const Color(0xFFEAF8EC), AppColors.success),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.infoSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.local_shipping_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.code,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        'Đơn hàng: ${item.order}',
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: status.$2,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    status.$1,
                    style: TextStyle(
                      color: status.$3,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.mutedForeground,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Điểm đến',
                              style: TextStyle(
                                color: AppColors.mutedForeground,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              item.destination,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      const Icon(
                        Icons.inventory_2_outlined,
                        size: 18,
                        color: AppColors.mutedForeground,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Tài xế',
                              style: TextStyle(
                                color: AppColors.mutedForeground,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              item.driver,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (item.status == 'delivering') ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  const Text(
                    'Tiến độ',
                    style: TextStyle(color: AppColors.mutedForeground),
                  ),
                  const Spacer(),
                  Text(
                    '${item.progress}%',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  minHeight: 8,
                  value: item.progress / 100,
                  backgroundColor: const Color(0xFFE8EDF4),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AddShippingDialog extends StatefulWidget {
  const _AddShippingDialog({required this.onAdd});

  final Function(_Shipment) onAdd;

  @override
  State<_AddShippingDialog> createState() => _AddShippingDialogState();
}

class _AddShippingDialogState extends State<_AddShippingDialog> {
  final _orderController = TextEditingController();
  final _destinationController = TextEditingController();
  final _driverController = TextEditingController();
  String _selectedStatus = 'pending';

  final List<String> _statuses = ['pending', 'delivering', 'completed'];
  final Map<String, String> _statusLabels = {
    'pending': 'Chờ vận chuyển',
    'delivering': 'Đang giao',
    'completed': 'Hoàn thành',
  };

  @override
  void dispose() {
    _orderController.dispose();
    _destinationController.dispose();
    _driverController.dispose();
    super.dispose();
  }

  void _handleAdd() {
    if (_orderController.text.isEmpty ||
        _destinationController.text.isEmpty ||
        _driverController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin')),
      );
      return;
    }

    final newShipment = _Shipment(
      'VC${DateTime.now().millisecondsSinceEpoch}',
      _orderController.text,
      _destinationController.text,
      _driverController.text,
      _selectedStatus,
      _selectedStatus == 'delivering' ? 0 : 100,
    );

    widget.onAdd(newShipment);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Thêm vận chuyên mới'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mã đơn hàng *',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _orderController,
              decoration: InputDecoration(
                hintText: 'Ví dụ: DH001',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Điểm đến *',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _destinationController,
              decoration: InputDecoration(
                hintText: 'Nhập địa chỉ giao hàng',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tài xế *',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _driverController,
              decoration: InputDecoration(
                hintText: 'Tên tài xế',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Trạng thái',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              items: _statuses.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(_statusLabels[status] ?? status),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedStatus = value);
                }
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: _handleAdd,
          child: const Text('Thêm vận chuyên'),
        ),
      ],
    );
  }
}

class _EditShippingDialog extends StatefulWidget {
  const _EditShippingDialog({required this.shipment, required this.onUpdate});

  final _Shipment shipment;
  final Function(_Shipment) onUpdate;

  @override
  State<_EditShippingDialog> createState() => _EditShippingDialogState();
}

class _EditShippingDialogState extends State<_EditShippingDialog> {
  late TextEditingController _orderController;
  late TextEditingController _destinationController;
  late TextEditingController _driverController;
  late String _selectedStatus;
  late int _progress;

  final List<String> _statuses = ['pending', 'delivering', 'completed'];
  final Map<String, String> _statusLabels = {
    'pending': 'Chờ vận chuyển',
    'delivering': 'Đang giao',
    'completed': 'Hoàn thành',
  };

  @override
  void initState() {
    super.initState();
    _orderController = TextEditingController(text: widget.shipment.order);
    _destinationController = TextEditingController(
      text: widget.shipment.destination,
    );
    _driverController = TextEditingController(text: widget.shipment.driver);
    _selectedStatus = widget.shipment.status;
    _progress = widget.shipment.progress;
  }

  @override
  void dispose() {
    _orderController.dispose();
    _destinationController.dispose();
    _driverController.dispose();
    super.dispose();
  }

  void _handleUpdate() {
    if (_orderController.text.isEmpty ||
        _destinationController.text.isEmpty ||
        _driverController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng điền đầy đủ thông tin')),
      );
      return;
    }

    final updatedShipment = _Shipment(
      widget.shipment.code,
      _orderController.text,
      _destinationController.text,
      _driverController.text,
      _selectedStatus,
      _progress,
    );

    widget.onUpdate(updatedShipment);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Chỉnh sửa vận chuyên ${widget.shipment.code}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Mã đơn hàng *',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _orderController,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Điểm đến *',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _destinationController,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tài xế *',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _driverController,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Trạng thái',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedStatus,
              items: _statuses.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(_statusLabels[status] ?? status),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedStatus = value);
                }
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Tiến độ: $_progress%',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Slider(
              value: _progress.toDouble(),
              min: 0,
              max: 100,
              divisions: 10,
              onChanged: (value) {
                setState(() => _progress = value.toInt());
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Hủy'),
        ),
        ElevatedButton(
          onPressed: _handleUpdate,
          child: const Text('Lưu thay đổi'),
        ),
      ],
    );
  }
}

class _Shipment {
  const _Shipment(
    this.code,
    this.order,
    this.destination,
    this.driver,
    this.status,
    this.progress,
  );

  factory _Shipment.fromMap(Map<String, dynamic> map) {
    int toInt(dynamic value) {
      if (value is int) {
        return value;
      }
      if (value is double) {
        return value.round();
      }
      return int.tryParse('$value') ?? 0;
    }

    return _Shipment(
      (map['code'] ?? '').toString(),
      (map['order'] ?? '').toString(),
      (map['destination'] ?? '').toString(),
      (map['driver'] ?? '').toString(),
      (map['status'] ?? 'pending').toString(),
      toInt(map['progress']),
    );
  }

  final String code;
  final String order;
  final String destination;
  final String driver;
  final String status;
  final int progress;
}
