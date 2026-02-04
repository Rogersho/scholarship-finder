import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/announcement_model.dart';

class AnnouncementRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get all announcements
  Future<List<AnnouncementModel>> getAllAnnouncements() async {
    try {
      final response = await _supabase
          .from('announcements')
          .select()
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => AnnouncementModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch announcements: $e');
    }
  }

  /// Get recent announcements (limit)
  Future<List<AnnouncementModel>> getRecentAnnouncements({
    int limit = 5,
  }) async {
    try {
      final response = await _supabase
          .from('announcements')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);

      return (response as List)
          .map((json) => AnnouncementModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch recent announcements: $e');
    }
  }

  /// Create announcement (Admin only)
  Future<AnnouncementModel> createAnnouncement({
    required String title,
    required String content,
  }) async {
    try {
      final response = await _supabase
          .from('announcements')
          .insert({'title': title, 'content': content})
          .select()
          .single();

      return AnnouncementModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create announcement: $e');
    }
  }

  /// Update announcement (Admin only)
  Future<void> updateAnnouncement({
    required String id,
    required String title,
    required String content,
  }) async {
    try {
      await _supabase
          .from('announcements')
          .update({'title': title, 'content': content})
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to update announcement: $e');
    }
  }

  /// Delete announcement (Admin only)
  Future<void> deleteAnnouncement(String id) async {
    try {
      await _supabase.from('announcements').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete announcement: $e');
    }
  }

  /// Get announcement by ID
  Future<AnnouncementModel> getAnnouncementById(String id) async {
    try {
      final response = await _supabase
          .from('announcements')
          .select()
          .eq('id', id)
          .single();

      return AnnouncementModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch announcement: $e');
    }
  }
}
