import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;
import 'file_picker_helper.dart';

Future<PickedFileData?> pickLocalFileImpl({String accept = 'image/*'}) {
  final completer = Completer<PickedFileData?>();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..accept = accept;

  input.onChange.first.then((_) {
    final files = input.files;
    if (files == null || files.length == 0) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }
    final file = files.item(0);
    if (file == null) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }

    final reader = web.FileReader();
    reader.onLoadEnd.first.then((_) {
      final result = reader.result;
      if (result != null && result.isA<JSArrayBuffer>()) {
        final buffer = (result as JSArrayBuffer).toDart;
        final bytes = Uint8List.view(buffer);
        if (!completer.isCompleted) {
          completer.complete(PickedFileData(name: file.name, bytes: bytes));
        }
      } else {
        if (!completer.isCompleted) completer.complete(null);
      }
    });
    reader.readAsArrayBuffer(file);
  });

  input.click();
  return completer.future;
}
