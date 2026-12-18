import 'package:flutter/material.dart';
import '../core/api.dart';
import '../core/theme.dart';
import '../state/app_scope.dart';

/// Dialog ubah alamat server API (HTTPS Cloudflare Tunnel atau IP Wi-Fi lokal)
/// langsung dari aplikasi HP tanpa perlu rebuild APK.
Future<void> showServerConfigDialog(BuildContext context) async {
  final ctrl = TextEditingController(text: ApiService.serverOrigin);

  final changed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.dns_rounded, color: AppColors.primary, size: 22),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Alamat Server API',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Masukkan link HTTPS Cloudflare Tunnel (dari nyalakan_tunnel_hp.bat) atau IP Wi-Fi laptop Anda.',
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'URL / IP Server',
                hintText: 'https://xxxx.trycloudflare.com',
                prefixIcon: Icon(Icons.link_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.infoBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Aktif saat ini:\n${ApiService.baseUrl}',
                style: const TextStyle(
                  fontSize: 11.2,
                  color: AppColors.info,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            ApiService.resetServerUrl();
            Navigator.pop(ctx, true);
          },
          child: const Text('Reset Default'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () {
            ApiService.setCustomServerUrl(ctrl.text);
            Navigator.pop(ctx, true);
          },
          child: const Text('Simpan'),
        ),
      ],
    ),
  );

  ctrl.dispose();

  if (changed == true && context.mounted) {
    final auth = AppScope.authOf(context);
    final kost = AppScope.kostOf(context);
    if (auth.currentUser == null) {
      await kost.loadPublicData();
    } else if (auth.isAdmin) {
      await kost.loadAdminDashboard();
    } else {
      await kost.loadTenantData(auth.currentUser!.username);
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Server diatur ke: ${ApiService.serverOrigin}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
