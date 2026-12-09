import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_mode_controller.dart';
import 'debug_sheet.dart';

sealed class _MenuChoice {
  const _MenuChoice();
}

final class _LanguageChoice extends _MenuChoice {
  const _LanguageChoice(this.locale);
  final Locale locale;
}

final class _ThemeChoice extends _MenuChoice {
  const _ThemeChoice(this.mode);
  final ThemeMode mode;
}

final class _DebugChoice extends _MenuChoice {
  const _DebugChoice();
}

/// Language, theme and (outside release builds) the debug tools.
class SettingsMenu extends ConsumerWidget {
  const SettingsMenu({super.key});

  static const _languages = [
    (Locale('en'), LocaleKeys.settings_english),
    (Locale('bn'), LocaleKeys.settings_bangla),
  ];

  static const _themes = [
    (ThemeMode.system, LocaleKeys.settings_system),
    (ThemeMode.light, LocaleKeys.settings_light),
    (ThemeMode.dark, LocaleKeys.settings_dark),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final current = context.locale;

    PopupMenuItem<_MenuChoice> header(String key) => PopupMenuItem(
      enabled: false,
      height: 32,
      child: Text(key.tr(), style: Theme.of(context).textTheme.labelMedium),
    );

    return PopupMenuButton<_MenuChoice>(
      tooltip: LocaleKeys.settings_menu.tr(),
      icon: const Icon(Icons.more_vert),
      onSelected: (choice) => switch (choice) {
        _LanguageChoice(:final locale) => context.setLocale(locale),
        _ThemeChoice(:final mode) =>
          ref.read(themeModeControllerProvider.notifier).set(mode),
        _DebugChoice() => showDebugSheet(context),
      },
      itemBuilder: (context) => [
        header(LocaleKeys.settings_language),
        for (final (locale, key) in _languages)
          CheckedPopupMenuItem(
            value: _LanguageChoice(locale),
            checked: current.languageCode == locale.languageCode,
            child: Text(key.tr()),
          ),
        const PopupMenuDivider(),
        header(LocaleKeys.settings_theme),
        for (final (mode, key) in _themes)
          CheckedPopupMenuItem(
            value: _ThemeChoice(mode),
            checked: themeMode == mode,
            child: Text(key.tr()),
          ),
        if (!kReleaseMode) ...[
          const PopupMenuDivider(),
          PopupMenuItem(
            value: const _DebugChoice(),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.bug_report_outlined),
              title: Text(LocaleKeys.settings_debug.tr()),
            ),
          ),
        ],
      ],
    );
  }
}
