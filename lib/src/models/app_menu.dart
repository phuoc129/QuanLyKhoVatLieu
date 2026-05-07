import 'package:flutter/material.dart';

enum AppMenu {
  dashboard,
  products,
  categories,
  units,
  orders,
  inventory,
  shipping,
  staff,
  reports,
  supplier,
  settings,
  profile,
  notifications,
}

class MenuItemConfig {
  const MenuItemConfig({
    required this.menu,
    required this.label,
    required this.icon,
  });

  final AppMenu menu;
  final String label;
  final IconData icon;
}

const List<MenuItemConfig> sidebarMenuItems = [
  MenuItemConfig(
    menu: AppMenu.dashboard,
    label: 'Dashboard',
    icon: Icons.grid_view_rounded,
  ),
  MenuItemConfig(
    menu: AppMenu.products,
    label: 'Sản phẩm',
    icon: Icons.inventory_2_outlined,
  ),
  MenuItemConfig(
    menu: AppMenu.categories,
    label: 'Danh mục',
    icon: Icons.account_tree_outlined,
  ),
  MenuItemConfig(
    menu: AppMenu.units,
    label: 'Đơn vị',
    icon: Icons.straighten_rounded,
  ),
  MenuItemConfig(
    menu: AppMenu.orders,
    label: 'Đơn hàng',
    icon: Icons.shopping_cart_outlined,
  ),
  MenuItemConfig(
    menu: AppMenu.inventory,
    label: 'Kho hàng',
    icon: Icons.warehouse_outlined,
  ),
  MenuItemConfig(
    menu: AppMenu.shipping,
    label: 'Vận chuyển',
    icon: Icons.local_shipping_outlined,
  ),
  MenuItemConfig(
    menu: AppMenu.staff,
    label: 'Nhân viên',
    icon: Icons.groups_outlined,
  ),
  MenuItemConfig(
    menu: AppMenu.reports,
    label: 'Báo cáo',
    icon: Icons.bar_chart_rounded,
  ),
  MenuItemConfig(
    menu: AppMenu.settings,
    label: 'Cài đặt',
    icon: Icons.settings_outlined,
  ),
  MenuItemConfig(
    menu: AppMenu.supplier,
    label: 'Nhà cung cấp',
    icon: Icons.people_outline,
  ),
];
