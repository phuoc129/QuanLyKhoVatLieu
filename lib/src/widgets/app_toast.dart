import 'dart:async';

import 'package:flutter/material.dart';

import '../core/app_colors.dart';

enum AppToastType { success, error, info, warning }

class AppToast {
  static final ValueNotifier<List<_ToastMessage>> _messages =
      ValueNotifier<List<_ToastMessage>>(<_ToastMessage>[]);
  static OverlayState? _overlayState;
  static OverlayEntry? _overlayEntry;
  static int _messageSeed = 0;
  static final Map<int, Timer> _timers = <int, Timer>{};

  static void show(
    BuildContext context, {
    required String message,
    AppToastType type = AppToastType.info,
    Duration duration = const Duration(seconds: 4),
  }) {
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      return;
    }

    _overlayState = overlay;
    _ensureOverlay();

    final id = ++_messageSeed;
    _messages.value = List<_ToastMessage>.of(_messages.value)
      ..add(_ToastMessage(id: id, message: message, type: type));

    _timers[id]?.cancel();
    _timers[id] = Timer(duration, () => _remove(id));
  }

  static void _ensureOverlay() {
    if (_overlayEntry != null || _overlayState == null) {
      return;
    }

    _overlayEntry = OverlayEntry(
      builder: (context) {
        final media = MediaQuery.maybeOf(context);
        final screenWidth = media?.size.width ?? 1200;
        final compact = screenWidth < 640;

        return Positioned(
          right: 16,
          left: compact ? 16 : null,
          bottom: (media?.padding.bottom ?? 0) + 16,
          child: ValueListenableBuilder<List<_ToastMessage>>(
            valueListenable: _messages,
            builder: (context, messages, _) {
              if (messages.isEmpty) {
                return const SizedBox.shrink();
              }

              return IgnorePointer(
                ignoring: true,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: compact ? double.infinity : 360,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      for (final toast in messages)
                        Padding(
                          key: ValueKey<int>(toast.id),
                          padding: const EdgeInsets.only(top: 8),
                          child: _ToastCard(
                            message: toast.message,
                            type: toast.type,
                            compact: compact,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );

    _overlayState!.insert(_overlayEntry!);
  }

  static void _remove(int id) {
    _timers[id]?.cancel();
    _timers.remove(id);

    _messages.value = List<_ToastMessage>.of(_messages.value)
      ..removeWhere((item) => item.id == id);

    if (_messages.value.isEmpty) {
      _removeOverlay();
    }
  }

  static void _removeOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry!.remove();
      _overlayEntry = null;
    }
  }

  static void success(BuildContext context, String message) {
    show(context, message: message, type: AppToastType.success);
  }

  static void error(BuildContext context, String message) {
    show(context, message: message, type: AppToastType.error);
  }

  static void info(BuildContext context, String message) {
    show(context, message: message, type: AppToastType.info);
  }

  static void warning(BuildContext context, String message) {
    show(context, message: message, type: AppToastType.warning);
  }

  static void dismiss() {
    for (final timer in _timers.values) {
      timer.cancel();
    }
    _timers.clear();
    _messages.value = <_ToastMessage>[];
    _removeOverlay();
  }
}

class _ToastMessage {
  const _ToastMessage({
    required this.id,
    required this.message,
    required this.type,
  });

  final int id;
  final String message;
  final AppToastType type;
}

class _ToastCard extends StatelessWidget {
  const _ToastCard({
    required this.message,
    required this.type,
    required this.compact,
  });

  final String message;
  final AppToastType type;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (icon, accentColor) = switch (type) {
      AppToastType.success => (Icons.check_circle_rounded, AppColors.success),
      AppToastType.error => (Icons.error_rounded, AppColors.destructive),
      AppToastType.warning => (Icons.warning_rounded, AppColors.warning),
      AppToastType.info => (Icons.info_rounded, AppColors.primary),
    };

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset((1 - value) * 18, 0),
            child: child,
          ),
        );
      },
      child: Material(
        color: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: compact ? double.infinity : 360,
            minWidth: compact ? 0 : 320,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.55)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 18,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: accentColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.foreground,
                    fontSize: 14,
                    height: 1.35,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
