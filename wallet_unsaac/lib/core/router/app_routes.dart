/// Único lugar con las rutas de la aplicación.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const register = '/register';
  static const home = '/home';
  static const profile = '/profile';
  static const settings = '/settings';
  static const movement = '/movement/:id';
  static const trash = '/trash';
  static const dashboard = '/dashboard';

  static const splashName = 'splash';
  static const loginName = 'login';
  static const registerName = 'register';
  static const homeName = 'home';
  static const profileName = 'profile';
  static const settingsName = 'settings';
  static const settingsSectionName = 'settings-section';
  static const movementName = 'movement';
  static const trashName = 'trash';
  static const dashboardName = 'dashboard';

  static bool isPublic(String path) =>
      path == splash || path == login || path == register;

  static bool isPrivate(String path) =>
      path == home ||
      path == profile ||
      path == trash ||
      path == dashboard ||
      path == settings ||
      path.startsWith('$settings/') ||
      path.startsWith('/movement/');
}
