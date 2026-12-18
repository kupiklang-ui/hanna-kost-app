import 'package:flutter/material.dart';
import 'core/api.dart';
import 'pages/admin/admin_edit_penyewa_page.dart';
import 'pages/detail_kamar_page.dart';
import 'pages/login_page.dart';
import 'pages/pembayaran_page.dart';
import 'pages/pendaftaran_form_page.dart';
import 'pages/register_page.dart';
import 'pages/shell.dart';
import 'widgets/smooth_motion.dart';

/// Pusat navigasi aplikasi Hanna Kost (tanpa package tambahan)
class AppRouter {
  const AppRouter._();

  static const String login = '/login';
  static const String register = '/register';
  static const String shell = '/app';

  static Future<void> goLogin(BuildContext context, {String? message}) {
    return Navigator.pushAndRemoveUntil(
      context,
      smoothRoute(LoginPage(initialSuccessMessage: message)),
      (route) => false,
    );
  }

  /// Buka halaman Login sebagai modal/push (untuk Tamu yang ingin memesan/masuk)
  /// Mengembalikan `true` jika pengguna berhasil login sebagai Penyewa.
  static Future<bool?> openLoginForResult(
    BuildContext context, {
    String? infoMessage,
  }) {
    return Navigator.push<bool>(
      context,
      smoothRoute(
        LoginPage(
          initialSuccessMessage: infoMessage,
          returnAfterLogin: true,
        ),
      ),
    );
  }

  static Future<void> goRegister(
    BuildContext context, {
    bool returnAfterLogin = false,
  }) {
    return Navigator.pushReplacement(
      context,
      smoothRoute(RegisterPage(returnAfterLogin: returnAfterLogin)),
    );
  }

  static Future<void> goShell(BuildContext context, {int initialTab = 0}) {
    return Navigator.pushAndRemoveUntil(
      context,
      smoothRoute(MainShell(initialIndex: initialTab)),
      (route) => false,
    );
  }

  static Future<void> openDetailKamar(
    BuildContext context, {
    UserAccount? user,
    required KamarModel kamar,
    required List<KamarModel> semuaKamar,
    PendaftaranModel? pendaftaranAktif,
  }) {
    return Navigator.push(
      context,
      smoothRoute(
        DetailKamarPage(
          currentUser: user,
          kamar: kamar,
          semuaKamar: semuaKamar,
          pendaftaranAktif: pendaftaranAktif,
        ),
      ),
    );
  }

  static Future<void> openPendaftaran(
    BuildContext context, {
    required UserAccount user,
    required KamarModel kamar,
  }) {
    return Navigator.push(
      context,
      smoothRoute(
        PendaftaranFormPage(
          currentUser: user,
          kamar: kamar,
        ),
      ),
    );
  }

  static Future<void> openPembayaran(
    BuildContext context, {
    required UserAccount user,
    required PendaftaranModel pendaftaran,
  }) {
    return Navigator.push(
      context,
      smoothRoute(
        PembayaranPage(
          currentUser: user,
          pendaftaran: pendaftaran,
        ),
      ),
    );
  }

  static Future<String?> openEditPenyewa(
    BuildContext context, {
    required UserAccount user,
    required int idPendaftaran,
    required String nama,
    required String telepon,
    required String email,
    required String nomorKamar,
  }) {
    return Navigator.push<String>(
      context,
      smoothRoute(
        AdminEditPenyewaPage(
          currentUser: user,
          idPendaftaran: idPendaftaran,
          initialNama: nama,
          initialTelepon: telepon,
          initialEmail: email,
          nomorKamar: nomorKamar,
        ),
      ),
    );
  }
}
