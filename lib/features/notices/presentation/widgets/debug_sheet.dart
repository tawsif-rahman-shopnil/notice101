import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/debug_switches.dart';
import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/app_tokens.dart';
import '../controllers/notices_controller.dart';
import 'notice_snackbars.dart';

Future<void> showDebugSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const DebugSheet(),
  );
}

/// Lets a reviewer trigger the error, empty and rollback states on demand.
class DebugSheet extends ConsumerWidget {
  const DebugSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final switches = ref.watch(debugSwitchesProvider);
    final notifier = ref.read(debugSwitchesProvider.notifier);
    final spacing = context.spacing;

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              LocaleKeys.debug_title.tr(),
              style: context.textStyles.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: spacing.xs),
            Text(
              LocaleKeys.debug_subtitle.tr(),
              style: context.textStyles.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            SizedBox(height: spacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(LocaleKeys.debug_failNextLoad.tr()),
              subtitle: Text(LocaleKeys.debug_failNextLoadHint.tr()),
              value: switches.failNextLoad,
              onChanged: notifier.setFailNextLoad,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(LocaleKeys.debug_failNextSave.tr()),
              subtitle: Text(LocaleKeys.debug_failNextSaveHint.tr()),
              value: switches.failNextSave,
              onChanged: notifier.setFailNextSave,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(LocaleKeys.debug_serveEmpty.tr()),
              subtitle: Text(LocaleKeys.debug_serveEmptyHint.tr()),
              value: switches.serveEmpty,
              onChanged: notifier.setServeEmpty,
            ),
            SizedBox(height: spacing.md),
            FilledButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(LocaleKeys.debug_reload.tr()),
              onPressed: () {
                Navigator.of(context).pop();
                ref
                    .read(noticesControllerProvider.notifier)
                    .reloadFromScratch();
              },
            ),
            SizedBox(height: spacing.sm),
            OutlinedButton.icon(
              icon: const Icon(Icons.restart_alt),
              label: Text(LocaleKeys.debug_reset.tr()),
              onPressed: () {
                final messenger = ScaffoldMessenger.of(context);
                Navigator.of(context).pop();
                ref.read(noticesControllerProvider.notifier).resetDemoData();
                showNoticeSnackBar(
                  messenger,
                  message: LocaleKeys.debug_resetDone.tr(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
