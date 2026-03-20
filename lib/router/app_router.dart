import 'package:go_router/go_router.dart';
import '../screens/landing/landing_screen.dart';
import '../screens/gallery/gallery_screen.dart';
import '../screens/detail/detail_screen.dart';
import '../screens/admin/admin_screen.dart';

class AppRouter {
  AppRouter._();

  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const LandingScreen(),
      ),
      GoRoute(
        path: '/gallery',
        builder: (context, state) => const GalleryScreen(),
      ),
      GoRoute(
        path: '/gallery/:postId',
        builder: (context, state) =>
            DetailScreen(postId: state.pathParameters['postId']!),
      ),
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminScreen(),
      ),
    ],
  );
}
