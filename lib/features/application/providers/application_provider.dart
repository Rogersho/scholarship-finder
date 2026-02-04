import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/application_repository.dart';
import '../data/models/application_model.dart';

final applicationRepositoryProvider = Provider<ApplicationRepository>((ref) {
  return ApplicationRepository();
});

final allApplicationsProvider = FutureProvider<List<ApplicationModel>>((
  ref,
) async {
  final repository = ref.watch(applicationRepositoryProvider);
  return await repository.getAllApplications();
});

final scholarshipApplicationsProvider =
    FutureProvider.family<List<ApplicationModel>, String>((
      ref,
      scholarshipId,
    ) async {
      final repository = ref.watch(applicationRepositoryProvider);
      return await repository.getApplicationsByScholarship(scholarshipId);
    });

final applicationsByStatusProvider =
    FutureProvider.family<List<ApplicationModel>, ApplicationStatus>((
      ref,
      status,
    ) async {
      final repository = ref.watch(applicationRepositoryProvider);
      return await repository.getApplicationsByStatus(status);
    });

final applicationDetailProvider =
    FutureProvider.family<ApplicationModel, String>((ref, id) async {
      final repository = ref.watch(applicationRepositoryProvider);
      return await repository.getApplicationById(id);
    });
