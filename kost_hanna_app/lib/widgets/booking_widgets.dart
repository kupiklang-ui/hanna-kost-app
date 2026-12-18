import 'package:flutter/material.dart';
import '../data/mock_data.dart';

/// Progress bar 3 langkah pemesanan (Pilih Kamar -> Pendaftaran -> Pembayaran)
/// Tampil di Detail Kamar (step 1), Form Pendaftaran (step 2), dan Pembayaran (step 3)
class BookingStepBar extends StatelessWidget {
  final int currentStep; // 1, 2, atau 3
  final bool allCompleted;

  const BookingStepBar({
    super.key,
    required this.currentStep,
    this.allCompleted = false,
  });

  static const Color greenDone = Color(0xFF2F9E68);
  static const Color tealActive = Color(0xFF2D8FA3);
  static const Color mutedColor = Color(0xFF94A3B8);
  static const Color lineIdle = Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
    final step1Done = allCompleted || currentStep > 1;
    final step2Done = allCompleted || currentStep > 2;
    final step3Done = allCompleted;
    final isCompact = MediaQuery.of(context).size.width < 520;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 14 : 24,
        vertical: isCompact ? 14 : 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE6EAF3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
            isCompact ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          _stepItem(
            number: '1',
            label: 'Pilih Kamar',
            isDone: step1Done,
            isActive: !allCompleted && currentStep == 1,
            isCompact: isCompact,
          ),
          _stepLine(isDone: step1Done, isCompact: isCompact),
          _stepItem(
            number: '2',
            label: 'Pendaftaran',
            isDone: step2Done,
            isActive: !allCompleted && currentStep == 2,
            isCompact: isCompact,
          ),
          _stepLine(isDone: step2Done, isCompact: isCompact),
          _stepItem(
            number: '3',
            label: 'Pembayaran',
            isDone: step3Done,
            isActive: !allCompleted && currentStep == 3,
            isCompact: isCompact,
          ),
        ],
      ),
    );
  }

  Widget _stepItem({
    required String number,
    required String label,
    required bool isDone,
    required bool isActive,
    required bool isCompact,
  }) {
    final circleBg = isDone
        ? greenDone
        : isActive
            ? tealActive
            : lineIdle;
    final textColor = isDone
        ? greenDone
        : isActive
            ? tealActive
            : mutedColor;

    final circle = AnimatedContainer(
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      width: isCompact ? 28 : 30,
      height: isCompact ? 28 : 30,
      decoration: BoxDecoration(
        color: circleBg,
        shape: BoxShape.circle,
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: tealActive.withValues(alpha: 0.25),
                  blurRadius: 8,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: isDone
          ? const Icon(Icons.check_rounded, color: Colors.white, size: 15)
          : Text(
              number,
              style: TextStyle(
                color: isActive ? Colors.white : mutedColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
    );

    if (isCompact) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          circle,
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isActive || isDone ? FontWeight.w700 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        circle,
        const SizedBox(width: 9),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isActive || isDone ? FontWeight.w700 : FontWeight.w500,
            color: textColor,
          ),
        ),
      ],
    );
  }

  Widget _stepLine({required bool isDone, required bool isCompact}) {
    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        height: 2,
        margin: EdgeInsets.only(
          left: isCompact ? 6 : 12,
          right: isCompact ? 6 : 12,
          top: isCompact ? 13 : 0,
        ),
        color: isDone ? greenDone : lineIdle,
      ),
    );
  }
}

/// Tracker Vertikal 6 Langkah "STATUS PEMBAYARAN & VERIFIKASI"
/// Ditampilkan di Halaman Pembayaran dan Halaman Kamar Saya agar penyewa selalu tahu progres verifikasi Admin
class VerificationStatusTracker extends StatelessWidget {
  final PendaftaranModel pendaftaran;
  final bool justUploadedLocally;

  const VerificationStatusTracker({
    super.key,
    required this.pendaftaran,
    this.justUploadedLocally = false,
  });

  static const Color tealB = Color(0xFF2D8FA3);
  static const Color greenDone = Color(0xFF2F9E68);
  static const Color dangerColor = Color(0xFFDC2626);
  static const Color textDark = Color(0xFF0F172A);
  static const Color textMuted = Color(0xFF64748B);
  static const Color borderColor = Color(0xFFE2E8F0);

