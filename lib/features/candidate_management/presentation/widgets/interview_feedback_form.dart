import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/recruiting_data.dart';
import '../../domain/failures/candidate_repository_exception.dart';
import '../providers/candidate_management_providers.dart';
import 'candidate_dialog_support.dart';

/// Feedback editor for one stage; it creates the stage's single feedback or
/// edits the one already saved.
class InterviewFeedbackForm extends ConsumerStatefulWidget {
  const InterviewFeedbackForm({
    super.key,
    required this.candidate,
    required this.stage,
    required this.onSaved,
    this.existing,
    this.inline = false,
    this.onCancel,
  });

  final Candidate candidate;
  final HiringStage stage;
  final InterviewRecord? existing;
  final VoidCallback onSaved;
  final bool inline;
  final VoidCallback? onCancel;

  @override
  ConsumerState<InterviewFeedbackForm> createState() =>
      InterviewFeedbackFormState();
}

class InterviewFeedbackFormState extends ConsumerState<InterviewFeedbackForm> {
  late final TextEditingController _notes;
  late FeedbackDecision? _decision;
  DateTime? _scheduledAt;
  late bool _feedbackSharedWithCandidate;
  late final DateTime _initialDate;
  late DateTime _recordedAt;
  bool _saving = false;
  bool _allowClose = false;
  bool _confirmingClose = false;
  String? _saveError;

  bool get _effectiveShared =>
      _decision != null &&
      _decision != FeedbackDecision.pending &&
      _feedbackSharedWithCandidate;

  bool get _dirty =>
      _scheduledAt != widget.existing?.scheduledAt?.toLocal() ||
      _notes.text != (widget.existing?.notes ?? '') ||
      _decision != (widget.existing?.decision ?? FeedbackDecision.pending) ||
      _effectiveShared !=
          (widget.existing?.feedbackSharedWithCandidate ?? false) ||
      !DateUtils.isSameDay(_recordedAt, _initialDate);

