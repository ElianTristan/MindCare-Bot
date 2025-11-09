import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfilePhotoService {
  static const _key = 'profile_photo_path';
  final _picker = ImagePicker();

  Future<File?> pickFromGallery() async {
    final x =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (x == null) return null;
    return File(x.path);
  }

  Future<void> savePath(String path) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, path);
  }

  Future<String?> loadPath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }
}
