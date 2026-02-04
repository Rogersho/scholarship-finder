import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/scholarship/presentation/screens/home_screen.dart';
import '../../features/scholarship/presentation/screens/scholarship_detail_screen.dart';
import '../../features/application/presentation/screens/application_form_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../../features/admin/presentation/screens/manage_scholarship_screen.dart';
import '../../features/admin/presentation/screens/manage_applications_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'detail/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return ScholarshipDetailScreen(scholarshipId: id);
            },
          ),
          GoRoute(
            path: 'apply/:id',
            builder: (context, state) {
              final id = state.pathParameters['id']!;
              return ApplicationFormScreen(scholarshipId: id);
            },
          ),
        ],
      ),
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardScreen(),
        routes: [
          GoRoute(
            path: 'post',
            builder: (context, state) => const ManageScholarshipScreen(),
          ),
          GoRoute(
            path: 'applications',
            builder: (context, state) => const ManageApplicationsScreen(),
          ),
          GoRoute(
            path: 'edit/:id',
            builder: (context, state) {
              final id = state.pathParameters['id'];
              return ManageScholarshipScreen(scholarshipId: id);
            },
          ),
        ],
      ),
    ],
  );
});
