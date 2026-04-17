import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/app_menu.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.currentMenu,
    required this.onMenuChanged,
    required this.onLogout,
    required this.page,
    required this.userName,
    required this.userRole,
    required this.unreadNotifications,
    required this.onOpenNotifications,
    this.onOpenProfile,
  });

  final AppMenu currentMenu;
  final ValueChanged<AppMenu> onMenuChanged;
  final VoidCallback onLogout;
  final Widget page;
  final String userName;
  final String userRole;
  final int unreadNotifications;
  final VoidCallback onOpenNotifications;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 1000) {
          return _MobileShell(
            currentMenu: currentMenu,
            onMenuChanged: onMenuChanged,
            onLogout: onLogout,
            page: page,
            userName: userName,
            userRole: userRole,
            unreadNotifications: unreadNotifications,
            onOpenNotifications: onOpenNotifications,
            onOpenProfile: onOpenProfile,
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Row(
            children: [
              SizedBox(
                width: 240,
                child: _Sidebar(
                  currentMenu: currentMenu,
                  onMenuChanged: onMenuChanged,
                  onLogout: onLogout,
                  userName: userName,
                  userRole: userRole,
                  onOpenProfile: onOpenProfile,
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    _TopHeader(
                      unreadNotifications: unreadNotifications,
                      onOpenNotifications: onOpenNotifications,
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: page,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MobileShell extends StatelessWidget {
  const _MobileShell({
    required this.currentMenu,
    required this.onMenuChanged,
    required this.onLogout,
    required this.page,
    required this.userName,
    required this.userRole,
    required this.unreadNotifications,
    required this.onOpenNotifications,
    this.onOpenProfile,
  });

  final AppMenu currentMenu;
  final ValueChanged<AppMenu> onMenuChanged;
  final VoidCallback onLogout;
  final Widget page;
  final String userName;
  final String userRole;
  final int unreadNotifications;
  final VoidCallback onOpenNotifications;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        leading: Builder(
          builder: (context) {
            return IconButton(
              onPressed: () => Scaffold.of(context).openDrawer(),
              icon: const Icon(Icons.menu_rounded),
            );
          },
        ),
        title: const Text('Quản lý kho'),
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: onOpenNotifications,
                icon: const Icon(Icons.notifications_none_rounded),
              ),
              if (unreadNotifications > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.destructive,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      unreadNotifications > 9 ? '9+' : '$unreadNotifications',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.destructiveForeground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 6),
        ],
      ),
      drawer: Drawer(
        width: 280,
        child: _Sidebar(
          currentMenu: currentMenu,
          onMenuChanged: (value) {
            onMenuChanged(value);
            Navigator.pop(context);
          },
          onLogout: onLogout,
          userName: userName,
          userRole: userRole,
          onOpenProfile: () {
            onOpenProfile?.call();
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: page,
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.currentMenu,
    required this.onMenuChanged,
    required this.onLogout,
    required this.userName,
    required this.userRole,
    this.onOpenProfile,
  });

  final AppMenu currentMenu;
  final ValueChanged<AppMenu> onMenuChanged;
  final VoidCallback onLogout;
  final String userName;
  final String userRole;
  final VoidCallback? onOpenProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(right: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Quản lý kho',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  'Vật liệu xây dựng',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              itemCount: sidebarMenuItems.length,
              itemBuilder: (context, index) {
                final item = sidebarMenuItems[index];
                final isActive = item.menu == currentMenu;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => onMenuChanged(item.menu),
                    child: Container(
                      height: 40,
                      decoration: BoxDecoration(
                        color: isActive
                            ? AppColors.primary
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Icon(
                            item.icon,
                            size: 20,
                            color: isActive
                                ? AppColors.primaryForeground
                                : AppColors.foreground,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            item.label,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: isActive
                                      ? AppColors.primaryForeground
                                      : AppColors.foreground,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
            child: Column(
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: onOpenProfile,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            userName.trim().isNotEmpty
                                ? userName.trim().substring(0, 1).toUpperCase()
                                : 'A',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                                  color: AppColors.primaryForeground,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                userName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                userRole,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: onLogout,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.mutedForeground,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                    ),
                    child: const Text('Đăng xuất'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopHeader extends StatelessWidget {
  const _TopHeader({
    required this.unreadNotifications,
    required this.onOpenNotifications,
  });

  final int unreadNotifications;
  final VoidCallback onOpenNotifications;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                onPressed: onOpenNotifications,
                icon: const Icon(Icons.notifications_none_rounded, size: 22),
              ),
              if (unreadNotifications > 0)
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    width: 18,
                    height: 18,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.destructive,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      unreadNotifications > 9 ? '9+' : '$unreadNotifications',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.destructiveForeground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
