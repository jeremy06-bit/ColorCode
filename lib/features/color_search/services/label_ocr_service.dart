export 'label_ocr_stub.dart'
    if (dart.library.js_interop) 'label_ocr_web.dart'
    if (dart.library.io) 'label_ocr_mobile.dart';