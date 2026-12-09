import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/storage/shared_preferences_provider.dart';
import '../features/notices/data/notices_data_providers.dart';
import '../features/notices/domain/notices_repository.dart';
import 'app.dart';

const supportedLocales = [Locale('en'), Locale('bn')];

/// The composition root: the only place that wires the data layer to the
/// abstractions the rest of the app depends on.
List<Override> appOverrides(SharedPreferences prefs) => [
  sharedPreferencesProvider.overrideWithValue(prefs),
  noticesRepositoryProvider.overrideWith(
    (ref) => ref.watch(noticesRepositoryImplProvider),
  ),
];

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];
  await initializeDateFormatting();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    EasyLocalization(
      supportedLocales: supportedLocales,
      path: 'assets/translations',
      fallbackLocale: supportedLocales.first,
      child: ProviderScope(
        overrides: appOverrides(prefs),
        // Errors are shown with a Retry button; no silent automatic retries.
        retry: (_, _) => null,
        child: const NoticeApp(),
      ),
    ),
  );
}
