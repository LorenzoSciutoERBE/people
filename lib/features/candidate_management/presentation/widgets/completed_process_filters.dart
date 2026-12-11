import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/recruiting_data.dart';
import '../providers/candidate_list_filter_provider.dart';

class CompletedProcessFilters extends ConsumerWidget {
  const CompletedProcessFilters({super.key, required this.stages});

  final List<HiringStage> stages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context);
    final outcomes = ref.watch(candidateOutcomeFilterProvider);
    final notifier = ref.read(candidateOutcomeFilterProvider.notifier);
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        FilterChip(
          key: const Key('show-hired-candidates'),
          label: Text(localization.candidatesShowHired),
          selected: outcomes.contains(TerminalOutcome.hired),
          onSelected: (visible) => notifier.setVisible(
            TerminalOutcome.hired,
            visible,
            stages: stages,
          ),
        ),
        FilterChip(
          key: const Key('show-rejected-candidates'),
          label: Text(localization.candidatesShowRejected),
          selected: outcomes.contains(TerminalOutcome.rejected),
          onSelected: (visible) => notifier.setVisible(
            TerminalOutcome.rejected,
            visible,
            stages: stages,
          ),
        ),
      ],
    );
  }
}
