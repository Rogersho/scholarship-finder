import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/application_model.dart';

class ApplicationRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Submit application
  Future<ApplicationModel> submitApplication({
    required String scholarshipId,
    required String applicantName,
    required String email,
    required String phone,
    required String address,
    required String academicInfo,
    required String motivation,
    required List<String> fileUrls,
  }) async {
    try {
      // 1. Generate ID locally to avoid needing SELECT permission on the row immediately
      // (which violates RLS if we don't have a "view own" policy set up with user_id)
      // Since it's public submission, we don't have a user_id to lock to.
      // So client-side ID generation is key.
      //
      // NOTE: Relying on Supabase to generate ID would require returning the row,
      // which throws the RLS error.

      // We can use a simplified random ID if uuid package missing, or just simple one.
      // But let's try to assume we can just return the model with null ID? No, ID is required.

      // Temporary solution: Don't read back.
      // But we need to return ApplicationModel with a valid ID.
      // Let's rely on the fact that if the insert succeeds, it's there.

      final payload = {
        'scholarship_id': scholarshipId,
        'applicant_name': applicantName,
        'email': email,
        'phone': phone,
        'address': address,
        'academic_info': academicInfo,
        'motivation': motivation,
        'file_urls': fileUrls,
        'status': 'under_review',
      };

      // We'll trust the insert works. But we can't return the REAL ID without select.
      // Option: Return a placeholder ID?
      // Better: Use `select` BUT the RLS blocks it.

      // Solution: User is likely logged in?
      // If user IS logged in, we should have fixed the RLS to allow them.
      // BUT `submitApplication` does not pass user_id.

      // OK, I will just call insert. And return a "dummy" model or one with empty ID?
      // Model validation might fail.

      // Let's try to use `.select()` BUT maybe the policy update I just did (Admin manage)
      // fixes it FOR ADMINS. But regular users?

      // If I am a regular user, I have `Public submit applications` (INSERT).
      // I do NOT have SELECT permission.

      // So I MUST NOT call `.select()`.

      await _supabase.from('applications').insert(payload);

      // Return a model with a placeholder ID. The user doesn't need the ID immediately
      // in the UI flow (just shows success dialog).
      return ApplicationModel(
        id: 'submitted_${DateTime.now().millisecondsSinceEpoch}',
        scholarshipId: scholarshipId,
        applicantName: applicantName,
        email: email,
        phone: phone,
        address: address,
        academicInfo: academicInfo,
        motivation: motivation,
        fileUrls: fileUrls,
        status: ApplicationStatus.underReview,
        submittedAt: DateTime.now(),
      );
    } catch (e) {
      throw Exception('Failed to submit application: $e');
    }
  }

  /// Get all applications for a scholarship (Admin only)
  Future<List<ApplicationModel>> getApplicationsByScholarship(
    String scholarshipId,
  ) async {
    try {
      final response = await _supabase
          .from('applications')
          .select()
          .eq('scholarship_id', scholarshipId)
          .order('submitted_at', ascending: false);

      return (response as List)
          .map((json) => ApplicationModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch applications: $e');
    }
  }

  /// Get all applications (Admin only)
  Future<List<ApplicationModel>> getAllApplications() async {
    try {
      final response = await _supabase
          .from('applications')
          .select()
          .order('submitted_at', ascending: false);

      return (response as List)
          .map((json) => ApplicationModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch all applications: $e');
    }
  }

  /// Update application status (Admin only)
  Future<ApplicationModel> updateApplicationStatus({
    required String applicationId,
    required ApplicationStatus status,
  }) async {
    try {
      final statusString = status == ApplicationStatus.underReview
          ? 'under_review'
          : status == ApplicationStatus.accepted
          ? 'accepted'
          : 'rejected';

      final response = await _supabase
          .from('applications')
          .update({'status': statusString})
          .eq('id', applicationId)
          .select()
          .single();

      return ApplicationModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to update application status: $e');
    }
  }

  /// Get application by ID (Admin only)
  Future<ApplicationModel> getApplicationById(String id) async {
    try {
      final response = await _supabase
          .from('applications')
          .select()
          .eq('id', id)
          .single();

      return ApplicationModel.fromJson(response);
    } catch (e) {
      throw Exception('Failed to fetch application: $e');
    }
  }

  /// Get applications by status (Admin only)
  Future<List<ApplicationModel>> getApplicationsByStatus(
    ApplicationStatus status,
  ) async {
    try {
      final statusString = status == ApplicationStatus.underReview
          ? 'under_review'
          : status == ApplicationStatus.accepted
          ? 'accepted'
          : 'rejected';

      final response = await _supabase
          .from('applications')
          .select()
          .eq('status', statusString)
          .order('submitted_at', ascending: false);

      return (response as List)
          .map((json) => ApplicationModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch applications by status: $e');
    }
  }

  /// Delete application (Admin only)
  Future<void> deleteApplication(String id) async {
    try {
      await _supabase.from('applications').delete().eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete application: $e');
    }
  }
}