  @override
  Widget build(BuildContext context) {
    final isApproved =
        KostDataService.isApprovedStatus(pendaftaran.statusPendaftaran);
    final isRejectedPendaftaran =
        pendaftaran.statusPendaftaran.toLowerCase().trim() == 'ditolak';

    final hasPayment =
        justUploadedLocally || pendaftaran.riwayatPembayaran.isNotEmpty;
    final latestPay = pendaftaran.riwayatPembayaran.isNotEmpty
        ? pendaftaran.riwayatPembayaran.first
        : null;
    final isPaid = latestPay != null &&
        KostDataService.isPaidStatus(latestPay.statusBayar);
    final isPayRejected = latestPay != null &&
        latestPay.statusBayar.toLowerCase().trim() == 'ditolak';

    final step2State = hasPayment
        ? _TrackStepState.done
        : _TrackStepState.active;
    final step2Sub = hasPayment
        ? (latestPay != null
            ? 'Bukti terkirim (${formatTanggalIndo(latestPay.tglBayar)})'
            : 'Bukti pembayaran dikirim')
        : 'Menunggu upload...';

    final step3State = (isPaid || isApproved)
        ? _TrackStepState.done
        : hasPayment
            ? _TrackStepState.active
            : _TrackStepState.idle;
    final step3Sub = (isPaid || isApproved)
        ? 'Pemilik telah menerima notifikasi'
        : hasPayment
            ? 'Menunggu pengecekan pemilik kost'
            : '–';

    final step4State = isPaid
        ? _TrackStepState.done
        : isPayRejected
            ? _TrackStepState.rejected
            : hasPayment
                ? _TrackStepState.active
                : _TrackStepState.idle;
    final step4Sub = isPaid
        ? 'Pembayaran terverifikasi Lunas'
        : isPayRejected
            ? 'Pembayaran ditolak, upload ulang bukti'
            : hasPayment
                ? 'Sedang diverifikasi Admin...'
                : '–';

    final step5State = isApproved
        ? _TrackStepState.done
        : isRejectedPendaftaran
            ? _TrackStepState.rejected
            : isPaid
                ? _TrackStepState.active
                : _TrackStepState.idle;
    final step5Sub = isApproved
        ? 'Kamar ${pendaftaran.kamar.nomor} aktif milik Anda'
        : isRejectedPendaftaran
            ? 'Pendaftaran ditolak oleh Admin'
            : isPaid
                ? 'Menunggu persetujuan kamar...'
                : '–';

    final step6State = isApproved
        ? _TrackStepState.done
        : _TrackStepState.idle;
    final step6Sub = isApproved
        ? 'Selamat menempati Hanna Kost!'
        : '–';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE6EAF3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.05),
            blurRadius: 18,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(bottom: 10),
            margin: const EdgeInsets.only(bottom: 18),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: borderColor, width: 1.8)),
            ),
            child: const Text(
              'STATUS PEMBAYARAN',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: tealB,
                letterSpacing: 1.1,
              ),
            ),
          ),
          _item(
            icon: Icons.check_rounded,
            title: 'Pendaftaran Diterima',
            subtitle: formatTanggalIndo(pendaftaran.createdAt),
            state: _TrackStepState.done,
          ),
          _item(
            icon: hasPayment ? Icons.check_rounded : Icons.upload_file_rounded,
            title: 'Upload Bukti Pembayaran',
            subtitle: step2Sub,
            state: step2State,
          ),
          _item(
            icon: Icons.notifications_none_rounded,
            title: 'Notifikasi ke Pemilik Kost',
            subtitle: step3Sub,
            state: step3State,
          ),
          _item(
            icon: isPayRejected ? Icons.close_rounded : Icons.search_rounded,
            title: 'Verifikasi Pembayaran',
            subtitle: step4Sub,
            state: step4State,
          ),
          _item(
            icon: Icons.home_outlined,
            title: 'Status Kamar "Terisi"',
            subtitle: step5Sub,
            state: step5State,
          ),
          _item(
            icon: Icons.verified_outlined,
            title: 'Konfirmasi Selesai',
            subtitle: step6Sub,
            state: step6State,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _item({
    required IconData icon,
    required String title,
    required String subtitle,
    required _TrackStepState state,
    bool isLast = false,
  }) {
    final isDone = state == _TrackStepState.done;
    final isActive = state == _TrackStepState.active;
    final isRejected = state == _TrackStepState.rejected;

    final dotBg = isDone
        ? greenDone
        : isRejected
            ? dangerColor
            : isActive
                ? tealB
                : const Color(0xFFE5EAF0);
    final dotFg =
        (isDone || isActive || isRejected) ? Colors.white : const Color(0xFF94A3B8);
    final titleColor = isDone
        ? const Color(0xFF166534)
        : isRejected
            ? dangerColor
            : isActive
                ? tealB
                : textDark;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: dotBg,
                  shape: BoxShape.circle,
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: tealB.withValues(alpha: 0.25),
                            spreadRadius: 4,
                          ),
                        ]
                      : null,
                ),
                child: Icon(icon, size: 17, color: dotFg),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    constraints: const BoxConstraints(minHeight: 26),
                    color: isDone ? const Color(0xFF68D391) : borderColor,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 18, top: 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isRejected ? dangerColor : textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _TrackStepState { done, active, rejected, idle }
