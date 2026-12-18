import 'package:file_picker/file_picker.dart';
import 'file_picker_helper.dart';

/// Implementasi pilih file/foto native untuk Android, iOS, dan Desktop
Future<PickedFileData?> pickLocalFileImpl({String accept = 'image/*'}) async {
  final allowPdf = accept.toLowerCase().contains('pdf');

  final picked = await FilePicker.pickFile(
    type: allowPdf ? FileType.custom : FileType.image,
    allowedExtensions: allowPdf ? ['jpg', 'jpeg', 'png', 'webp', 'pdf'] : null,
  );

  if (picked == null) return null;

  final bytes = await picked.readAsBytes();
  if (bytes.isEmpty) return null;

  return PickedFileData(
    name: picked.name.isNotEmpty ? picked.name : 'upload_file.png',
    bytes: bytes,
  );
}
