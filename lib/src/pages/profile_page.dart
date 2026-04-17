import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../services/warehouse_api.dart';
import '../widgets/app_toast.dart';
import '../widgets/app_panel.dart';
import '../widgets/page_header.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.api,
    required this.name,
    required this.role,
    required this.email,
    required this.phone,
    required this.address,
    required this.onProfileSaved,
  });

  final WarehouseApi api;
  final String name;
  final String role;
  final String email;
  final String phone;
  final String address;
  final ValueChanged<ProfileData> onProfileSaved;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameCtrl;
  late final TextEditingController emailCtrl;
  late final TextEditingController phoneCtrl;
  late final TextEditingController addressCtrl;
  late ProfileData savedProfile;
  late String roleValue;

  bool isLoading = false;
  bool isEditing = false;
  bool isSaving = false;
  int processedOrders = 156;
  int createdProducts = 42;
  int workingDays = 103;

  @override
  void initState() {
    super.initState();
    nameCtrl = TextEditingController(text: widget.name);
    emailCtrl = TextEditingController(text: widget.email);
    phoneCtrl = TextEditingController(text: widget.phone);
    addressCtrl = TextEditingController(text: widget.address);
    savedProfile = _profileFromWidget();
    roleValue = widget.role;

    _loadProfileFromApi();
  }

  @override
  void didUpdateWidget(covariant ProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.name != widget.name ||
        oldWidget.email != widget.email ||
        oldWidget.phone != widget.phone ||
        oldWidget.address != widget.address ||
        oldWidget.role != widget.role) {
      savedProfile = _profileFromWidget();
      if (!isEditing) {
        _applyProfile(savedProfile);
      }
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    addressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firstLetter = nameCtrl.text.trim().isNotEmpty
        ? nameCtrl.text.trim().substring(0, 1).toUpperCase()
        : 'A';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const PageHeader(
          title: 'Thông tin cá nhân',
          subtitle: 'Quản lý thông tin tài khoản của bạn',
        ),
        const SizedBox(height: 16),
        AppPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.infoSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      firstLetter,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nameCtrl.text,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        roleValue,
                        style: const TextStyle(
                          color: AppColors.mutedForeground,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: const [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 14,
                            color: AppColors.mutedForeground,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Tham gia từ: 01/01/2024',
                            style: TextStyle(
                              color: AppColors.mutedForeground,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (isLoading) ...[
                const LinearProgressIndicator(minHeight: 2),
                const SizedBox(height: 12),
              ],
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _field(
                        'Họ và tên',
                        nameCtrl,
                        Icons.person_outline_rounded,
                        validator: _validateName,
                      ),
                      const SizedBox(height: 10),
                      _field(
                        'Email',
                        emailCtrl,
                        Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        validator: _validateEmail,
                      ),
                      const SizedBox(height: 10),
                      _field(
                        'Số điện thoại',
                        phoneCtrl,
                        Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                        validator: _validatePhone,
                      ),
                      const SizedBox(height: 10),
                      _field(
                        'Địa chỉ',
                        addressCtrl,
                        Icons.location_on_outlined,
                        validator: _validateAddress,
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        enabled: false,
                        decoration: InputDecoration(
                          labelText: 'Chức vụ',
                          hintText: roleValue,
                          filled: true,
                          fillColor: const Color(0xFFF1F2F4),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            if (!isEditing)
                              ElevatedButton.icon(
                                onPressed: isLoading ? null : _enableEditing,
                                icon: const Icon(Icons.edit_outlined, size: 18),
                                label: const Text('Chỉnh sửa'),
                              ),
                            if (isEditing)
                              OutlinedButton(
                                onPressed: isSaving ? null : _discardChanges,
                                child: const Text('Hủy'),
                              ),
                            if (isEditing)
                              ElevatedButton(
                                onPressed: isSaving || !_hasProfileChanges
                                    ? null
                                    : _saveProfile,
                                child: Text(
                                  isSaving ? 'Đang lưu...' : 'Lưu thay đổi',
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        AppPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Thống kê hoạt động',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _metricCard(
                      'Đơn hàng xử lý',
                      '$processedOrders',
                      AppColors.infoSoft,
                      AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _metricCard(
                      'Sản phẩm thêm mới',
                      '$createdProducts',
                      const Color(0xFFEAF8EC),
                      AppColors.success,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _metricCard(
                      'Thời gian làm việc',
                      '$workingDays ngày',
                      const Color(0xFFFFF1E5),
                      AppColors.warning,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    IconData icon, {
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      enabled: isEditing,
      keyboardType: keyboardType,
      validator: validator,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 18),
      ),
    );
  }

  ProfileData _profileFromWidget() {
    return ProfileData(
      name: widget.name,
      role: widget.role,
      email: widget.email,
      phone: widget.phone,
      address: widget.address,
    );
  }

  ProfileData _currentProfile() {
    return ProfileData(
      name: nameCtrl.text.trim(),
      role: roleValue,
      email: emailCtrl.text.trim(),
      phone: phoneCtrl.text.trim(),
      address: addressCtrl.text.trim(),
    );
  }

  bool get _hasProfileChanges {
    final current = _currentProfile();
    return current.name != savedProfile.name ||
        current.email != savedProfile.email ||
        current.phone != savedProfile.phone ||
        current.address != savedProfile.address ||
        current.role != savedProfile.role;
  }

  void _applyProfile(ProfileData value) {
    nameCtrl.text = value.name;
    emailCtrl.text = value.email;
    phoneCtrl.text = value.phone;
    addressCtrl.text = value.address;
    roleValue = value.role;
  }

  void _enableEditing() {
    setState(() => isEditing = true);
  }

  void _discardChanges() {
    setState(() {
      _applyProfile(savedProfile);
      isEditing = false;
    });
  }

  String? _validateName(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Vui lòng nhập họ và tên';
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

  String? _validateAddress(String? value) {
    if ((value ?? '').trim().isEmpty) {
      return 'Vui lòng nhập địa chỉ';
    }
    return null;
  }

  Future<void> _loadProfileFromApi() async {
    setState(() => isLoading = true);

    final profile = await widget.api.fetchProfile();
    final stats = await widget.api.fetchProfileStats();

    if (!mounted) {
      return;
    }

    final incoming = ProfileData(
      name: widget.api.toStr(profile['name'], defaultValue: savedProfile.name),
      role: widget.api.toStr(profile['role'], defaultValue: savedProfile.role),
      email: widget.api.toStr(
        profile['email'],
        defaultValue: savedProfile.email,
      ),
      phone: widget.api.toStr(
        profile['phone'],
        defaultValue: savedProfile.phone,
      ),
      address: widget.api.toStr(
        profile['address'],
        defaultValue: savedProfile.address,
      ),
    );

    setState(() {
      isLoading = false;
      savedProfile = incoming;
      if (!isEditing) {
        _applyProfile(savedProfile);
      }

      processedOrders = widget.api.toInt(
        stats['processedOrders'],
        defaultValue: processedOrders,
      );
      createdProducts = widget.api.toInt(
        stats['createdProducts'],
        defaultValue: createdProducts,
      );
      workingDays = widget.api.toInt(
        stats['workingDays'],
        defaultValue: workingDays,
      );
    });
  }

  Future<void> _saveProfile() async {
    if (!isEditing) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final payload = <String, dynamic>{
      'name': nameCtrl.text.trim(),
      'role': roleValue,
      'email': emailCtrl.text.trim(),
      'phone': phoneCtrl.text.trim(),
      'address': addressCtrl.text.trim(),
    };

    setState(() => isSaving = true);
    final ok = await widget.api.updateProfile(payload);

    if (!mounted) {
      return;
    }

    setState(() => isSaving = false);

    if (!ok) {
      AppToast.error(context, 'Không thể lưu thông tin. Vui lòng thử lại.');
      return;
    }

    final updatedProfile = ProfileData(
      name: payload['name'] as String,
      role: payload['role'] as String,
      email: payload['email'] as String,
      phone: payload['phone'] as String,
      address: payload['address'] as String,
    );

    setState(() {
      savedProfile = updatedProfile;
      isEditing = false;
    });

    widget.onProfileSaved(updatedProfile);

    AppToast.success(context, 'Cập nhật thông tin thành công!');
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
              fontSize: 32,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileData {
  const ProfileData({
    required this.name,
    required this.role,
    required this.email,
    required this.phone,
    required this.address,
  });

  final String name;
  final String role;
  final String email;
  final String phone;
  final String address;
}
