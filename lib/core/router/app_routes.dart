/// Centralized route paths & names — referenced by the router and by
/// navigation calls across features.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const login = '/login';
  static const signup = '/signup';
  static const home = '/home';
  static const community = '/community';

  /// Chat for a specific DM/channel: `/chat/:id`.
  static const chat = '/chat';
  static String chatWith(String id) => '/chat/$id';
}
