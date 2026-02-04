import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';

final storageServiceProvider = Provider((ref) => StorageService());

class StorageService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Upload file to scholarship-images bucket (File)
  Future<String> uploadScholarshipImage(File file, String fileName) async {
    try {
      final path =
          'scholarships/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      await _supabase.storage.from('scholarship-images').upload(path, file);
      return _getPublicUrl('scholarship-images', path);
    } catch (e) {
      throw Exception('Failed to upload scholarship image: $e');
    }
  }

  /// Upload bytes to scholarship-images bucket (Web)
  Future<String> uploadScholarshipImageBytes(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      final path =
          'scholarships/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      await _supabase.storage
          .from('scholarship-images')
          .uploadBinary(path, bytes);
      return _getPublicUrl('scholarship-images', path);
    } catch (e) {
      throw Exception('Failed to upload scholarship image bytes: $e');
    }
  }

  /// Upload file to application-files bucket
  Future<String> uploadApplicationFile(File file, String fileName) async {
    try {
      final path =
          'applications/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      await _supabase.storage.from('application-files').upload(path, file);
      return _getPublicUrl('application-files', path);
    } catch (e) {
      throw Exception('Failed to upload application file: $e');
    }
  }

  /// Upload bytes to application-files bucket (Web)
  Future<String> uploadApplicationFileBytes(
    Uint8List bytes,
    String fileName,
  ) async {
    try {
      final path =
          'applications/${DateTime.now().millisecondsSinceEpoch}_$fileName';
      await _supabase.storage
          .from('application-files')
          .uploadBinary(path, bytes);
      return _getPublicUrl('application-files', path);
    } catch (e) {
      throw Exception('Failed to upload application file bytes: $e');
    }
  }

  /// Delete file from storage
  Future<void> deleteFile(String bucketName, String path) async {
    try {
      await _supabase.storage.from(bucketName).remove([path]);
    } catch (e) {
      throw Exception('Failed to delete file: $e');
    }
  }

  /// Upload multiple application files (PlatformFile to support Web & Mobile)
  Future<List<String>> uploadMultipleApplicationFiles(
    List<PlatformFile> files,
  ) async {
    final urls = <String>[];
    for (final file in files) {
      if (file.bytes != null) {
        final url = await uploadApplicationFileBytes(file.bytes!, file.name);
        urls.add(url);
      } else if (file.path != null) {
        final url = await uploadApplicationFile(File(file.path!), file.name);
        urls.add(url);
      }
    }
    return urls;
  }

  /// Get signed URL for private bucket
  Future<String> getSignedUrl(String bucket, String path) async {
    try {
      return await _supabase.storage
          .from(bucket)
          .createSignedUrl(path, 60 * 60); // 1 hour validity
    } catch (e) {
      throw Exception('Failed to get signed URL: $e');
    }
  }

  /// Helper to get public URL
  String _getPublicUrl(String bucket, String path) {
    return _supabase.storage.from(bucket).getPublicUrl(path);
  }
}
