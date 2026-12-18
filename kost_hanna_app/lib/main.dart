import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'pages/shell.dart';
import 'state/app_scope.dart';
import 'state/auth_state.dart';
import 'state/kost_state.dart';
import 'utils/session_storage.dart';
import 'widgets/hanna_logo.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SessionStorage.init();
  runApp(const HannaKostApp());
}

class HannaKostApp extends StatefulWidget {
  const HannaKostApp({super.key});

  @override
  State<HannaKostApp> createState() => _HannaKostAppState();
}

class _HannaKostAppState extends State<HannaKostApp> {
  // Default: Tampilan Frame Mobile-App Terpusat di layar Web/Laptop
  bool _mobileFrameMode = true;
  late final AuthState _authState;
  late final KostState _kostState;

  @override
  void initState() {
    super.initState();
    _authState = AuthState();
    _kostState = KostState();
  }

  @override
  void dispose() {
    _authState.dispose();
    _kostState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _authState,
      builder: (context, _) {
        return AppScope(
          auth: _authState,
          kost: _kostState,
          mobileFrameMode: _mobileFrameMode,
          onToggleFrameMode: () =>
              setState(() => _mobileFrameMode = !_mobileFrameMode),
          child: MaterialApp(
            title: 'Hanna Kost Pontianak — Aplikasi Manajemen Kost',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            builder: (context, child) {
              if (child == null) return const SizedBox.shrink();
              return _MobileAppWebShell(
                mobileFrameMode: _mobileFrameMode,
                hideWideFloatingToggle: true,
                onToggleMode: () =>
                    setState(() => _mobileFrameMode = !_mobileFrameMode),
                child: child,
              );
            },
            home: const MainShell(),
          ),
        );
      },
    );
  }
}

/// Membungkus seluruh aplikasi (Penyewa & Admin) ke dalam Frame Mobile-App terpusat
/// saat dibuka di layar Web/Laptop (> 520px), dan tetap 100% layar penuh di HP asli.
class _MobileAppWebShell extends StatelessWidget {
  final Widget child;
  final bool mobileFrameMode;
  final bool hideWideFloatingToggle;
  final VoidCallback onToggleMode;

  const _MobileAppWebShell({
    required this.child,
    required this.mobileFrameMode,
    required this.hideWideFloatingToggle,
    required this.onToggleMode,
  });

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final screenW = mq.size.width;
    final screenH = mq.size.height;

    // Di HP asli (layar <= 520px): tampil 100% full-screen native tanpa bingkai luar
    if (screenW <= 520) {
      return child;
    }

    // Jika user memilih mode layar lebar di laptop:
    // - Saat sudah masuk MainShell, tombol 'Mode Aplikasi' sudah terintegrasi rapi di sidebar kiri (tidak menimpa konten).
    // - Saat masih di halaman Login/Register, tampilkan tombol rapi di pojok kanan atas.
    if (!mobileFrameMode) {
      if (hideWideFloatingToggle) {
        return child;
      }
      return Stack(
        children: [
          child,
          Positioned(
            right: 18,
            top: 16,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: onToggleMode,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F172A).withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.smartphone_rounded,
                        size: 16,
                        color: Colors.white,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'Mode Aplikasi',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // Mode Default di Web/Laptop: Frame Mobile-App Terpusat (430px)
    final double frameW = math.min(430.0, screenW - 24);
    final bool showTopRibbon = screenH >= 640;
    final double verticalReserve = showTopRibbon ? 74.0 : 24.0;
    final double frameH = math.min(
      860.0,
      math.max(520.0, screenH - verticalReserve),
    );

    return Material(
      color: Colors.transparent,
      child: Container(
        width: screenW,
        height: screenH,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFE6EFF9), Color(0xFFEEF2FF), Color(0xFFE5F6F2)],
          ),
        ),
        child: Stack(
          children: [
            // Soft ambient decorative glow
            Positioned(
              top: -120,
              left: -80,
              child: Container(
                width: 340,
                height: 340,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF0EA5E9).withValues(alpha: 0.1),
                ),
              ),
            ),
            Positioned(
              bottom: -140,
              right: -90,
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF14B8A6).withValues(alpha: 0.11),
                ),
              ),
            ),

            // Top subtle Web-App ribbon (brand + toggle layar penuh)
            if (showTopRibbon)
              Positioned(
                top: 12,
                left: 20,
                right: 20,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const HannaKostLogo(size: 30),
                        const SizedBox(width: 9),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'HANNA KOST',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF0F172A),
                                letterSpacing: 0.4,
                              ),
                            ),
                            Text(
                              'Web App • Pontianak',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF475569)
                                    .withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: onToggleMode,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: const Color(0xFFD8E2EE)),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0F172A)
                                  .withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.desktop_windows_rounded,
                              size: 14,
                              color: Color(0xFF334155),
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Layar Lebar',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF334155),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Centered Mobile App Frame
            Center(
              child: Padding(
                padding: EdgeInsets.only(
                  top: showTopRibbon ? 44 : 10,
                  bottom: 10,
                ),
                child: Container(
                  width: frameW,
                  height: frameH,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: const Color(0xFF1E293B).withValues(alpha: 0.14),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0F172A).withValues(alpha: 0.16),
                        blurRadius: 42,
                        spreadRadius: 2,
                        offset: const Offset(0, 18),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28.5),
                    child: MediaQuery(
                      data: mq.copyWith(
                        size: Size(frameW, frameH),
                        padding: EdgeInsets.zero,
                        viewPadding: EdgeInsets.zero,
                      ),
                      child: SizedBox(
                        width: frameW,
                        height: frameH,
                        child: child,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
