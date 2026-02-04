import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/scholarship_repository.dart';
import '../data/models/scholarship_model.dart';

final scholarshipRepositoryProvider = Provider<ScholarshipRepository>((ref) {
  return ScholarshipRepository();
});

final scholarshipsProvider = FutureProvider<List<ScholarshipModel>>((
  ref,
) async {
  final repository = ref.watch(scholarshipRepositoryProvider);
  return await repository.getAllScholarships();
});

final activeScholarshipsProvider = FutureProvider<List<ScholarshipModel>>((
  ref,
) async {
  final repository = ref.watch(scholarshipRepositoryProvider);
  return await repository.getActiveScholarships();
});

final scholarshipDetailProvider =
    FutureProvider.family<ScholarshipModel, String>((ref, id) async {
      final repository = ref.watch(scholarshipRepositoryProvider);
      return await repository.getScholarshipById(id);
    });

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchResultsProvider = FutureProvider<List<ScholarshipModel>>((
  ref,
) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) {
    return ref.watch(activeScholarshipsProvider.future);
  }

  final repository = ref.watch(scholarshipRepositoryProvider);
  return await repository.searchScholarships(query);
});
