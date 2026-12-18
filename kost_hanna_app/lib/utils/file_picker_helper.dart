import 'dart:typed_data';
import 'file_picker_stub.dart'
    if (dart.library.js_interop) 'file_picker_web.dart' as impl;

class PickedFileData {
  final String name;
  final Uint8List bytes;

  PickedFileData({required this.name, required this.bytes});
}

Future<PickedFileData?> pickLocalFile({String accept = 'image/*'}) {
  return impl.pickLocalFileImpl(accept: accept);
}
