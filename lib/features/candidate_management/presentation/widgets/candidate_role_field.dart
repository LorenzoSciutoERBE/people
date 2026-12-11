import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/recruiting_data.dart';
import '../providers/candidate_list_filter_provider.dart';

class CandidateRoleField extends StatelessWidget {
  const CandidateRoleField({
    super.key,
    required this.roles,
    required this.value,
    required this.onChanged,
    this.assignedRoleId,
  });

  final List<RecruitingRole> roles;
  final String? value;
  final String? assignedRoleId;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    final assignableRoles = roles
        .where((role) => role.isOpen || role.id == assignedRoleId)
        .toList(growable: false);
    return _RoleDropdown(
      label: localization.candidateRoleLabel,
      emptyLabel: localization.candidateRoleUnassigned,
      roles: assignableRoles,
      value: value,
      onChanged: onChanged,
    );
  }
}

class CandidateRoleFilter extends ConsumerWidget {
  const CandidateRoleFilter({super.key, required this.roles});

  final List<RecruitingRole> roles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localization = AppLocalizations.of(context);
    return SizedBox(
      width: 220,
      child: _RoleDropdown(
        label: localization.candidateRoleFilterLabel,
        emptyLabel: localization.candidateRoleAll,
        roles: roles,
        value: ref.watch(candidateRoleFilterProvider),
        onChanged: ref.read(candidateRoleFilterProvider.notifier).select,
      ),
    );
  }
}

class _RoleDropdown extends StatelessWidget {
  const _RoleDropdown({
    required this.label,
    required this.emptyLabel,
    required this.roles,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String emptyLabel;
  final List<RecruitingRole> roles;
  final String? value;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context);
    return InputDecorator(
      decoration: InputDecoration(labelText: label, enabled: onChanged != null),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: roles.any((role) => role.id == value) ? value : '',
          isDense: true,
          isExpanded: true,
          items: [
            DropdownMenuItem(value: '', child: Text(emptyLabel)),
            for (final role in roles)
              DropdownMenuItem(
                value: role.id,
                child: Text(
                  role.isOpen
                      ? role.name
                      : localization.candidateRoleClosedLabel(role.name),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: onChanged == null
              ? null
              : (id) => onChanged!(id == '' ? null : id),
        ),
      ),
    );
  }
}
