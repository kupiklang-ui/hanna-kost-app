import 'package:flutter/material.dart';
import 'google_maps_embed_stub.dart'
    if (dart.library.js_interop) 'google_maps_embed_web.dart' as impl;

/// Mengubah link Google Maps / koordinat / kode iframe menjadi URL Embed Google Maps interaktif
String resolveGoogleMapsEmbedUrl({
  required String linkMaps,
  required String alamat,
  String serverEmbedUrl = '',
}) {
  final trimmedServer = serverEmbedUrl.trim();
  if (trimmedServer.isNotEmpty) {
    return trimmedServer;
  }

  var raw = linkMaps.trim();
  final fallbackQuery =
      alamat.trim().isNotEmpty ? alamat.trim() : 'Gg. Usaha Maju 9b, Pontianak Selatan';

  if (raw.isEmpty) {
    return 'https://maps.google.com/maps?q=${Uri.encodeComponent(fallbackQuery)}&z=16&output=embed';
  }

  // Jika admin menempel <iframe src="...">
  final iframeMatch = RegExp(r'''src=["']([^"']+)["']''', caseSensitive: false)
      .firstMatch(raw);
  if (iframeMatch != null) {
    raw = iframeMatch.group(1)!.replaceAll('&amp;', '&');
  }

  if (raw.contains('google.com/maps/embed')) {
    return raw;
  }

  // Koordinat langsung: -0.05621, 109.34251
  final directCoords =
      RegExp(r'^\s*(-?\d{1,3}\.\d+)\s*,\s*(-?\d{1,3}\.\d+)\s*$').firstMatch(raw);
  if (directCoords != null) {
    final coords = '${directCoords.group(1)},${directCoords.group(2)}';
    return 'https://maps.google.com/maps?q=$coords&z=17&output=embed';
  }

  // Pin koordinat Google Maps (!3dLAT!4dLNG)
  final pinCoords = RegExp(r'!3d(-?\d+\.\d+)!4d(-?\d+\.\d+)').firstMatch(raw);
  if (pinCoords != null) {
    final coords = '${pinCoords.group(1)},${pinCoords.group(2)}';
    return 'https://maps.google.com/maps?q=$coords&z=17&output=embed';
  }

  // Koordinat kamera (@LAT,LNG)
  final atCoords = RegExp(r'@(-?\d+\.\d+),(-?\d+\.\d+)').firstMatch(raw);
  if (atCoords != null) {
    final coords = '${atCoords.group(1)},${atCoords.group(2)}';
    return 'https://maps.google.com/maps?q=$coords&z=17&output=embed';
  }

  // Parameter ?q= atau ?ll=
  final qParam = RegExp(r'[?&](?:q|ll|query)=([^&]+)').firstMatch(raw);
  if (qParam != null) {
    return 'https://maps.google.com/maps?q=${qParam.group(1)}&z=17&output=embed';
  }

  // Nama tempat /maps/place/Nama+Tempat
  final placeMatch = RegExp(r'/maps/place/([^/@]+)').firstMatch(raw);
  if (placeMatch != null) {
    return 'https://maps.google.com/maps?q=${placeMatch.group(1)}&z=16&output=embed';
  }

  return 'https://maps.google.com/maps?q=${Uri.encodeComponent(fallbackQuery)}&z=16&output=embed';
}

/// URL tujuan saat user menekan tombol "Buka di Google Maps"
String resolveGoogleMapsOpenUrl({
  required String linkMaps,
  required String alamat,
}) {
  var raw = linkMaps.trim();
  final fallbackQuery =
      alamat.trim().isNotEmpty ? alamat.trim() : 'Gg. Usaha Maju 9b, Pontianak Selatan';

  if (raw.isEmpty) {
    return 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(fallbackQuery)}';
  }

  final iframeMatch = RegExp(r'''src=["']([^"']+)["']''', caseSensitive: false)
      .firstMatch(raw);
  if (iframeMatch != null) {
    raw = iframeMatch.group(1)!.replaceAll('&amp;', '&');
  }

  final directCoords =
      RegExp(r'^\s*(-?\d{1,3}\.\d+)\s*,\s*(-?\d{1,3}\.\d+)\s*$').firstMatch(raw);
  if (directCoords != null) {
    return 'https://www.google.com/maps?q=${directCoords.group(1)},${directCoords.group(2)}';
  }

  if (raw.startsWith('http://') || raw.startsWith('https://')) {
    return raw;
  }

  return 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(raw)}';
}

void openGoogleMapsUrl(String url) => impl.openExternalUrlImpl(url);

/// Widget Peta Google Maps Interaktif + bar alamat & tombol "Buka Maps"
class GoogleMapsEmbedCard extends StatelessWidget {
  final String linkMaps;
  final String embedUrl;
  final String alamat;
  final double mapHeight;
  final String title;
  final bool darkFooterBar;

  const GoogleMapsEmbedCard({
    super.key,
    required this.linkMaps,
    this.embedUrl = '',
    required this.alamat,
    this.mapHeight = 210,
    this.title = 'Lokasi Hanna Kost',
    this.darkFooterBar = false,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedEmbed = resolveGoogleMapsEmbedUrl(
      linkMaps: linkMaps,
      alamat: alamat,
      serverEmbedUrl: embedUrl,
    );
    final resolvedOpen = resolveGoogleMapsOpenUrl(
      linkMaps: linkMaps,
      alamat: alamat,
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: darkFooterBar ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: darkFooterBar
              ? Colors.white.withValues(alpha: 0.25)
              : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: darkFooterBar ? 0.16 : 0.05),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          impl.buildGoogleMapsIframeImpl(
            embedUrl: resolvedEmbed,
            height: mapHeight,
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            color: darkFooterBar
                ? const Color(0xFF0F172A)
                : const Color(0xFFF8FAFC),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: darkFooterBar
                        ? Colors.white.withValues(alpha: 0.14)
                        : const Color(0xFFE0F2FE),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.location_on_rounded,
                    size: 18,
                    color: darkFooterBar
                        ? const Color(0xFF38BDF8)
                        : const Color(0xFF0284C7),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: darkFooterBar
                              ? Colors.white
                              : const Color(0xFF0F172A),
                        ),
                      ),
                      Text(
                        alamat.trim().isNotEmpty
                            ? alamat.trim()
                            : 'Gg. Usaha Maju 9b, Pontianak Selatan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          color: darkFooterBar
                              ? Colors.white.withValues(alpha: 0.78)
                              : const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: () => openGoogleMapsUrl(resolvedOpen),
                  icon: const Icon(Icons.directions_rounded, size: 15),
                  label: const Text(
                    'Buka Maps',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0284C7),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
