/// Centralized route path constants.
///
/// Using constants avoids typos and makes refactoring safer.
abstract final class RouteNames {
  // Onboarding
  static const String welcome = '/welcome';
  static const String createMasterPassword = '/create-master-password';
  static const String recoveryKey = '/recovery-key';
  static const String biometricSetup = '/biometric-setup';

  // Authentication
  static const String lock = '/lock';

  // Main
  static const String dashboard = '/dashboard';
  static const String folderExplorer = 'folder/:folderId';
  static const String createRecord = 'create-record/:folderId';
  static const String createFolder = 'create-folder';
  static const String recordDetail = 'record/:recordId';
  static const String search = 'search';
  static const String settings = 'settings';
  static const String changePassword = 'change-password';
  static const String generator = 'generator';
  static const String favorites = 'favorites';
}
