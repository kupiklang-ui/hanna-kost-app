import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

Widget buildGoogleMapsIframeImpl({
  required String embedUrl,
  required double height,
}) {
  return Container(
    width: double.infinity,
    height: height,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE0F2FE), Color(0xFFCCFBF1)],
      ),
    ),
    child: const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.location_on_rounded, size: 42, color: Color(0xFF0F766E)),
        SizedBox(height: 8),
        Text(
          'Titik Lokasi Google Maps Tersedia',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13.5,
            color: Color(0xFF0F172A),
          ),
        ),
        SizedBox(height: 2),
        Text(
          'Ketuk tombol Buka Maps di bawah untuk navigasi',
          style: TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
        ),
      ],
    ),
  );
}

void openExternalUrlImpl(String url) {
  final trimmed = url.trim();
  if (trimmed.isEmpty) return;
  final uri = Uri.tryParse(trimmed);
  if (uri == null) return;
  launchUrl(uri, mode: LaunchMode.externalApplication);
}
