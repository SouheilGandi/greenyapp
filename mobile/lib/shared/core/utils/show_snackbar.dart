import 'package:flutter/material.dart';
import 'package:greenyapp/main.dart' show messengerKey;
import 'package:greenyapp/apps/mobile_user/routes/app_router.dart'; // has navigatorKey

/// Floating toast that always appears above dialogs / sheets.
void showSnack(String message) {
  final overlay = _findRootOverlay();
  if (overlay == null) return; // app hasn’t built yet

  // Remove any existing toast
  _ToastEntry.current?.remove();

  final entry = OverlayEntry(builder: (_) => _ToastEntry(message: message));

  _ToastEntry.current = entry;
  overlay.insert(entry);

  Future.delayed(const Duration(seconds: 3)).then((_) {
    entry.remove();
    if (identical(_ToastEntry.current, entry)) _ToastEntry.current = null;
  });
}

/// Locate the root overlay via navigatorKey, fallback to messenger.
OverlayState? _findRootOverlay() {
  final navOverlay = AppRouter.navigatorKey.currentState?.overlay;
  if (navOverlay != null) return navOverlay;

  final ctx = messengerKey.currentContext;
  return ctx == null ? null : Overlay.of(ctx, rootOverlay: true);
}

/// Internal widget that renders the toast.
class _ToastEntry extends StatelessWidget {
  const _ToastEntry({required this.message});

  final String message;
  static OverlayEntry? current;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Positioned(
      bottom: media.padding.bottom + 24,
      left: 16,
      right: 16,
      child: Material(
        elevation: 6,
        color: Colors.grey[900]!.withValues(alpha: .95),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(message, style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}
