import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../router.dart';
import '../state/app_scope.dart';
import '../widgets/hanna_logo.dart';
import 'admin/admin_dashboard_page.dart';
import 'admin/admin_kamar_page.dart';
import 'admin/admin_laporan_page.dart';
import 'admin/admin_penyewa_page.dart';
import 'kamar_saya_page.dart';
import 'tenant/beranda_page.dart';
import 'tenant/kamar_list_page.dart';
import 'tenant/profil_page.dart';

/// Kerangka navigasi adaptif Material 3:
/// - Layar HP / Mode Aplikasi (< 800px): Bottom NavigationBar modern di bawah
/// - Layar Lebar / Laptop (>= 800px): Sidebar Kiri (NavigationRail/Drawer modern)
///   lengkap dengan logo, badge notifikasi, tombol Mode Aplikasi & Logout (tanpa tumpang tindih).
class MainShell extends StatefulWidget {
  final int initialIndex;

  const MainShell({super.key, this.initialIndex = 0});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _currentIndex;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      final auth = AppScope.authOf(context);
      final kost = AppScope.kostOf(context);
      final user = auth.currentUser;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (user == null) {
          kost.loadPublicData();
        } else if (auth.isAdmin) {
          kost.loadAdminDashboard();
        } else {
          kost.loadTenantData(user.username);
          if (auth.justRegistered) {
            auth.consumeJustRegistered();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                backgroundColor: AppColors.success,
                content:
                    Text('Selamat datang! Akun penyewa Anda siap digunakan.'),
              ),
            );
          }
        }
      });
    }
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  void _confirmLogout(BuildContext context, {required bool isAdmin}) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isAdmin ? 'Keluar Panel Pemilik?' : 'Keluar dari Akun?'),
        content: const Text(
          'Anda akan keluar dari sesi Hanna Kost saat ini dan kembali ke halaman login.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              Navigator.pop(ctx);
              AppScope.kostOf(context).clear();
              AppScope.authOf(context).logout();
              AppRouter.goLogin(
                context,
                message: 'Anda telah berhasil logout.',
              );
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final auth = scope.auth;
    final kost = scope.kost;
    final user = auth.currentUser;
    final isGuest = user == null;

    final screenWidth = MediaQuery.of(context).size.width;
    final isWide = screenWidth >= 800;
    final isExpandedSidebar = screenWidth >= 1080;

    return ListenableBuilder(
      listenable: kost,
      builder: (context, _) {
        final isAdmin = !isGuest && auth.isAdmin;
        final pendingCount =
            (kost.adminDashboard?.pendaftaranBaru.length ?? 0) +
                (kost.adminDashboard?.pembayaranMenunggu.length ?? 0);
        final hasBooking = !isGuest && kost.latestPendaftaran != null;

        final List<_NavItem> items = isAdmin
            ? [
                _NavItem(
                  label: 'Ringkasan',
                  icon: Icons.dashboard_outlined,
                  selectedIcon: Icons.dashboard_rounded,
                  badgeCount: pendingCount,
                ),
                const _NavItem(
                  label: 'Penyewa',
                  icon: Icons.groups_outlined,
                  selectedIcon: Icons.groups_rounded,
                ),
                const _NavItem(
                  label: 'Kamar',
                  icon: Icons.meeting_room_outlined,
                  selectedIcon: Icons.meeting_room_rounded,
                ),
                const _NavItem(
                  label: 'Laporan',
                  icon: Icons.assessment_outlined,
                  selectedIcon: Icons.assessment_rounded,
                ),
              ]
            : [
                const _NavItem(
                  label: 'Beranda',
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                ),
                const _NavItem(
                  label: 'Kamar',
                  icon: Icons.bed_outlined,
                  selectedIcon: Icons.bed_rounded,
                ),
                _NavItem(
                  label: 'Kamar Saya',
                  icon: Icons.key_outlined,
                  selectedIcon: Icons.key_rounded,
                  showDot: hasBooking,
                ),
                const _NavItem(
                  label: 'Profil',
                  icon: Icons.person_outline_rounded,
                  selectedIcon: Icons.person_rounded,
                ),
              ];

        final List<Widget> pages = isAdmin
            ? [
                AdminDashboardPage(onSwitchTab: _selectTab),
                const AdminPenyewaPage(),
                const AdminKamarPage(),
                const AdminLaporanPage(),
              ]
            : [
                TenantBerandaPage(onSwitchTab: _selectTab),
                const TenantKamarListPage(),
                if (user != null)
                  KamarSayaPage(
                    currentUser: user,
                    pendaftaran: kost.latestPendaftaran,
                    embeddedInShell: true,
                    onBackToHome: () => _selectTab(0),
                    onBackToExplore: () => _selectTab(1),
                  )
                else
                  _GuestKamarSayaPage(onBrowseRooms: () => _selectTab(1)),
                TenantProfilPage(onSwitchTab: _selectTab),
              ];

        final safeIndex = _currentIndex.clamp(0, pages.length - 1);
        final activeTheme = AppTheme.light(isAdmin: isAdmin);

        return Theme(
          data: activeTheme,
          child: isWide
              ? _buildWideLayout(
                  context: context,
                  isAdmin: isAdmin,
                  isGuest: isGuest,
                  isExpanded: isExpandedSidebar,
                  items: items,
                  pages: pages,
                  selectedIndex: safeIndex,
                  userName: user?.nama ?? 'Tamu',
                  onToggleFrameMode: scope.onToggleFrameMode,
                )
              : _buildMobileLayout(
                  items: items,
                  pages: pages,
                  selectedIndex: safeIndex,
                ),
        );
      },
    );
  }

  /// Layout Mobile / Mode Aplikasi (< 800px): Bottom NavigationBar bersih & modern
  Widget _buildMobileLayout({
    required List<_NavItem> items,
    required List<Widget> pages,
    required int selectedIndex,
  }) {
    return Scaffold(
      body: IndexedStack(index: selectedIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          elevation: 0,
          selectedIndex: selectedIndex,
          onDestinationSelected: _selectTab,
          destinations: items.map((item) {
            Widget wrapBadge(IconData iconData) {
              if (item.badgeCount > 0) {
                return Badge(
                  label: Text('${item.badgeCount}'),
                  child: Icon(iconData),
                );
              }
              if (item.showDot) {
                return Badge(child: Icon(iconData));
              }
              return Icon(iconData);
            }

            return NavigationDestination(
              icon: wrapBadge(item.icon),
              selectedIcon: wrapBadge(item.selectedIcon),
              label: item.label,
            );
          }).toList(),
        ),
      ),
    );
  }

  /// Layout Layar Lebar (>= 800px): Sidebar Kiri Modern (NavigationRail)
  Widget _buildWideLayout({
    required BuildContext context,
    required bool isAdmin,
    required bool isGuest,
    required bool isExpanded,
    required List<_NavItem> items,
    required List<Widget> pages,
    required int selectedIndex,
    required String userName,
    required VoidCallback? onToggleFrameMode,
  }) {
    final primary = isAdmin ? AppColors.adminPrimary : AppColors.primary;
    final primarySoft =
        isAdmin ? AppColors.adminPrimaryLight : AppColors.primaryLight;
    final logoGradient = isAdmin
        ? const [
            AppColors.adminPrimary,
            AppColors.adminAccent,
            Color(0xFF0EA5E9),
          ]
        : const [Color(0xFF0284C7), Color(0xFF0EA5E9), Color(0xFF14B8A6)];

    final sidebarWidth = isExpanded ? 236.0 : 86.0;

    return Scaffold(
      body: Row(
        children: [
          // Sidebar Kiri Modern
          Container(
            width: sidebarWidth,
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(right: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Brand Header
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      isExpanded ? 18 : 12,
                      18,
                      isExpanded ? 16 : 12,
                      16,
                    ),
                    child: isExpanded
                        ? Row(
                            children: [
                              HannaKostLogo(
                                size: 36,
                                gradientColors: logoGradient,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'HANNA KOST',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                    Text(
                                      isAdmin ? 'PANEL PEMILIK' : 'PONTIANAK',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: primary,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        : Center(
                            child: HannaKostLogo(
                              size: 38,
                              gradientColors: logoGradient,
                            ),
                          ),
                  ),
                  const Divider(height: 1),
                  const SizedBox(height: 12),

                  // Menu Navigasi Utama
                  Expanded(
                    child: ListView.separated(
                      padding: EdgeInsets.symmetric(
                        horizontal: isExpanded ? 12 : 10,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 6),
                      itemBuilder: (context, idx) {
                        final item = items[idx];
                        final selected = idx == selectedIndex;

                        Widget iconWidget = Icon(
                          selected ? item.selectedIcon : item.icon,
                          size: 21,
                          color: selected ? primary : AppColors.textMuted,
                        );
                        if (item.badgeCount > 0) {
                          iconWidget = Badge(
                            label: Text('${item.badgeCount}'),
                            child: iconWidget,
                          );
                        } else if (item.showDot) {
                          iconWidget = Badge(child: iconWidget);
                        }

                        if (!isExpanded) {
                          return Tooltip(
                            message: item.label,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _selectTab(idx),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? primarySoft
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    iconWidget,
                                    const SizedBox(height: 4),
                                    Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: selected
                                            ? FontWeight.w700
                                            : FontWeight.w600,
                                        color: selected
                                            ? primary
                                            : AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }

                        return InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _selectTab(idx),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  selected ? primarySoft : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                iconWidget,
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    item.label,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: selected
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: selected
                                          ? primary
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                                if (item.badgeCount > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? primary
                                          : AppColors.warningBg,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${item.badgeCount}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: selected
                                            ? Colors.white
                                            : AppColors.warning,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  // Bagian Bawah Sidebar: Mode Aplikasi + Info Akun + Logout
                  const Divider(height: 1),
                  Padding(
                    padding: EdgeInsets.all(isExpanded ? 12 : 10),
                    child: Column(
                      children: [
                        if (onToggleFrameMode != null) ...[
                          if (isExpanded)
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: onToggleFrameMode,
                                icon: const Icon(
                                  Icons.smartphone_rounded,
                                  size: 16,
                                ),
                                label: const Text(
                                  'Mode Aplikasi (HP)',
                                  style: TextStyle(fontSize: 12.5),
                                ),
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: AppColors.surfaceAlt,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            )
                          else
                            Tooltip(
                              message: 'Beralih ke Mode Aplikasi (HP)',
                              child: IconButton.outlined(
                                onPressed: onToggleFrameMode,
                                icon: const Icon(
                                  Icons.smartphone_rounded,
                                  size: 19,
                                ),
                              ),
                            ),
                          const SizedBox(height: 8),
                        ],
                        if (isGuest)
                          isExpanded
                              ? SizedBox(
                                  width: double.infinity,
                                  child: FilledButton.icon(
                                    onPressed: () => AppRouter.goLogin(context),
                                    icon: const Icon(Icons.login_rounded,
                                        size: 17),
                                    label: const Text('Masuk / Daftar'),
                                  ),
                                )
                              : Tooltip(
                                  message: 'Masuk / Daftar',
                                  child: IconButton.filled(
                                    onPressed: () => AppRouter.goLogin(context),
                                    icon: const Icon(Icons.login_rounded,
                                        size: 19),
                                  ),
                                )
                        else if (isExpanded)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceAlt,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 16,
                                  backgroundColor: primarySoft,
                                  child: Text(
                                    AppFormat.initials(userName),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800,
                                      color: primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        userName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      Text(
                                        isAdmin ? 'Pemilik' : 'Penyewa',
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Keluar',
                                  onPressed: () =>
                                      _confirmLogout(context, isAdmin: isAdmin),
                                  icon: const Icon(
                                    Icons.logout_rounded,
                                    size: 18,
                                    color: AppColors.danger,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          Tooltip(
                            message: 'Keluar ($userName)',
                            child: IconButton(
                              onPressed: () =>
                                  _confirmLogout(context, isAdmin: isAdmin),
                              icon: const Icon(
                                Icons.logout_rounded,
                                color: AppColors.danger,
                                size: 20,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Konten Utama di Sisi Kanan
          Expanded(
            child: IndexedStack(index: selectedIndex, children: pages),
          ),
        ],
      ),
    );
  }
}

class _GuestKamarSayaPage extends StatelessWidget {
  final VoidCallback onBrowseRooms;

  const _GuestKamarSayaPage({required this.onBrowseRooms});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kamar Saya')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 30,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_person_outlined,
                        size: 30,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Masuk untuk Melihat Kamar Saya',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Anda sedang berada di Mode Tamu. Silakan masuk terlebih dahulu untuk memesan kamar, mengunggah bukti pembayaran, dan memantau status sewa Anda.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.55,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => AppRouter.goLogin(context),
                        icon: const Icon(Icons.login_rounded, size: 18),
                        label: const Text('Masuk / Daftar Sekarang'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: onBrowseRooms,
                        icon: const Icon(Icons.bed_outlined, size: 18),
                        label: const Text('Lihat Daftar Kamar Dulu'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badgeCount;
  final bool showDot;

  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badgeCount = 0,
    this.showDot = false,
  });
}
