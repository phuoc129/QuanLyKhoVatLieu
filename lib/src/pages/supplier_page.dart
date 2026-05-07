import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_toast.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';

// ==========================================
// MODEL DỮ LIỆU ĐÃ ĐƯỢC NÂNG CẤP ĐỂ TÍNH TOÁN
// ==========================================
class PaymentRecord {
  final String id;
  final String date;
  final double amount;
  final String method;
  final String note;

  PaymentRecord({required this.id, required this.date, required this.amount, required this.method, required this.note});
}

class SupplierItem {
  final String id;
  String name;
  String phone;
  String email;
  String category;
  double totalDebt;  // Tổng công nợ (Dạng số)
  double paidAmount; // Đã thanh toán (Dạng số)
  String status;
  bool isDanger;
  List<PaymentRecord> paymentHistory; // Danh sách lịch sử thanh toán

  // Tự động tính số nợ còn lại
  double get remainingDebt => totalDebt - paidAmount;

  SupplierItem({
    required this.id, required this.name, required this.phone, required this.email, 
    required this.category, required this.totalDebt, required this.paidAmount, 
    required this.status, required this.isDanger, required this.paymentHistory
  });
}

class SupplierPage extends StatefulWidget {
  const SupplierPage({super.key, required this.api});

  final WarehouseApi api;

  @override
  State<SupplierPage> createState() => _SupplierPageState();
}

class _SupplierPageState extends State<SupplierPage> {
  bool isLoading = true;
  List<SupplierItem> _allSuppliers = [];
  String _searchQuery = '';
  
  SupplierItem? _selectedSupplier;
  int _activeDetailTab = 0; 

