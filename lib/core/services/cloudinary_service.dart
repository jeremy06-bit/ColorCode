import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:image_picker/image_picker.dart';
import '../config/cloudinary_config.dart';

class CloudinaryService {
  CloudinaryService._();
  static final instance = CloudinaryService._();

  final _cloudinary = CloudinaryPublic(
    CloudinaryConfig.cloudName,
    CloudinaryConfig.uploadPreset,
    cache: false,
  );

  /// Uploads an image and returns its https URL. Store that string in Firestore.
  Future<String> uploadImage(XFile file, {String folder = 'colorcode'}) async {
    final bytes = await file.readAsBytes(); // works on Web and Android
    final res = await _cloudinary.uploadFile(
      CloudinaryFile.fromBytesData(
        bytes,
        identifier: file.name,
        folder: folder,
        resourceType: CloudinaryResourceType.Image,
      ),
    );
    return res.secureUrl;
  }
}