import 'package:flutter/material.dart';
import '../../core/api.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../router.dart';
import '../../state/app_scope.dart';
import '../../widgets/google_maps_embed.dart';
import '../../widgets/server_config_dialog.dart';

/// Halaman Profil & Pengaturan Akun Penyewa bergaya native mobile
class TenantProfilPage extends StatelessWidget {
  final ValueChanged<int> onSwitchTab;

  const TenantProfilPage({
    super.key,
    required this.onSwitchTab,
  });

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Akun?'),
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
    final auth = AppScope.authOf(context);
    final kost = AppScope.kostOf(context);
    final user = auth.currentUser;

    return ListenableBuilder(
      listenable: kost,
      builder: (context, _) {
        final isGuest = user == null;
        final booking = kost.latestPendaftaran;
        final peta = kost.petaLokasi;
        final nama = user?.nama ?? 'Pengunjung Tamu';
        final username = user?.username ?? '-';

        return Scaffold(
          appBar: AppBar(title: Text(isGuest ? 'Akun & Bantuan' : 'Profil Saya')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              // Kartu Identitas / Ajakan Login Mode Tamu
              if (isGuest)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryLight,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.person_outline_rounded,
                                size: 26,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Mode Tamu',
                                    style: TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    'Masuk untuk memesan kamar & kelola sewa',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Masuk sebagai Penyewa (bisa 1-klik dengan Google) atau Pemilik/Admin untuk mengakses fitur lengkap Hanna Kost.',
                          style: TextStyle(
                            fontSize: 12.8,
                            height: 1.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: () => AppRouter.goLogin(context),
                            icon: const Icon(Icons.login_rounded, size: 18),
                            label: const Text('Masuk / Daftar Akun'),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.primaryLight,
                          child: Text(
                            AppFormat.initials(nama),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                nama,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '@$username',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              StatusBadge.info('Akun Penyewa'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Ringkasan Hunian
                Card(
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.secondaryLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.bedroom_parent_outlined,
                        color: AppColors.secondary,
                      ),
                    ),
                    title: Text(
                      booking != null
                          ? 'Kamar ${booking.kamar.nomor}'
                          : 'Belum Terdaftar di Kamar',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14.5,
                      ),
                    ),
                    subtitle: Text(
                      booking != null
                          ? 'Status: ${booking.statusPendaftaran} • Ref ${booking.noReferensi}'
                          : 'Pilih kamar tersedia untuk mulai mendaftar',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => onSwitchTab(booking != null ? 2 : 1),
                  ),
                ),
              ],
              const SizedBox(height: 14),

              // Informasi & Kontak Pemilik Kost
              const Padding(
                padding: EdgeInsets.only(left: 4, bottom: 8),
                child: Text(
                  'Bantuan & Kontak Kost',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(
                        Icons.phone_outlined,
                        color: AppColors.primary,
                      ),
                      title: const Text(
                        'WhatsApp Pemilik',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: const Text('0851-9199-6103'),
                      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                      onTap: () => openGoogleMapsUrl(
                        'https://wa.me/6285191996103',
                      ),
                    ),
                    const Divider(indent: 56),
                    ListTile(
                      leading: const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.secondary,
                      ),
                      title: const Text(
                        'Alamat Hanna Kost',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(peta.alamat),
                      trailing: const Icon(Icons.directions_rounded, size: 19),
                      onTap: () => openGoogleMapsUrl(
                        resolveGoogleMapsOpenUrl(
                          linkMaps: peta.linkMaps,
                          alamat: peta.alamat,
                        ),
                      ),
                    ),
                    const Divider(indent: 56),
                    const ListTile(
                      leading: Icon(
                        Icons.email_outlined,
                        color: AppColors.textMuted,
                      ),
                      title: Text(
                        'Email Pengelola',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text('info@hannakost.id'),
                    ),
                    const Divider(indent: 56),
                    ListTile(
                      leading: const Icon(
                        Icons.dns_rounded,
                        color: AppColors.primary,
                      ),
                      title: const Text(
                        'Alamat Server API',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        ApiService.serverOrigin,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.edit_outlined, size: 18),
                      onTap: () => showServerConfigDialog(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Tombol Logout (hanya saat sudah login)
              if (!isGuest)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmLogout(context),
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: AppColors.danger,
                      size: 19,
                    ),
                    label: const Text(
                      'Keluar dari Akun',
                      style: TextStyle(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.dangerBg.withValues(alpha: 0.45),
                      side: const BorderSide(color: Color(0xFFFECACA)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
