import 'package:flutter/material.dart';
import 'auth_state.dart';
import 'kost_state.dart';

/// InheritedWidget ringan (tanpa package tambahan) untuk menyediakan AuthState, KostState,
/// serta kontrol toggle Mode Aplikasi vs Layar Lebar.
class AppScope extends InheritedWidget {
  final AuthState auth;
  final KostState kost;
  final bool mobileFrameMode;
  final VoidCallback? onToggleFrameMode;

  const AppScope({
    super.key,
    required this.auth,
    required this.kost,
    this.mobileFrameMode = true,
    this.onToggleFrameMode,
    required super.child,
  });

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope tidak ditemukan di widget tree.');
    return scope!;
  }

  static AuthState authOf(BuildContext context) => of(context).auth;
  static KostState kostOf(BuildContext context) => of(context).kost;

  @override
  bool updateShouldNotify(covariant AppScope oldWidget) =>
      auth != oldWidget.auth ||
      kost != oldWidget.kost ||
      mobileFrameMode != oldWidget.mobileFrameMode;
}
