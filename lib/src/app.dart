import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'models/app_menu.dart';
import 'pages/categories_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/inventory_page.dart';
import 'pages/login_page.dart';
import 'pages/notifications_page.dart';
import 'pages/orders_page.dart';
import 'pages/products_page.dart';
import 'pages/profile_page.dart';
import 'pages/reports_page.dart';
import 'pages/settings_page.dart';
import 'pages/shipping_page.dart';
import 'pages/supplier_page.dart';
import 'pages/staff_page.dart';
import 'pages/units_page.dart';
import 'services/warehouse_api.dart';
import 'widgets/app_shell.dart';

class WarehouseApp extends StatefulWidget {
  const WarehouseApp({super.key});

  @override
  State<WarehouseApp> createState() => _WarehouseAppState();
}

class _WarehouseAppState extends State<WarehouseApp> {
  final WarehouseApi api = WarehouseApi();

  bool isLoggedIn = true;
  AppMenu currentMenu = AppMenu.dashboard;

  String userName = 'Admin User';
  String userRole = 'Quản trị viên';
  String userEmail = 'admin@example.com';
  String userPhone = '0901234567';
  String userAddress = '123 Đường ABC, Quận 1, TP.HCM';

  int unreadNotifications = 2;

  @override
  void initState() {
    super.initState();
    api.ensureLocalAccountSeeded();
    if (isLoggedIn) {
      _loadSessionData();
    }
  }

  Future<void> _loadSessionData() async {
    final profile = await api.fetchProfile();
    final notifications = await api.fetchNotifications();

    if (!mounted) {
      return;
    }

    setState(() {
      _applyProfile(profile);
      unreadNotifications = notifications
          .where((item) => !api.toBool(item['read']))
          .length;
    });
  }

  void _applyProfile(Map<String, dynamic> profile) {
    userName = api.toStr(profile['name'], defaultValue: userName);
    userRole = api.toStr(profile['role'], defaultValue: userRole);
    userEmail = api.toStr(profile['email'], defaultValue: userEmail);
    userPhone = api.toStr(profile['phone'], defaultValue: userPhone);
    userAddress = api.toStr(profile['address'], defaultValue: userAddress);
  }

  Future<bool> _handleLogin(String username, String password) async {
    final success = await api.login(username, password);
    if (!success) {
      return false;
    }

    final profile = await api.fetchProfile();
    final notifications = await api.fetchNotifications();

    if (!mounted) {
      return true;
    }

    setState(() {
      isLoggedIn = true;
      currentMenu = AppMenu.dashboard;
      _applyProfile(profile);
      unreadNotifications = notifications
          .where((item) => !api.toBool(item['read']))
          .length;
    });

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản lý kho vật liệu',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: isLoggedIn
          ? AppShell(
              currentMenu: currentMenu,
              onMenuChanged: (menu) => setState(() => currentMenu = menu),
              onLogout: () => setState(() {
                isLoggedIn = false;
                currentMenu = AppMenu.dashboard;
              }),
              page: _buildPage(),
              userName: userName,
              userRole: userRole,
              unreadNotifications: unreadNotifications,
              onOpenNotifications: () =>
                  setState(() => currentMenu = AppMenu.notifications),
              onOpenProfile: () =>
                  setState(() => currentMenu = AppMenu.profile),
            )
          : LoginPage(onLogin: _handleLogin),
    );
  }

  Widget _buildPage() {
    return switch (currentMenu) {
      AppMenu.dashboard => DashboardPage(api: api),
      AppMenu.products => ProductsPage(api: api),
      AppMenu.categories => CategoriesPage(api: api),
      AppMenu.units => UnitsPage(api: api),
      AppMenu.orders => OrdersPage(api: api),
      AppMenu.inventory => InventoryPage(api: api),
      AppMenu.shipping => ShippingPage(api: api),
      AppMenu.staff => StaffPage(api: api),
      AppMenu.reports => ReportsPage(api: api),
      AppMenu.supplier => SupplierPage(api: api),
      AppMenu.settings => SettingsPage(
        api: api,
        onProfileUpdated: (name, email, phone) {
          setState(() {
            userName = name;
            userEmail = email;
            userPhone = phone;
          });
        },
      ),
      AppMenu.profile => ProfilePage(
        api: api,
        name: userName,
        role: userRole,
        email: userEmail,
        phone: userPhone,
        address: userAddress,
        onProfileSaved: (data) {
          setState(() {
            userName = data.name;
            userRole = data.role;
            userEmail = data.email;
            userPhone = data.phone;
            userAddress = data.address;
          });
        },
      ),
      AppMenu.notifications => NotificationsPage(
        api: api,
        onUnreadChanged: (value) => setState(() => unreadNotifications = value),
      ),
      _ => const Center(child: Text('Trang này đang phát triển')),
    };
  }
}