  @override
  void initState() {
    super.initState();
    _notes = TextEditingController(text: widget.existing?.notes ?? '');
    _decision = widget.stage.id == 'new'
        ? FeedbackDecision.pending
        : widget.existing?.decision ?? FeedbackDecision.pending;
    _scheduledAt = widget.existing?.scheduledAt?.toLocal();
    _feedbackSharedWithCandidate =
        widget.existing?.feedbackSharedWithCandidate ?? false;
    final baseDate = (widget.existing?.createdAt ?? DateTime.now()).toLocal();
    _initialDate = DateUtils.dateOnly(baseDate);
    _recordedAt = _initialDate;
    _notes.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  Future<bool> confirmLeave() async {
    if (_saving || _confirmingClose) return false;
    if (!_dirty) return true;
    _confirmingClose = true;
    final discard = await confirmDiscardChanges(context);
    _confirmingClose = false;
    return mounted && discard;
  }

  Future<void> _cancel() async {
    if (!widget.inline) return requestClose();
    if (await confirmLeave()) widget.onCancel?.call();
  }

  Future<void> _pickDate() async {
    if (_saving) return;
    final now = DateTime.now();
    final appointment = widget.stage.isInterview ? _scheduledAt : null;
    final localization = AppLocalizations.of(context);
    final picked = await showDatePicker(
      context: context,
      initialDate: appointment ?? _recordedAt,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
      helpText: widget.stage.isInterview
          ? localization.candidateFeedbackDate
          : localization.candidateEvaluationDate,
    );
    if (picked == null ||
        !mounted ||
        DateUtils.isSameDay(picked, appointment ?? _recordedAt)) {
      return;
    }
    setState(() {
      if (appointment == null) {
        _recordedAt = DateUtils.dateOnly(picked);
      } else {
        _scheduledAt = _withTime(picked, TimeOfDay.fromDateTime(appointment));
      }
    });
  }

  Future<void> requestClose() async {
    if (_saving || _confirmingClose) return;
    if (_dirty) {
      _confirmingClose = true;
      final discard = await confirmDiscardChanges(context);
      _confirmingClose = false;
      if (!discard || !mounted) return;
    }
    setState(() => _allowClose = true);
    await WidgetsBinding.instance.endOfFrame;
    if (mounted) Navigator.of(context).pop(false);
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isInterview = widget.stage.isInterview;
    final isCvReview = widget.stage.id == 'new';
    final material = MaterialLocalizations.of(context);
    final appointment = isInterview ? _scheduledAt : null;
    final formattedDate = material.formatMediumDate(appointment ?? _recordedAt);
    final dateLabel = isInterview
        ? localization.candidateFeedbackDate
        : localization.candidateEvaluationDate;
    final categoryLabel = isInterview
        ? localization.candidateInterviewStep
        : localization.candidateStageEvaluation;
    final categoryIcon = isInterview
        ? Icons.record_voice_over_outlined
        : Icons.fact_check_outlined;
    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (!widget.inline)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        categoryIcon,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        categoryLabel,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    localizedStageName(localization, widget.stage),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.candidate.fullName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  key: const Key('feedback-date'),
                  onPressed: _saving ? null : _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text('$dateLabel · $formattedDate'),
                ),
                if (isInterview)
                  TextButton.icon(
                    key: const Key('interview-time'),
                    onPressed: _saving ? null : _pickTime,
                    icon: const Icon(Icons.schedule, size: 18),
                    label: Text(
                      appointment == null
                          ? localization.candidateInterviewTimeOptional
                          : material.formatTimeOfDay(
                              TimeOfDay.fromDateTime(appointment),
                            ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (isInterview)
          DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFF4F7FC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.6),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Wrap(
                spacing: 12,
                runSpacing: 10,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    localization.candidateOverallDecision,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  for (final (decision, icon, color) in const [
                    (
                      FeedbackDecision.positive,
                      Icons.check_circle_outline,
                      Color(0xFF1E8E3E),
                    ),
                    (
                      FeedbackDecision.pending,
                      Icons.hourglass_top_rounded,
                      Color(0xFF5F6B7A),
                    ),
                    (
                      FeedbackDecision.negative,
                      Icons.cancel_outlined,
                      Color(0xFFD93025),
                    ),
                  ])
                    ChoiceChip(
                      key: ValueKey('feedback-decision-${decision.name}'),
                      avatar: Icon(
                        icon,
                        size: 18,
                        color: _decision == decision
                            ? color
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      selectedColor: color.withValues(alpha: 0.16),
                      label: Text(
                        localizedDecision(localization, decision),
                        style: TextStyle(
                          color: _decision == decision ? color : null,
                          fontWeight: _decision == decision
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      selected: _decision == decision,
                      onSelected: _saving
                          ? null
                          : (_) => setState(() {
                              if (_decision != decision) {
                                _feedbackSharedWithCandidate = false;
                              }
                              _decision = decision;
                            }),
                    ),
                  if (_decision != FeedbackDecision.pending)
                    FilterChip(
                      key: const Key('feedback-shared-with-candidate'),
                      selected: _feedbackSharedWithCandidate,
                      onSelected: _saving
                          ? null
                          : (value) => setState(
                              () => _feedbackSharedWithCandidate = value,
                            ),
                      label: Text(
                        localization.candidateFeedbackSentToCandidate,
                      ),
                    ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        SizedBox(
          height: 240,
          child: _FeedbackAttention(
            active:
                widget.inline &&
                (widget.existing?.notes.trim().isEmpty ?? true) &&
                _notes.text.isEmpty,
            child: TextField(
              key: const Key('feedback-notes'),
              controller: _notes,
              readOnly: _saving,
              expands: true,
              minLines: null,
              maxLines: null,
              textAlignVertical: TextAlignVertical.top,
              decoration: InputDecoration(
                labelText: isCvReview
                    ? localization.candidateCvNotesOptional
                    : localization.candidateFeedbackNotes,
                hintText: isCvReview
                    ? null
                    : isInterview
                    ? localization.candidateFeedbackNotes
                    : localization.candidateEvaluationNotes,
                alignLabelWithHint: true,
              ),
            ),
          ),
        ),
      ],
    );
    return PopScope<bool>(
      canPop: widget.inline || _allowClose || (!_dirty && !_saving),
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !widget.inline) requestClose();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.inline)
            fields
          else
            Flexible(child: SingleChildScrollView(child: fields)),
          const SizedBox(height: 12),
          if (_saveError case final message?) ...[
            Semantics(
              liveRegion: true,
              child: Text(
                message,
                key: const Key('feedback-save-error'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                key: const Key('feedback-cancel'),
                onPressed: _saving ? null : _cancel,
                child: Text(localization.candidateCancel),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                key: const Key('feedback-save'),
                onPressed: _saving || !_dirty ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check, size: 18),
                label: Text(
                  isCvReview
                      ? localization.candidateCvNotesSave
                      : localization.candidateFeedbackSave,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_scheduledAt ?? DateTime.now()),
    );
    if (time != null && mounted) {
      setState(
        () => _scheduledAt = _withTime(_scheduledAt ?? _recordedAt, time),
      );
    }
  }

  DateTime _withTime(DateTime date, TimeOfDay time) =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  Future<void> _save() async {
    final decision = _decision;
    if (decision == null) return;
    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ref
          .read(candidateManagementControllerProvider.notifier)
          .saveFeedback(
            widget.candidate.id,
            stageId: widget.stage.id,
            decision: decision,
            notes: _notes.text.trim(),
            recordedAt: DateTime.utc(
              _recordedAt.year,
              _recordedAt.month,
              _recordedAt.day,
              12,
            ),
            feedbackSharedWithCandidate: _effectiveShared,
            scheduledAt: _scheduledAt,
          );
      if (!mounted) return;
      setState(() => _allowClose = true);
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) widget.onSaved();
    } on CandidateRepositoryException catch (error) {
      if (mounted) {
        setState(() {
          _saveError = candidateRepositoryErrorMessage(
            AppLocalizations.of(context),
            error,
          );
        });
      }
    } on Exception {
      if (mounted) {
        setState(() {
          _saveError = AppLocalizations.of(context).candidateActionFailed;
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

/// A short border pulse draws attention to an untouched field without hiding it.
class _FeedbackAttention extends StatefulWidget {
  const _FeedbackAttention({required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  State<_FeedbackAttention> createState() => _FeedbackAttentionState();
}

class _FeedbackAttentionState extends State<_FeedbackAttention>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.active && !MediaQuery.disableAnimationsOf(context)) {
      _pulse.repeat(reverse: true, count: 3);
    } else {
      _pulse.stop();
    }
  }

  @override
  void didUpdateWidget(covariant _FeedbackAttention oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.active) _pulse.stop();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _pulse,
    child: widget.child,
    builder: (context, child) => DecoratedBox(
      key: const Key('feedback-attention'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          width: 2,
          color: widget.active
              ? Theme.of(context).colorScheme.primary
                    .withValues(alpha: 0.25 + _pulse.value * 0.65)
              : Colors.transparent,
        ),
      ),
      child: child,
    ),
  );
}
