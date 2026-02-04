import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/scholarship_model.dart';

class ScholarshipRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch all scholarships
  Future<List<ScholarshipModel>> getAllScholarships() async {
    try {
      final response = await _supabase
          .from('scholarships')
          .select()
          .order('deadline', ascending: true);

      return (response as List)
          .map((json) => ScholarshipModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch scholarships: $e');
    }
  }

  /// Fetch scholarship by ID
  Future<ScholarshipModel> getScholarshipById(String id) async {
    try {
      final response = await _supabase
          .from('scholarships')
          .select()
          .eq('id', id)
          .single();

      return ScholarshipModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch scholarship: $e');
    }
  }

  /// Create new scholarship (Admin only)
  Future<ScholarshipModel> createScholarship({
    required String title,
    required String description,
    required String eligibility,
    required DateTime deadline,
    required String benefits,
    String? imageUrl,
  }) async {
    try {
      final response = await _supabase
          .from('scholarships')
          .insert({
            'title': title,
            'description': description,
            'eligibility': eligibility,
            'deadline': deadline.toIso8601String(),
            'benefits': benefits,
            'image_url': imageUrl,
          })
          .select()
          .single();

      return ScholarshipModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to create scholarship: $e');
    }
  }

  /// Update scholarship (Admin only)
  Future<ScholarshipModel> updateScholarship({
    required String id,
    String? title,
    String? description,
    String? eligibility,
    DateTime? deadline,
    String? benefits,
    String? imageUrl,
  }) async {
    try {
      final updateData = <String, dynamic>{};
      if (title != null) updateData['title'] = title;
      if (description != null) updateData['description'] = description;
      if (eligibility != null) updateData['eligibility'] = eligibility;
      if (deadline != null) updateData['deadline'] = deadline.toIso8601String();
      if (benefits != null) updateData['benefits'] = benefits;
      if (imageUrl != null) updateData['image_url'] = imageUrl;
      updateData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _supabase
          .from('scholarships')
          .update(updateData)
          .eq('id', id)
          .select()
          .single();

      return ScholarshipModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update scholarship: $e');
    }
  }

  /// Delete scholarship (Admin only)
  Future<void> deleteScholarship(String id) async {
    try {
      await _supabase.from('scholarships').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete scholarship: $e');
    }
  }

  /// Search scholarships
  Future<List<ScholarshipModel>> searchScholarships(String query) async {
    try {
      final response = await _supabase
          .from('scholarships')
          .select()
          .or('title.ilike.%$query%,description.ilike.%$query%')
          .order('deadline', ascending: true);

      return (response as List)
          .map((json) => ScholarshipModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to search scholarships: $e');
    }
  }

  /// Get active scholarships (not expired)
  Future<List<ScholarshipModel>> getActiveScholarships() async {
    try {
      final now = DateTime.now().toIso8601String();
      final response = await _supabase
          .from('scholarships')
          .select()
          .gte('deadline', now)
          .order('deadline', ascending: true);

      return (response as List)
          .map((json) => ScholarshipModel.fromJson(json))
          .toList();
    } catch (e) {
      // ignore: avoid_print
      print('Error fetching scholarships: $e');
      throw Exception('Failed to fetch active scholarships: $e');
    }
  }
}
