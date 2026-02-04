import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/repositories/announcement_repository.dart';
import '../data/models/announcement_model.dart';

final announcementRepositoryProvider = Provider<AnnouncementRepository>((ref) {
  return AnnouncementRepository();
});

final announcementsProvider = FutureProvider<List<AnnouncementModel>>((
  ref,
) async {
  final repository = ref.watch(announcementRepositoryProvider);
  return await repository.getAllAnnouncements();
});

final recentAnnouncementsProvider = FutureProvider<List<AnnouncementModel>>((
  ref,
) async {
  final repository = ref.watch(announcementRepositoryProvider);
  return await repository.getRecentAnnouncements(limit: 5);
});

final announcementDetailProvider =
    FutureProvider.family<AnnouncementModel, String>((ref, id) async {
      final repository = ref.watch(announcementRepositoryProvider);
      return await repository.getAnnouncementById(id);
    });
