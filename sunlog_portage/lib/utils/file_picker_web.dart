import 'dart:async';
import 'dart:convert';
import 'dart:html' as html;
import 'file_picker_helper.dart';

Future<FilePickerResult?> pickFileImplementation({
  List<String>? allowedExtensions,
}) async {
  final completer = Completer<FilePickerResult?>();
  
  final uploadInput = html.FileUploadInputElement();
  
  if (allowedExtensions != null) {
    uploadInput.accept = allowedExtensions.map((ext) => '.$ext').join(',');
  } else {
    uploadInput.accept = '.pdf,.jpg,.jpeg,.png,.docx,.doc';
  }
  
  uploadInput.onChange.listen((e) async {
    final files = uploadInput.files;
    if (files?.isEmpty ?? true) {
      completer.complete(null);
      return;
    }

    final file = files!.first;
    final reader = html.FileReader();
    
    reader.onLoadEnd.listen((e) {
      final result = reader.result as String;
      final bytes = base64Decode(result.split(',')[1]);
      
      completer.complete(FilePickerResult(
        name: file.name,
        bytes: bytes,
        mimeType: file.type,
      ));
    });
    
    reader.readAsDataUrl(file);
  });
  
  uploadInput.click();
  return completer.future;
}

void downloadFileImplementation(String filename, String dataUrl) {
  html.AnchorElement(href: dataUrl)
    ..setAttribute('download', filename)
    ..click();
}