class BuildConfig {
  // Terminaldan --dart-define=IS_ADMIN=true deb yozilsa, bu true bo'ladi.
  // Aks holda (default) false bo'ladi (Landing page).
  static const bool isAdmin = bool.fromEnvironment('IS_ADMIN', defaultValue: false);
}