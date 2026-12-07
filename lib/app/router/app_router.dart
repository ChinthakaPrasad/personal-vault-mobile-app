import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:personal_vault/app/router/route_names.dart';
import 'package:personal_vault/features/onboarding/presentation/screens/welcome_screen.dart';
import 'package:personal_vault/features/onboarding/presentation/screens/create_master_password_screen.dart';
import 'package:personal_vault/features/onboarding/presentation/screens/biometric_setup_screen.dart';
import 'package:personal_vault/features/onboarding/presentation/screens/recovery_key_screen.dart';
import 'package:personal_vault/features/folders/presentation/screens/create_folder_screen.dart';
import 'package:personal_vault/features/records/presentation/screens/create_record_screen.dart';
import 'package:personal_vault/features/authentication/presentation/screens/lock_screen.dart';
import 'package:personal_vault/features/vault/presentation/screens/vault_dashboard_screen.dart';
import 'package:personal_vault/features/folders/presentation/screens/folder_explorer_screen.dart';
import 'package:personal_vault/features/records/presentation/screens/record_detail_screen.dart';
import 'package:personal_vault/features/search/presentation/screens/search_screen.dart';
import 'package:personal_vault/features/settings/presentation/screens/settings_screen.dart';
import 'package:personal_vault/features/settings/presentation/screens/change_password_screen.dart';
import 'package:personal_vault/features/generator/presentation/screens/generator_screen.dart';
import 'package:personal_vault/features/favorites/presentation/screens/favorites_screen.dart';
import 'package:personal_vault/features/backup/presentation/screens/export_screen.dart';
import 'package:personal_vault/features/backup/presentation/screens/import_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: RouteNames.welcome,
    debugLogDiagnostics: false, // Never log routes in production
    routes: [
      // ── Onboarding ─────────────────────────────────────────────
      GoRoute(
        path: RouteNames.welcome,
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: RouteNames.createMasterPassword,
        name: 'createMasterPassword',
        builder: (context, state) => const CreateMasterPasswordScreen(),
      ),
      GoRoute(
        path: RouteNames.recoveryKey,
        name: 'recoveryKey',
        builder: (context, state) => const RecoveryKeyScreen(),
      ),
      GoRoute(
        path: RouteNames.biometricSetup,
        name: 'biometricSetup',
        builder: (context, state) => const BiometricSetupScreen(),
      ),

      // ── Authentication ─────────────────────────────────────────
      GoRoute(
        path: RouteNames.lock,
        name: 'lock',
        builder: (context, state) => const LockScreen(),
      ),

      // ── Main App ───────────────────────────────────────────────
      GoRoute(
        path: RouteNames.dashboard,
        name: 'dashboard',
        builder: (context, state) => const VaultDashboardScreen(),
        routes: [
          GoRoute(
            path: 'folder/:folderId',
            name: 'folderExplorer',
            builder: (context, state) => FolderExplorerScreen(
              folderId: state.pathParameters['folderId']!,
            ),
          ),
          GoRoute(
            path: 'record/:recordId',
            name: 'recordDetail',
            builder: (context, state) => RecordDetailScreen(
              recordId: state.pathParameters['recordId']!,
            ),
          ),
          GoRoute(
            path: 'create-folder',
            name: 'createFolder',
            builder: (context, state) {
              final parentId = state.uri.queryParameters['parentId'];
              return CreateFolderScreen(parentId: parentId);
            },
          ),
          GoRoute(
            path: 'create-record/:folderId',
            name: 'createRecord',
            builder: (context, state) => CreateRecordScreen(
              folderId: state.pathParameters['folderId']!,
            ),
          ),
          GoRoute(
            path: 'search',
            name: 'search',
            builder: (context, state) => const SearchScreen(),
          ),
          GoRoute(
            path: 'generator',
            name: 'generator',
            builder: (context, state) => const GeneratorScreen(),
          ),
          GoRoute(
            path: 'favorites',
            name: 'favorites',
            builder: (context, state) => const FavoritesScreen(),
          ),
          GoRoute(
            path: 'settings',
            name: 'settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'change-password',
                name: 'changePassword',
                builder: (context, state) => const ChangePasswordScreen(),
              ),
              GoRoute(
                path: 'export-backup',
                name: 'exportBackup',
                builder: (context, state) => const ExportScreen(),
              ),
              GoRoute(
                path: 'import-backup',
                name: 'importBackup',
                builder: (context, state) => const ImportScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.uri}'),
      ),
    ),
  );
});
