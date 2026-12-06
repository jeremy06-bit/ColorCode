import 'dart:convert';
import 'dart:js_interop';
import 'package:image_picker/image_picker.dart';

/// Defined in web/index.html (see step 20.2).
@JS('colorcodeOcr')
external JSPromise<JSString> colorcodeOcr(JSString dataUrl);

Future<String> recognizeLabelText(XFile file) async {
  final bytes = await file.readAsBytes();
  final dataUrl = 'data:image/jpeg;base64,${base64Encode(bytes)}';
  final result = await colorcodeOcr(dataUrl.toJS).toDart;
  return result.toDart;
}