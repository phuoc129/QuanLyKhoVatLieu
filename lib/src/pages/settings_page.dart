import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_toast.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.api, this.onProfileUpdated});

  final WarehouseApi api;
  final void Function(String name, String email, String phone)?
  onProfileUpdated;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _profileFormKey = GlobalKey<FormState>();
  final _securityFormKey = GlobalKey<FormState>();
  final _systemFormKey = GlobalKey<FormState>();

  late final TextEditingController fullNameCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController phoneCtrl;
  late final TextEditingController currentPasswordCtrl;
  late final TextEditingController newPasswordCtrl;
  late final TextEditingController confirmPasswordCtrl;
  late final TextEditingController shopNameCtrl;
  late final TextEditingController addressCtrl;
  late final TextEditingController timezoneCtrl;

  bool orderNotification = true;
  bool stockNotification = true;
  bool inOutNotification = false;
  int activeTabIndex = 0;
  bool isLoading = false;
  int? savingTabIndex;

  bool hideCurrentPassword = true;
  bool hideNewPassword = true;
  bool hideConfirmPassword = true;

  late String savedFullName;
  late String savedEmail;
  late String savedPhone;
  late bool savedOrderNotification;
  late bool savedStockNotification;
  late bool savedInOutNotification;
  late String savedShopName;
  late String savedAddress;
  late String savedTimezone;

  static const List<String> _tabTitles = [
    'Thông tin cá nhân',
    'Thông báo',
    'Bảo mật',
    'Hệ thống',
  ];

  static const bool _defaultOrderNotification = true;
  static const bool _defaultStockNotification = true;
  static const bool _defaultInOutNotification = false;

  @override
  void initState() {
    super.initState();
    fullNameCtrl = TextEditingController(text: 'Admin User');
    emailCtrl = TextEditingController(text: 'admin@example.com');
    phoneCtrl = TextEditingController(text: '0901234567');
    currentPasswordCtrl = TextEditingController();
    newPasswordCtrl = TextEditingController();
    confirmPasswordCtrl = TextEditingController();
    shopNameCtrl = TextEditingController(text: 'Quản lý kho vật liệu xây dựng');
    addressCtrl = TextEditingController(text: '123 Đường ABC, Quận 1, TP.HCM');
    timezoneCtrl = TextEditingController(text: 'Asia/Ho_Chi_Minh');

    _captureCurrentAsSaved();

    _loadSettings();
  }

  @override
  void dispose() {
    fullNameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    currentPasswordCtrl.dispose();
    newPasswordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    shopNameCtrl.dispose();
    addressCtrl.dispose();
    timezoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    setState(() => isLoading = true);

    final settings = await widget.api.fetchSettings();
    if (!mounted) {
      return;
    }

    if (settings.isEmpty) {
      setState(() => isLoading = false);
      return;
    }

    final profile = settings['profile'] is Map
        ? (settings['profile'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};
    final notification = settings['notifications'] is Map
        ? (settings['notifications'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};
    final system = settings['system'] is Map
        ? (settings['system'] as Map).cast<String, dynamic>()
        : <String, dynamic>{};

    setState(() {
      fullNameCtrl.text = widget.api.toStr(
        profile['name'],
        defaultValue: fullNameCtrl.text,
      );
      emailCtrl.text = widget.api.toStr(
        profile['email'],
        defaultValue: emailCtrl.text,
      );
      phoneCtrl.text = widget.api.toStr(
        profile['phone'],
        defaultValue: phoneCtrl.text,
      );

      orderNotification = widget.api.toBool(
        notification['order'],
        defaultValue: orderNotification,
      );
      stockNotification = widget.api.toBool(
        notification['stock'],
        defaultValue: stockNotification,
      );
      inOutNotification = widget.api.toBool(
        notification['inout'],
        defaultValue: inOutNotification,
      );

      shopNameCtrl.text = widget.api.toStr(
        system['shopName'],
        defaultValue: shopNameCtrl.text,
      );
      addressCtrl.text = widget.api.toStr(
        system['address'],
        defaultValue: addressCtrl.text,
      );
      timezoneCtrl.text = widget.api.toStr(
        system['timezone'],
        defaultValue: timezoneCtrl.text,
      );

      _captureCurrentAsSaved();
      isLoading = false;
    });
  }

  Future<void> _saveProfileSettings() async {
    if (!(_profileFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final ok = await _saveSettings(
      <String, dynamic>{
        'profile': <String, dynamic>{
          'name': fullNameCtrl.text.trim(),
          'email': emailCtrl.text.trim(),
          'phone': phoneCtrl.text.trim(),
        },
      },
      tabIndex: 0,
      successMessage: 'Lưu thông tin cá nhân thành công!',
    );

    if (!ok || !mounted) {
      return;
    }

    setState(_captureCurrentAsSaved);
    widget.onProfileUpdated?.call(
      fullNameCtrl.text.trim(),
      emailCtrl.text.trim(),
      phoneCtrl.text.trim(),
    );
  }

  Future<void> _saveNotificationSettings() async {
    final ok = await _saveSettings(
      <String, dynamic>{
        'notifications': <String, dynamic>{
          'order': orderNotification,
          'stock': stockNotification,
          'inout': inOutNotification,
        },
      },
      tabIndex: 1,
      successMessage: 'Lưu cài đặt thông báo thành công!',
    );

    if (!ok || !mounted) {
      return;
    }

    setState(_captureCurrentAsSaved);
  }

  Future<void> _saveSecuritySettings() async {
    if (!(_securityFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final ok = await _saveSettings(
      <String, dynamic>{
        'security': <String, dynamic>{
          'currentPassword': currentPasswordCtrl.text.trim(),
          'newPassword': newPasswordCtrl.text.trim(),
        },
      },
      tabIndex: 2,
      successMessage: 'Đổi mật khẩu thành công!',
    );

    if (!ok || !mounted) {
      return;
    }

    currentPasswordCtrl.clear();
    newPasswordCtrl.clear();
    confirmPasswordCtrl.clear();
  }

  Future<void> _saveSystemSettings() async {
    if (!(_systemFormKey.currentState?.validate() ?? false)) {
      return;
    }

    final ok = await _saveSettings(
      <String, dynamic>{
        'system': <String, dynamic>{
          'shopName': shopNameCtrl.text.trim(),
          'address': addressCtrl.text.trim(),
          'timezone': timezoneCtrl.text.trim(),
        },
      },
      tabIndex: 3,
      successMessage: 'Lưu cài đặt hệ thống thành công!',
    );

    if (!ok || !mounted) {
      return;
    }

    setState(_captureCurrentAsSaved);
  }

  Future<bool> _saveSettings(
    Map<String, dynamic> payload, {
    required int tabIndex,
    required String successMessage,
  }) async {
    setState(() => savingTabIndex = tabIndex);
    final ok = await widget.api.updateSettings(payload);
    if (!mounted) {
      return false;
    }

    setState(() => savingTabIndex = null);

    if (!ok) {
      AppToast.error(context, 'Không thể lưu cài đặt. Vui lòng thử lại.');
      return false;
    }

    AppToast.success(context, successMessage);
    return true;
  }

  bool get _isProfileDirty {
    return fullNameCtrl.text.trim() != savedFullName ||
        emailCtrl.text.trim() != savedEmail ||
        phoneCtrl.text.trim() != savedPhone;
  }

  bool get _isNotificationDirty {
    return orderNotification != savedOrderNotification ||
        stockNotification != savedStockNotification ||
        inOutNotification != savedInOutNotification;
  }

  bool get _isSystemDirty {
    return shopNameCtrl.text.trim() != savedShopName ||
        addressCtrl.text.trim() != savedAddress ||
        timezoneCtrl.text.trim() != savedTimezone;
  }

  void _captureCurrentAsSaved() {
    savedFullName = fullNameCtrl.text.trim();
    savedEmail = emailCtrl.text.trim();
    savedPhone = phoneCtrl.text.trim();
    savedOrderNotification = orderNotification;
    savedStockNotification = stockNotification;
    savedInOutNotification = inOutNotification;
    savedShopName = shopNameCtrl.text.trim();
    savedAddress = addressCtrl.text.trim();
    savedTimezone = timezoneCtrl.text.trim();
  }

  void _restoreProfile() {
    setState(() {
      fullNameCtrl.text = savedFullName;
      emailCtrl.text = savedEmail;
      phoneCtrl.text = savedPhone;
    });
  }

  void _restoreNotifications() {
    setState(() {
      orderNotification = savedOrderNotification;
      stockNotification = savedStockNotification;
      inOutNotification = savedInOutNotification;
    });
  }

  void _restoreSystem() {
    setState(() {
      shopNameCtrl.text = savedShopName;
      addressCtrl.text = savedAddress;
      timezoneCtrl.text = savedTimezone;
    });
  }

  void _applyDefaultNotifications() {
    setState(() {
      orderNotification = _defaultOrderNotification;
      stockNotification = _defaultStockNotification;
      inOutNotification = _defaultInOutNotification;
    });
  }

  String? _validateRequired(String? value, String fieldName) {
    if ((value ?? '').trim().isEmpty) {
      return 'Vui lòng nhập $fieldName';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Vui lòng nhập email';
    }
    final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailPattern.hasMatch(text)) {
      return 'Email không đúng định dạng';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Vui lòng nhập số điện thoại';
    }
    final phonePattern = RegExp(r'^[0-9+\-\s]{9,15}$');
    if (!phonePattern.hasMatch(text)) {
      return 'Số điện thoại không hợp lệ';
    }
    return null;
  }

  String? _validateCurrentPassword(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Vui lòng nhập mật khẩu hiện tại';
    }
    return null;
  }

  String? _validateNewPassword(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return 'Vui lòng nhập mật khẩu mới';
    }
    if (text.length < 6) {
      return 'Mật khẩu mới phải có ít nhất 6 ký tự';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    final confirm = (value ?? '').trim();
    if (confirm.isEmpty) {
      return 'Vui lòng xác nhận mật khẩu mới';
    }
    if (confirm != newPasswordCtrl.text.trim()) {
      return 'Mật khẩu xác nhận không khớp';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeader(
          title: 'Cài đặt hệ thống',
          subtitle: 'Quản lý cấu hình và tùy chọn',
        ),
        const SizedBox(height: 16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: isLoading
              ? const AppPanel(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        ),
                        SizedBox(width: 12),
                        Text('Đang tải cài đặt...'),
                      ],
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F1F4),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (var i = 0; i < _tabTitles.length; i++)
                              _SettingsTabButton(
                                label: _tabTitles[i],
                                isActive: activeTabIndex == i,
                                onTap: savingTabIndex == null
                                    ? () => setState(() => activeTabIndex = i)
                                    : () {},
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      child: KeyedSubtree(
                        key: ValueKey<int>(activeTabIndex),
                        child: _currentTabContent(),
                      ),
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _currentTabContent() {
    return switch (activeTabIndex) {
      0 => _profileTab(),
      1 => _notificationTab(),
      2 => _securityTab(),
      _ => _systemTab(),
    };
  }

  bool _isSavingTab(int tabIndex) => savingTabIndex == tabIndex;

  InputDecoration _fieldDecoration({String? hintText, Widget? suffixIcon}) {
    return InputDecoration(
      hintText: hintText,
      suffixIcon: suffixIcon,
      isDense: true,
      filled: true,
      fillColor: AppColors.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: AppColors.primary.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
    );
  }

  Widget _profileTab() {
    final isSaving = _isSavingTab(0);

    return AppPanel(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _profileFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionTitle('Thông tin cá nhân'),
            const SizedBox(height: 14),
            const _FieldLabel('Họ và tên'),
            const SizedBox(height: 6),
            TextFormField(
              controller: fullNameCtrl,
              validator: (value) => _validateRequired(value, 'họ và tên'),
              onChanged: (_) => setState(() {}),
              decoration: _fieldDecoration(),
            ),
            const SizedBox(height: 12),
            const _FieldLabel('Email'),
            const SizedBox(height: 6),
            TextFormField(
              controller: emailCtrl,
              validator: _validateEmail,
              keyboardType: TextInputType.emailAddress,
              onChanged: (_) => setState(() {}),
              decoration: _fieldDecoration(),
            ),
            const SizedBox(height: 12),
            const _FieldLabel('Số điện thoại'),
            const SizedBox(height: 6),
            TextFormField(
              controller: phoneCtrl,
              validator: _validatePhone,
              keyboardType: TextInputType.phone,
              onChanged: (_) => setState(() {}),
              decoration: _fieldDecoration(),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: isSaving ? null : _restoreProfile,
                  child: const Text('Khôi phục'),
                ),
                ElevatedButton(
                  onPressed: isSaving || !_isProfileDirty
                      ? null
                      : _saveProfileSettings,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(84, 36),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                  ),
                  child: Text(isSaving ? 'Đang lưu...' : 'Lưu thay đổi'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _notificationTab() {
    final isSaving = _isSavingTab(1);

    return AppPanel(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle('Cài đặt thông báo'),
          const SizedBox(height: 8),
          _toggleTile(
            'Đơn hàng mới',
            'Nhận thông báo khi có đơn hàng mới',
            orderNotification,
            (value) {
              if (isSaving) {
                return;
              }
              setState(() => orderNotification = value);
            },
          ),
          _toggleTile(
            'Sản phẩm sắp hết',
            'Cảnh báo khi sản phẩm sắp hết hàng',
            stockNotification,
            (value) {
              if (isSaving) {
                return;
              }
              setState(() => stockNotification = value);
            },
          ),
          _toggleTile(
            'Nhập xuất kho',
            'Thông báo phiếu nhập xuất mới',
            inOutNotification,
            (value) {
              if (isSaving) {
                return;
              }
              setState(() => inOutNotification = value);
            },
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              OutlinedButton(
                onPressed: isSaving ? null : _restoreNotifications,
                child: const Text('Khôi phục'),
              ),
              OutlinedButton(
                onPressed: isSaving ? null : _applyDefaultNotifications,
                child: const Text('Mặc định'),
              ),
              ElevatedButton(
                onPressed: isSaving || !_isNotificationDirty
                    ? null
                    : _saveNotificationSettings,
                child: Text(isSaving ? 'Đang lưu...' : 'Lưu cài đặt thông báo'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _securityTab() {
    final isSaving = _isSavingTab(2);

    return AppPanel(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _securityFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionTitle('Bảo mật'),
            const SizedBox(height: 14),
            const _FieldLabel('Mật khẩu hiện tại'),
            const SizedBox(height: 6),
            TextFormField(
              controller: currentPasswordCtrl,
              obscureText: hideCurrentPassword,
              validator: _validateCurrentPassword,
              decoration: _fieldDecoration(
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() => hideCurrentPassword = !hideCurrentPassword);
                  },
                  icon: Icon(
                    hideCurrentPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const _FieldLabel('Mật khẩu mới'),
            const SizedBox(height: 6),
            TextFormField(
              controller: newPasswordCtrl,
              obscureText: hideNewPassword,
              validator: _validateNewPassword,
              decoration: _fieldDecoration(
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() => hideNewPassword = !hideNewPassword);
                  },
                  icon: Icon(
                    hideNewPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            const _FieldLabel('Xác nhận mật khẩu mới'),
            const SizedBox(height: 6),
            TextFormField(
              controller: confirmPasswordCtrl,
              obscureText: hideConfirmPassword,
              validator: _validateConfirmPassword,
              decoration: _fieldDecoration(
                suffixIcon: IconButton(
                  onPressed: () {
                    setState(() => hideConfirmPassword = !hideConfirmPassword);
                  },
                  icon: Icon(
                    hideConfirmPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: isSaving ? null : _saveSecuritySettings,
              child: Text(isSaving ? 'Đang lưu...' : 'Đổi mật khẩu'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _systemTab() {
    final isSaving = _isSavingTab(3);

    return AppPanel(
      padding: const EdgeInsets.all(18),
      child: Form(
        key: _systemFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionTitle('Cài đặt hệ thống'),
            const SizedBox(height: 14),
            const _FieldLabel('Tên cửa hàng'),
            const SizedBox(height: 6),
            TextFormField(
              controller: shopNameCtrl,
              validator: (value) => _validateRequired(value, 'tên cửa hàng'),
              onChanged: (_) => setState(() {}),
              decoration: _fieldDecoration(),
            ),
            const SizedBox(height: 12),
            const _FieldLabel('Địa chỉ'),
            const SizedBox(height: 6),
            TextFormField(
              controller: addressCtrl,
              validator: (value) => _validateRequired(value, 'địa chỉ'),
              onChanged: (_) => setState(() {}),
              decoration: _fieldDecoration(),
            ),
            const SizedBox(height: 12),
            const _FieldLabel('Múi giờ'),
            const SizedBox(height: 6),
            TextFormField(
              controller: timezoneCtrl,
              validator: (value) => _validateRequired(value, 'múi giờ'),
              onChanged: (_) => setState(() {}),
              decoration: _fieldDecoration(),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  onPressed: isSaving ? null : _restoreSystem,
                  child: const Text('Khôi phục'),
                ),
                ElevatedButton(
                  onPressed: isSaving || !_isSystemDirty
                      ? null
                      : _saveSystemSettings,
                  child: Text(isSaving ? 'Đang lưu...' : 'Lưu cài đặt'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggleTile(
    String title,
    String subtitle,
    bool enabled,
    ValueChanged<bool> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AppColors.mutedForeground,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: enabled,
            onChanged: savingTabIndex == null ? onChanged : null,
          ),
        ],
      ),
    );
  }
}

class _SettingsTabButton extends StatelessWidget {
  const _SettingsTabButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isActive ? AppColors.card : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: isActive
                ? Border.all(color: AppColors.border)
                : Border.all(color: Colors.transparent),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: AppColors.foreground,
              fontSize: 13,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return Text(
      value,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}
