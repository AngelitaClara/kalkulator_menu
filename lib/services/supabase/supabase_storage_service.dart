import 'dart:io';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseStorageService {
  late SupabaseClient _supabaseClient;
  static const String bucketName = 'menu-images';

  SupabaseStorageService() {
    _supabaseClient = Supabase.instance.client;
  }

  // Upload image file
  Future<String?> uploadMenuImage(File imageFile, String menuItemId) async {
    try {
      final fileName =
          '${menuItemId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await _supabaseClient.storage
          .from(bucketName)
          .upload(
            fileName,
            imageFile,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      // Get public URL
      final publicUrl = _supabaseClient.storage
          .from(bucketName)
          .getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  Future<String?> uploadMenuImageBytes(
    Uint8List imageBytes,
    String menuItemId,
  ) async {
    try {
      final fileName =
          '${menuItemId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await _supabaseClient.storage
          .from(bucketName)
          .uploadBinary(
            fileName,
            imageBytes,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
              contentType: 'image/jpeg',
            ),
          );

      return _supabaseClient.storage.from(bucketName).getPublicUrl(fileName);
    } catch (e) {
      print('Error uploading image bytes: $e');
      return null;
    }
  }

  // Delete image file
  Future<bool> deleteMenuImage(String imageUrl) async {
    try {
      // Extract file name from URL
      final uri = Uri.parse(imageUrl);
      final fileName = uri.pathSegments.last;

      await _supabaseClient.storage.from(bucketName).remove([fileName]);
      return true;
    } catch (e) {
      print('Error deleting image: $e');
      return false;
    }
  }

  // Get public URL
  String getPublicUrl(String fileName) {
    return _supabaseClient.storage.from(bucketName).getPublicUrl(fileName);
  }

  // List all files in bucket
  Future<List<FileObject>> listImages() async {
    try {
      final files = await _supabaseClient.storage.from(bucketName).list();
      return files;
    } catch (e) {
      print('Error listing images: $e');
      return [];
    }
  }
}