  List<SupplierItem> get _filteredSuppliers {
    if (_searchQuery.isEmpty) return _allSuppliers;
    final lowerQuery = _searchQuery.toLowerCase();
    return _allSuppliers.where((item) {
      return item.id.toLowerCase().contains(lowerQuery) ||
             item.name.toLowerCase().contains(lowerQuery) ||
             item.phone.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  // Hàm fomat tiền tệ (VD: 150000000 -> 150,000,000 đ)
  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} đ';
  }

  // Hàm lấy ngày hiện tại định dạng DD/MM/YYYY
  String _getToday() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
  }

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
  }

  Future<void> _loadSuppliers() async {
    setState(() => isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    
    if (mounted) {
      setState(() {
        _allSuppliers = [
          SupplierItem(
            id: 'NCC001', name: 'Công ty Cổ phần Xi măng Hà Tiên', phone: '0901234567', email: 'contact@hatien.vn', category: 'Xi măng', 
            totalDebt: 320000000, paidAmount: 170000000, status: 'Đang giao dịch', isDanger: true,
            paymentHistory: [
              PaymentRecord(id: 'PC001', date: '12/10/2023', amount: 100000000, method: 'Chuyển khoản', note: 'Thanh toán đợt 1 phiếu PN001'),
              PaymentRecord(id: 'PC002', date: '20/10/2023', amount: 70000000, method: 'Chuyển khoản', note: 'Thanh toán đợt 2 phiếu PN002'),
            ]
          ),
          SupplierItem(
            id: 'NCC002', name: 'Nhà máy Thép Hòa Phát', phone: '0987654321', email: 'sales@hoaphat.com.vn', category: 'Sắt thép', 
            totalDebt: 0, paidAmount: 0, status: 'Ngừng giao dịch', isDanger: false, paymentHistory: []
          ),
          SupplierItem(
            id: 'NCC003', name: 'Vật liệu Xây dựng Đồng Nai', phone: '0912345678', email: 'info@dongnai.vn', category: 'Cát đá', 
            totalDebt: 45000000, paidAmount: 0, status: 'Đang giao dịch', isDanger: true, paymentHistory: []
          ),
        ];
        isLoading = false;
      });
    }
  }

  // ==========================================
  // BOX CHỨC NĂNG: THANH TOÁN NỢ
  // ==========================================
  void _showPaymentDialog(SupplierItem supplier) {
    String payAmountStr = '';
    String method = 'Chuyển khoản';
    String note = '';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder( // Dùng StatefulBuilder để input nhập mượt mà trong Dialog
        builder: (context, setStateDialog) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            titlePadding: EdgeInsets.zero,
            contentPadding: EdgeInsets.zero,
            content: Container(
              width: 500,
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Thanh toán công nợ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 24),
                    
                    _buildInputGroup('Số tiền thanh toán', '', keyboardType: TextInputType.number, onChanged: (v) => payAmountStr = v),
                    const SizedBox(height: 16),
                    
                    _buildDropdownGroup('Phương thức', ['Tiền mặt', 'Chuyển khoản'], method, (v) => setStateDialog(() => method = v!)),
                    const SizedBox(height: 16),
                    
                    _buildInputGroup('Ngày thanh toán', _getToday(), readOnly: true, suffixIcon: const Icon(Icons.calendar_today, size: 18, color: Colors.grey), onChanged: (v){}),
                    const SizedBox(height: 16),
                    
                    _buildInputGroup('Ghi chú', '', maxLines: 3, onChanged: (v) => note = v),
                    
                    const SizedBox(height: 32),
                    const Divider(),
                    const SizedBox(height: 16),
                    
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy', style: TextStyle(color: Colors.grey))),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () {
                            double amount = double.tryParse(payAmountStr.replaceAll(',', '')) ?? 0;
                            if (amount <= 0) {
                              AppToast.error(context, 'Vui lòng nhập số tiền hợp lệ!');
                              return;
                            }
                            if (amount > supplier.remainingDebt) {
                              AppToast.error(context, 'Số tiền vượt quá công nợ còn lại!');
                              return;
                            }

                            // CẬP NHẬT DỮ LIỆU THẬT
                            setState(() {
                              supplier.paidAmount += amount;
                              supplier.paymentHistory.insert(0, PaymentRecord(
                                id: 'PC00${supplier.paymentHistory.length + 3}', 
                                date: _getToday(), 
                                amount: amount, 
                                method: method, 
                                note: note.isEmpty ? 'Thanh toán nợ' : note
                              ));
                            });
                            
                            Navigator.pop(ctx);
                            AppToast.success(context, 'Thanh toán thành công!');
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                          child: const Text('Xác nhận thanh toán'),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          );
        }
      ),
    );
  }

  // ==========================================
  // CÁC BOX CHỨC NĂNG (Thêm, Sửa, Xóa)
  // ==========================================
  void _showAddBox() {
    // Tương tự, khởi tạo các thông số nợ = 0
    String newName = '', newPhone = '', newEmail = '';
    String newCategory = 'Xi măng', newStatus = 'Đang giao dịch';
    String nextId = 'NCC00${_allSuppliers.length + 1}';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.all(24),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Thêm nhà cung cấp mới', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                Row(children: [Expanded(child: _buildInputGroup('Mã NCC', nextId, readOnly: true, onChanged: (v){})), const SizedBox(width: 16), Expanded(child: _buildInputGroup('Tên NCC', '', onChanged: (v) => newName = v))]),
                const SizedBox(height: 16),
                Row(children: [Expanded(child: _buildInputGroup('Số điện thoại', '', onChanged: (v) => newPhone = v)), const SizedBox(width: 16), Expanded(child: _buildInputGroup('Email', '', onChanged: (v) => newEmail = v))]),
                const SizedBox(height: 16),
                Row(children: [Expanded(child: _buildDropdownGroup('Nhóm vật liệu', ['Xi măng', 'Sắt thép', 'Cát đá', 'Khác'], newCategory, (v) => newCategory = v!)), const SizedBox(width: 16), Expanded(child: _buildDropdownGroup('Trạng thái', ['Đang giao dịch', 'Ngừng giao dịch'], newStatus, (v) => newStatus = v!))]),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        if(newName.isEmpty) return;
                        setState(() => _allSuppliers.insert(0, SupplierItem(id: nextId, name: newName, phone: newPhone, email: newEmail, category: newCategory, totalDebt: 0, paidAmount: 0, status: newStatus, isDanger: false, paymentHistory: [])));
                        Navigator.pop(ctx);
                        AppToast.success(context, 'Đã thêm thành công!');
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white), child: const Text('Thêm mới'),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditBox(SupplierItem supplier) {
    String editedName = supplier.name, editedPhone = supplier.phone, editedEmail = supplier.email, editedCategory = supplier.category, editedStatus = supplier.status;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.all(24),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Cập nhật nhà cung cấp', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                Row(children: [Expanded(child: _buildInputGroup('Mã NCC', supplier.id, readOnly: true, onChanged: (v) {})), const SizedBox(width: 16), Expanded(child: _buildInputGroup('Tên NCC', editedName, onChanged: (v) => editedName = v))]),
                const SizedBox(height: 16),
                Row(children: [Expanded(child: _buildInputGroup('Số điện thoại', editedPhone, onChanged: (v) => editedPhone = v)), const SizedBox(width: 16), Expanded(child: _buildInputGroup('Email', editedEmail, onChanged: (v) => editedEmail = v))]),
                const SizedBox(height: 16),
                Row(children: [Expanded(child: _buildDropdownGroup('Nhóm vật liệu', ['Xi măng', 'Sắt thép', 'Cát đá', 'Khác'], editedCategory, (v) => editedCategory = v!)), const SizedBox(width: 16), Expanded(child: _buildDropdownGroup('Trạng thái', ['Đang giao dịch', 'Ngừng giao dịch'], editedStatus, (v) => editedStatus = v!))]),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () {
                        setState(() { supplier.name = editedName; supplier.phone = editedPhone; supplier.email = editedEmail; supplier.category = editedCategory; supplier.status = editedStatus; });
                        Navigator.pop(ctx);
                        AppToast.success(context, 'Lưu thành công!');
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white), child: const Text('Lưu thay đổi'),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(SupplierItem supplier) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xóa nhà cung cấp', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('Bạn có chắc chắn muốn xóa "${supplier.name}" không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _allSuppliers.removeWhere((item) => item.id == supplier.id);
                if (_selectedSupplier?.id == supplier.id) _selectedSupplier = null;
              });
              Navigator.pop(ctx);
              AppToast.success(context, 'Đã xóa thành công!');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // XÂY DỰNG GIAO DIỆN CHÍNH
  // ==========================================
  @override
  Widget build(BuildContext context) {
    if (_selectedSupplier != null) {
      return _buildDetailSafeView(_selectedSupplier!);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PageHeader(
            title: 'Quản lý nhà cung cấp',
            subtitle: 'Danh sách đối tác và nhà cung cấp vật liệu',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(onPressed: _loadSuppliers, icon: const Icon(Icons.refresh, size: 16), label: const Text('Làm mới')),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _showAddBox,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Thêm NCC'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (isLoading)
            const Padding(padding: EdgeInsets.all(40.0), child: Center(child: CircularProgressIndicator()))
          else
            _buildTableContent(),
        ],
      ),
    );
  }

  Widget _buildDetailSafeView(SupplierItem supplier) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => setState(() => _selectedSupplier = null)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(supplier.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Mã NCC: ${supplier.id}', style: const TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
              OutlinedButton.icon(onPressed: () => _showEditBox(supplier), icon: const Icon(Icons.edit_outlined, size: 16), label: const Text('Sửa')),
              const SizedBox(width: 12),
              OutlinedButton.icon(onPressed: () => _showDeleteDialog(supplier), icon: const Icon(Icons.delete_outline, size: 16, color: Colors.red), label: const Text('Xóa', style: TextStyle(color: Colors.red)), style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red))),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              _buildTabBtn(0, 'Tổng quan'),
              _buildTabBtn(1, 'Lịch sử nhập hàng'),
              _buildTabBtn(2, 'Quản lý công nợ'),
            ],
          ),
          const Divider(height: 1),
          const SizedBox(height: 24),
          _buildActiveTabContent(supplier),
        ],
      ),
    );
  }

  Widget _buildTabBtn(int index, String title) {
    bool isActive = _activeDetailTab == index;
    return InkWell(
      onTap: () => setState(() => _activeDetailTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: isActive ? AppColors.primary : Colors.transparent, width: 2))),
        child: Text(title, style: TextStyle(color: isActive ? AppColors.primary : Colors.grey, fontWeight: isActive ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }

  Widget _buildActiveTabContent(SupplierItem supplier) {
    if (_activeDetailTab == 0) return _buildOverviewTab(supplier);
    if (_activeDetailTab == 1) return _buildImportHistoryTab();
    return _buildDebtTab(supplier);
  }

  // TAB 1: TỔNG QUAN
  Widget _buildOverviewTab(SupplierItem supplier) {
    return AppPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Thông tin nhà cung cấp', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 24),
          Row(children: [Expanded(child: _buildInfoItem('Tên nhà cung cấp', supplier.name)), Expanded(child: _buildInfoItem('Mã NCC', supplier.id))]),
          const SizedBox(height: 16),
          Row(children: [Expanded(child: _buildInfoItem('Trạng thái', supplier.status, isStatus: true)), Expanded(child: _buildInfoItem('Nhóm vật liệu', supplier.category))]),
          const SizedBox(height: 16),
          Row(children: [Expanded(child: _buildInfoItem('Số điện thoại', supplier.phone)), Expanded(child: _buildInfoItem('Email', supplier.email))]),
        ],
      ),
    );
  }

  // TAB 2: LỊCH SỬ NHẬP HÀNG
  Widget _buildImportHistoryTab() {
    return AppPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Expanded(child: Text('Lịch sử nhập hàng', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                OutlinedButton.icon(onPressed: (){}, icon: const Icon(Icons.filter_list, size: 16), label: const Text('Lọc')),
              ],
            ),
          ),
          const Divider(height: 1),
          Container(
            color: Colors.grey.shade50,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: const Row(
              children: [
                Expanded(flex: 1, child: Text('Mã phiếu', style: TextStyle(fontWeight: FontWeight.w600))),
                Expanded(flex: 2, child: Text('Ngày nhập', style: TextStyle(fontWeight: FontWeight.w600))),
                Expanded(flex: 2, child: Text('Tổng tiền', style: TextStyle(fontWeight: FontWeight.w600))),
                Expanded(flex: 1, child: Text('Trạng thái', style: TextStyle(fontWeight: FontWeight.w600))),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                const Expanded(flex: 1, child: Text('PN001', style: TextStyle(fontWeight: FontWeight.w500, color: AppColors.primary))),
                const Expanded(flex: 2, child: Text('10/10/2023')),
                Expanded(flex: 2, child: Text(_formatCurrency(150000000), style: const TextStyle(fontWeight: FontWeight.w600))),
                const Expanded(flex: 1, child: Text('Hoàn thành', style: TextStyle(color: Colors.green, fontWeight: FontWeight.w500))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // TAB 3: QUẢN LÝ CÔNG NỢ (Đã thiết kế chuẩn theo hình)
  Widget _buildDebtTab(SupplierItem supplier) {
    return Column(
      children: [
        // Header Tab 3
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Quản lý công nợ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ElevatedButton.icon(
              onPressed: () => _showPaymentDialog(supplier),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Thanh toán nợ'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            )
          ],
        ),
        const SizedBox(height: 16),
        // Thống kê thẻ
        Row(
          children: [
            Expanded(child: _buildDebtCard('Tổng công nợ', _formatCurrency(supplier.totalDebt), Icons.account_balance_wallet, Colors.blue)),
            const SizedBox(width: 16),
            Expanded(child: _buildDebtCard('Đã thanh toán', _formatCurrency(supplier.paidAmount), Icons.check_circle, Colors.green)),
            const SizedBox(width: 16),
            Expanded(child: _buildDebtCard('Còn lại', _formatCurrency(supplier.remainingDebt), Icons.warning, Colors.red)),
          ],
        ),
        const SizedBox(height: 24),
        // Lịch sử thanh toán
        AppPanel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              const Padding(
                padding: EdgeInsets.all(16),
                child: Align(alignment: Alignment.centerLeft, child: Text('Lịch sử thanh toán', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
              ),
              const Divider(height: 1),
              Container(
                color: Colors.grey.shade50,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: const Row(
                  children: [
                    Expanded(flex: 1, child: Text('Mã GD', style: TextStyle(fontWeight: FontWeight.w600))),
                    Expanded(flex: 1, child: Text('Ngày', style: TextStyle(fontWeight: FontWeight.w600))),
                    Expanded(flex: 1, child: Text('Phương thức', style: TextStyle(fontWeight: FontWeight.w600))),
                    Expanded(flex: 1, child: Text('Số tiền', style: TextStyle(fontWeight: FontWeight.w600))),
                    Expanded(flex: 2, child: Text('Ghi chú', style: TextStyle(fontWeight: FontWeight.w600))),
                  ],
                ),
              ),
              const Divider(height: 1),
              if (supplier.paymentHistory.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Text('Chưa có lịch sử thanh toán nào.', style: TextStyle(color: Colors.grey)),
                )
              else
                ...supplier.paymentHistory.map((record) => Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Expanded(flex: 1, child: Text(record.id, style: const TextStyle(fontWeight: FontWeight.w500))),
                          Expanded(flex: 1, child: Text(record.date)),
                          Expanded(flex: 1, child: Text(record.method)),
                          Expanded(flex: 1, child: Text(_formatCurrency(record.amount), style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.green))),
                          Expanded(flex: 2, child: Text(record.note, style: const TextStyle(color: Colors.grey))),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                  ],
                )).toList(),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildDebtCard(String title, String amount, IconData icon, Color color) {
    return AppPanel(
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: color, size: 28)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 4),
                Text(amount, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, {bool isStatus = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        const SizedBox(height: 6),
        if (isStatus)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: value == 'Đang giao dịch' ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: value == 'Đang giao dịch' ? Colors.green : Colors.grey, width: 0.5)),
            child: Text(value, style: TextStyle(fontSize: 11, color: value == 'Đang giao dịch' ? Colors.green.shade700 : Colors.grey.shade700, fontWeight: FontWeight.w500)),
          )
        else
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
      ],
    );
  }

  // ==========================================
  // CÁC COMPONENT CỦA TRANG DANH SÁCH CHÍNH
  // ==========================================
  Widget _buildTableContent() {
    return AppPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildFilters(),
          const Divider(height: 1),
          _buildTableHead(),
          const Divider(height: 1),
          if (_filteredSuppliers.isEmpty)
            Padding(padding: const EdgeInsets.all(32), child: Center(child: Text(_searchQuery.isEmpty ? 'Không có dữ liệu' : 'Không tìm thấy kết quả phù hợp', style: const TextStyle(color: Colors.grey))))
          else
            Column(children: _filteredSuppliers.map((item) => Column(children: [_buildDataRow(item), const Divider(height: 1)])).toList()),
        ],
      ),
    );
  }

  Widget _buildInputGroup(String label, String initialVal, {bool readOnly = false, int maxLines = 1, TextInputType? keyboardType, Widget? suffixIcon, required Function(String) onChanged}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: initialVal, readOnly: readOnly, onChanged: onChanged, maxLines: maxLines, keyboardType: keyboardType,
          decoration: InputDecoration(
            isDense: true, fillColor: readOnly ? Colors.grey.shade100 : Colors.white, filled: readOnly, 
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12), 
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownGroup(String label, List<String> items, String current, Function(String?) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: items.contains(current) ? current : items.first,
          decoration: InputDecoration(isDense: true, contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12), border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
          items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildFilters() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: TextField(onChanged: (value) => setState(() => _searchQuery = value), decoration: InputDecoration(hintText: 'Tìm kiếm theo tên, mã, số điện thoại...', prefixIcon: const Icon(Icons.search), isDense: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))))),
        ],
      ),
    );
  }

  Widget _buildTableHead() {
    return Container(
      color: Colors.grey.shade50,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: const Row(
        children: [
          Expanded(flex: 1, child: Text('Mã NCC', style: TextStyle(fontWeight: FontWeight.w600))),
          Expanded(flex: 2, child: Text('Tên nhà cung cấp', style: TextStyle(fontWeight: FontWeight.w600))),
          Expanded(flex: 2, child: Text('Liên hệ', style: TextStyle(fontWeight: FontWeight.w600))),
          Expanded(flex: 1, child: Text('Nhóm VL', style: TextStyle(fontWeight: FontWeight.w600))),
          Expanded(flex: 1, child: Text('Công nợ', textAlign: TextAlign.right, style: TextStyle(fontWeight: FontWeight.w600))),
          Expanded(flex: 1, child: Text('Trạng thái', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600))),
          SizedBox(width: 60, child: Text('Thao tác', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }

  Widget _buildDataRow(SupplierItem supplier) {
    bool isActive = supplier.status == 'Đang giao dịch';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text(supplier.id)),
          Expanded(flex: 2, child: Text(supplier.name, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(flex: 2, child: Text('${supplier.phone}\n${supplier.email}', style: const TextStyle(fontSize: 13))),
          Expanded(flex: 1, child: Text(supplier.category)),
          Expanded(flex: 1, child: Text(_formatCurrency(supplier.remainingDebt), textAlign: TextAlign.right, style: TextStyle(color: supplier.isDanger ? Colors.red : Colors.green, fontWeight: FontWeight.bold))),
          Expanded(
            flex: 1,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: isActive ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: isActive ? Colors.green : Colors.grey, width: 0.5)),
                child: Text(supplier.status, style: TextStyle(fontSize: 11, color: isActive ? Colors.green.shade700 : Colors.grey.shade700, fontWeight: FontWeight.w500)),
              ),
            ),
          ),
          SizedBox(
            width: 60,
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              onSelected: (val) {
                if (val == 'detail') {
                  setState(() { _selectedSupplier = supplier; _activeDetailTab = 0; });
                } else if (val == 'edit') {
                  _showEditBox(supplier);
                } else if (val == 'delete') {
                  _showDeleteDialog(supplier);
                }
              },
              itemBuilder: (ctx) => [
                const PopupMenuItem(value: 'detail', child: Row(children: [Icon(Icons.remove_red_eye_outlined), SizedBox(width: 8), Text('Chi tiết')])),
                const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined), SizedBox(width: 8), Text('Chỉnh sửa')])),
                const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline, color: Colors.red), SizedBox(width: 8), Text('Xóa', style: TextStyle(color: Colors.red))])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}