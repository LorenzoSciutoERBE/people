import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/candidate_list_filter.dart';
import '../../domain/entities/recruiting_data.dart';

final candidateListFilterProvider =
    NotifierProvider<CandidateListFilterNotifier, CandidateListFilter>(
      CandidateListFilterNotifier.new,
    );

class CandidateListFilterNotifier extends Notifier<CandidateListFilter> {
  @override
  CandidateListFilter build() => const CandidateListFilter();

  void update(CandidateListFilter Function(CandidateListFilter) change) =>
      state = change(state);

  void reset() => state = CandidateListFilter(sort: state.sort);
}

final candidateRoleFilterProvider =
    NotifierProvider<CandidateRoleFilterNotifier, String?>(
      CandidateRoleFilterNotifier.new,
    );

class CandidateRoleFilterNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String? roleId) => state = roleId;
}

final candidateOutcomeFilterProvider =
    NotifierProvider<CandidateOutcomeFilterNotifier, Set<TerminalOutcome>>(
      CandidateOutcomeFilterNotifier.new,
    );

class CandidateOutcomeFilterNotifier extends Notifier<Set<TerminalOutcome>> {
  @override
  Set<TerminalOutcome> build() => const {TerminalOutcome.active};

  void setVisible(
    TerminalOutcome outcome,
    bool visible, {
    required Iterable<HiringStage> stages,
  }) {
    if (visible) {
      state = {...state, outcome};
    } else {
      state = state.difference({outcome});
      final selectedStageId = ref.read(candidateListFilterProvider).stageId;
      if (stages.any(
        (stage) =>
            stage.id == selectedStageId && stage.terminalOutcome == outcome,
      )) {
        ref
            .read(candidateListFilterProvider.notifier)
            .update((filter) => filter.copyWith(clearStage: true));
      }
    }
  }
}
