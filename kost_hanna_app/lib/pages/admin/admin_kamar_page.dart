import 'package:flutter/material.dart';
import '../../core/api.dart';
import '../../core/format.dart';
import '../../core/theme.dart';
import '../../state/app_scope.dart';
import '../../utils/file_picker_helper.dart';
import '../../widgets/google_maps_embed.dart';
import '../../widgets/smooth_motion.dart';

/// Halaman Kelola Kamar, Galeri Banner, & Lokasi Google Maps Admin (0 DataTable)
class AdminKamarPage extends StatefulWidget {
  const AdminKamarPage({super.key});

  @override
  State<AdminKamarPage> createState() => _AdminKamarPageState();
}

class _AdminKamarPageState extends State<AdminKamarPage> {
  String _section = 'kamar'; // 'kamar' | 'banner' | 'maps'
  bool _loadedOnce = false;

  // Banner controllers
  final _bannerJudulCtrl = TextEditingController(text: 'Hanna Kost Pontianak');
  final _bannerSubCtrl =
      TextEditingController(text: 'Gg. Usaha Maju 9b, Pontianak Selatan');
  PickedFileData? _pickedBanner;
  bool _uploadingBanner = false;

  // Google Maps controllers
  final _mapsLinkCtrl = TextEditingController();
  final _mapsAlamatCtrl =
      TextEditingController(text: 'Gg. Usaha Maju 9b, Pontianak Selatan');
  bool _savingMaps = false;
  bool _mapsSynced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedOnce) {
      _loadedOnce = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        await AppScope.kostOf(context).loadAdminKamar();
        if (!mounted) return;
        _syncMapsFields();
      });
    }
  }

  void _syncMapsFields() {
    final peta = AppScope.kostOf(context).petaLokasi;
    if (!_mapsSynced || _mapsLinkCtrl.text.isEmpty) {
      _mapsSynced = true;
      _mapsAlamatCtrl.text = peta.alamat;
      _mapsLinkCtrl.text = peta.linkMaps;
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _bannerJudulCtrl.dispose();
    _bannerSubCtrl.dispose();
    _mapsLinkCtrl.dispose();
    _mapsAlamatCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await AppScope.kostOf(context).loadAdminKamar();
    if (mounted) _syncMapsFields();
  }

  void _snack(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.danger : AppColors.success,
      ),
    );
  }

  void _openKamarFormSheet({KamarModel? editing}) {
    final formKey = GlobalKey<FormState>();
    final nomorCtrl = TextEditingController(text: editing?.nomor ?? '');
    final ukuranCtrl = TextEditingController(text: editing?.ukuran ?? '3 x 4 m');
    final hargaCtrl =
        TextEditingController(text: (editing?.harga ?? 850000).toString());
    final sisaCtrl =
        TextEditingController(text: (editing?.sisaUnit ?? 1).toString());
    final fasCtrl = TextEditingController(
      text: editing?.fasilitas ?? 'Kasur, Lemari, AC, WiFi, Kamar Mandi Dalam',
    );
    String status =
        editing?.status.toLowerCase() == 'terisi' ? 'terisi' : 'kosong';
    PickedFileData? pickedFoto;
    bool saving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    editing == null
                        ? 'Tambah Kamar Baru'
                        : 'Edit Kamar ${editing.nomor}',
                    style: const TextStyle(
                      fontSize: 17.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Picker Foto Kamar
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () async {
                      final f = await pickLocalFile(accept: 'image/*');
                      if (f != null) setSheet(() => pickedFoto = f);
                    },
                    child: Container(
                      height: 140,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: pickedFoto != null
                              ? AppColors.adminPrimary
                              : AppColors.border,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: pickedFoto != null
                          ? Image.memory(pickedFoto!.bytes, fit: BoxFit.cover)
                          : (editing?.fotoUrl != null &&
                                  editing!.fotoUrl!.isNotEmpty)
                              ? SmoothNetworkImage(
                                  url: editing.fotoUrl,
                                  fit: BoxFit.cover,
                                )
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.add_a_photo_outlined,
                                      size: 32,
                                      color: AppColors.adminPrimary,
                                    ),
                                    SizedBox(height: 6),
                                    Text(
                                      'Pilih Foto Kamar (Opsional)',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: nomorCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nomor Kamar *',
                          ),
                          validator: (v) =>
                              (v ?? '').trim().isEmpty ? 'Wajib diisi' : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: ukuranCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Ukuran / Tipe',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextFormField(
                          controller: hargaCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Harga / Bulan (Rp) *',
                          ),
                          validator: (v) => AppFormat.toInt(v) <= 0
                              ? 'Harga tidak valid'
                              : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: sisaCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Sisa Unit',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: status,
                    decoration: const InputDecoration(labelText: 'Status Kamar'),
                    items: const [
                      DropdownMenuItem(value: 'kosong', child: Text('Kosong (Tersedia)')),
                      DropdownMenuItem(value: 'terisi', child: Text('Terisi')),
                    ],
                    onChanged: (v) {
                      if (v != null) setSheet(() => status = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: fasCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Fasilitas Kamar',
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: saving
                          ? null
                          : () async {
                              if (!formKey.currentState!.validate()) return;
                              setSheet(() => saving = true);
                              int sisa = AppFormat.toInt(sisaCtrl.text);
                              if (status == 'kosong' && sisa <= 0) sisa = 1;
                              if (status == 'terisi') sisa = 0;

                              final res = await AppScope.kostOf(context)
                                  .simpanKamar(
                                idKamar: editing?.id,
                                nomorKamar: nomorCtrl.text.trim(),
                                ukuran: ukuranCtrl.text.trim(),
                                harga: AppFormat.toInt(hargaCtrl.text),
                                sisaUnit: sisa,
                                fasilitas: fasCtrl.text.trim(),
                                statusKamar: status,
                                fotoFileName: pickedFoto?.name,
                                fotoBytes: pickedFoto?.bytes,
                              );
                              if (!ctx.mounted) return;
                              Navigator.pop(ctx);
                              _snack(res.message, isError: !res.success);
                            },
                      icon: const Icon(Icons.save_outlined, size: 18),
                      label: Text(
                        saving
                            ? 'Menyimpan...'
                            : (editing == null
                                ? 'Simpan Kamar Baru'
                                : 'Simpan Perubahan'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _hapusKamar(KamarModel kamar) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kamar?'),
        content: Text('Yakin ingin menghapus Kamar ${kamar.nomor} dari database?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final res = await AppScope.kostOf(context).hapusKamar(kamar.id);
    _snack(res.message, isError: !res.success);
  }

  Future<void> _uploadBanner() async {
    if (_uploadingBanner) return;
    if (_pickedBanner == null) {
      _snack('Silakan pilih foto banner terlebih dahulu.', isError: true);
      return;
    }
    setState(() => _uploadingBanner = true);
    final res = await AppScope.kostOf(context).tambahBanner(
      fileName: _pickedBanner!.name,
      fileBytes: _pickedBanner!.bytes,
      judul: _bannerJudulCtrl.text.trim().isEmpty
          ? 'Hanna Kost Pontianak'
          : _bannerJudulCtrl.text.trim(),
      subjudul: _bannerSubCtrl.text.trim().isEmpty
          ? 'Gg. Usaha Maju 9b, Pontianak Selatan'
          : _bannerSubCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _uploadingBanner = false;
      if (res.success) _pickedBanner = null;
    });
    _snack(res.message, isError: !res.success);
  }

  Future<void> _simpanMaps() async {
    if (_savingMaps) return;
    final link = _mapsLinkCtrl.text.trim();
    if (link.isEmpty) {
      _snack(
        'Tempel link Google Maps atau koordinat lokasi terlebih dahulu.',
        isError: true,
      );
      return;
    }
    setState(() => _savingMaps = true);
    final res = await AppScope.kostOf(context).simpanPetaLokasi(
      alamat: _mapsAlamatCtrl.text.trim(),
      linkMaps: link,
    );
    if (!mounted) return;
    setState(() => _savingMaps = false);
    _snack(res.message, isError: !res.success);
  }

  @override
  Widget build(BuildContext context) {
    final kost = AppScope.kostOf(context);

    return ListenableBuilder(
      listenable: kost,
      builder: (context, _) {
        final kamarList = kost.adminKamarList;
        final banners = kost.banners;
        final peta = kost.petaLokasi;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Kelola Kamar & Lokasi'),
            actions: [
              IconButton(
                tooltip: 'Muat ulang',
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          floatingActionButton: _section == 'kamar'
              ? FloatingActionButton.extended(
                  heroTag: 'fab_tambah_kamar',
                  onPressed: () => _openKamarFormSheet(),
                  icon: const Icon(Icons.add_home_work_outlined),
                  label: const Text('Tambah Kamar'),
                )
              : null,
          body: Column(
            children: [
              // Sub-tab Navigasi Bersih (Daftar Kamar | Galeri Banner | Lokasi Maps)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _sectionChip('Daftar Kamar (${kamarList.length})', 'kamar'),
                      const SizedBox(width: 8),
                      _sectionChip('Galeri Banner (${banners.length})', 'banner'),
                      const SizedBox(width: 8),
                      _sectionChip('Lokasi Google Maps', 'maps'),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refresh,
                  color: AppColors.adminPrimary,
                  child: kost.loadingAdminKamar && kamarList.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : _section == 'kamar'
                          ? _buildKamarListView(kamarList)
                          : _section == 'banner'
                              ? _buildBannerView(banners)
                              : _buildMapsView(peta),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectionChip(String label, String key) {
    return ChoiceChip(
      label: Text(label),
      selected: _section == key,
      onSelected: (_) => setState(() => _section = key),
    );
  }

  Widget _buildKamarListView(List<KamarModel> list) {
    if (list.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(24),
        children: const [
          SizedBox(height: 60),
          Icon(Icons.meeting_room_outlined, size: 46, color: AppColors.textMuted),
          SizedBox(height: 10),
          Text(
            'Belum ada kamar terdaftar',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
          ),
          SizedBox(height: 4),
          Text(
            'Tekan tombol + Tambah Kamar untuk menambahkan unit kost.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
          ),
        ],
      );
    }

    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final k = list[index];
        final kosong = k.status.toLowerCase() == 'kosong' && k.sisaUnit > 0;
        return Card(
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 82,
                    height: 82,
                    child: SmoothNetworkImage(
                      url: k.fotoUrl,
                      fit: BoxFit.cover,
                      placeholder: Container(
                        color: AppColors.adminPrimaryLight,
                        child: const Icon(
                          Icons.bed_rounded,
                          color: AppColors.adminPrimary,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Kamar ${k.nomor}',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          kosong
                              ? StatusBadge.success('Kosong')
                              : StatusBadge.neutral('Terisi'),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${k.ukuran} • ${AppFormat.rupiah(k.harga)}/bln',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.adminPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        k.fasilitas,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _openKamarFormSheet(editing: k),
                            icon: const Icon(Icons.edit_outlined, size: 15),
                            label: const Text('Edit'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 34),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton.icon(
                            onPressed: () => _hapusKamar(k),
                            icon: const Icon(Icons.delete_outline, size: 15),
                            label: const Text('Hapus'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 34),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              foregroundColor: AppColors.danger,
                              side: const BorderSide(color: Color(0xFFFECACA)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBannerView(List<BannerFotoModel> banners) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Upload Foto Banner Beranda',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    final f = await pickLocalFile(accept: 'image/*');
                    if (f != null && mounted) setState(() => _pickedBanner = f);
                  },
                  child: Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _pickedBanner != null
                            ? AppColors.adminPrimary
                            : AppColors.border,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _pickedBanner != null
                        ? Image.memory(_pickedBanner!.bytes, fit: BoxFit.cover)
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 34,
                                color: AppColors.adminPrimary,
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Ketuk untuk pilih foto bangunan kost',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _bannerJudulCtrl,
                  decoration: const InputDecoration(labelText: 'Judul Banner'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _bannerSubCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Subjudul / Alamat'),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _uploadingBanner ? null : _uploadBanner,
                    icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                    label: Text(
                      _uploadingBanner ? 'Mengunggah...' : 'Unggah Banner',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        if (banners.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: Text(
                  'Belum ada foto banner diunggah.',
                  style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                ),
              ),
            ),
          )
        else
          ...banners.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 145,
                      width: double.infinity,
                      child: SmoothNetworkImage(
                        url: b.fotoUrl,
                        fit: BoxFit.cover,
                      ),
                    ),
                    ListTile(
                      title: Text(
                        b.judul,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        b.subjudul,
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: IconButton(
                        tooltip: 'Hapus banner',
                        onPressed: () async {
                          final res = await AppScope.kostOf(context)
                              .hapusBanner(b.idBanner);
                          _snack(res.message, isError: !res.success);
                        },
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMapsView(PetaLokasiData peta) {
    final previewLink = _mapsLinkCtrl.text.trim().isNotEmpty
        ? _mapsLinkCtrl.text.trim()
        : peta.linkMaps;
    final previewAlamat = _mapsAlamatCtrl.text.trim().isNotEmpty
        ? _mapsAlamatCtrl.text.trim()
        : peta.alamat;
    final serverEmbed =
        previewLink.trim() == peta.linkMaps.trim() ? peta.embedUrl : '';

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Titik Koordinat & Link Google Maps',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tempel link Google Maps atau koordinat — peta interaktif otomatis tampil di halaman Penyewa.',
                  style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _mapsLinkCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Link Google Maps / Koordinat *',
                    hintText: 'https://maps.app.goo.gl/... atau -0.0562, 109.3425',
                    prefixIcon: Icon(Icons.link_rounded, size: 19),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _mapsAlamatCtrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Alamat Lokasi Kost',
                    prefixIcon: Icon(Icons.location_on_outlined, size: 19),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _savingMaps ? null : _simpanMaps,
                        icon: const Icon(Icons.save_outlined, size: 18),
                        label: Text(
                          _savingMaps ? 'Menyimpan...' : 'Simpan Lokasi Maps',
                        ),
                      ),
                    ),
                    if (peta.linkMaps.trim().isNotEmpty) ...[
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: _savingMaps
                            ? null
                            : () async {
                                final res = await AppScope.kostOf(context)
                                    .hapusPetaLokasi();
                                if (mounted && res.success) {
                                  setState(() => _mapsLinkCtrl.clear());
                                }
                                _snack(res.message, isError: !res.success);
                              },
                        icon: const Icon(Icons.delete_outline, size: 17),
                        label: const Text('Reset'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.danger,
                          side: const BorderSide(color: Color(0xFFFECACA)),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        const Padding(
          padding: EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Pratinjau Peta di Halaman Penyewa',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.textMuted,
            ),
          ),
        ),
        GoogleMapsEmbedCard(
          linkMaps: previewLink,
          embedUrl: serverEmbed,
          alamat: previewAlamat,
          mapHeight: 220,
          title: 'Hanna Kost Pontianak',
          darkFooterBar: true,
        ),
      ],
    );
  }
}
