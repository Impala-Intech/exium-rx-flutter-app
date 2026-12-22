import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:material_ui/material_ui.dart';

class DoctorDetails extends StatelessWidget {
  const DoctorDetails({
    super.key,
    required this.doctor,
    required this.onOpenRxHistory,
  });

  final DoctorEntity doctor;
  final VoidCallback onOpenRxHistory;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final details = {
      'Master ID': doctor.masterId,
      'Chamber ID': doctor.childId,
      'Degrees': doctor.degrees,
      'Speciality': doctor.speciality,
      'Chamber': doctor.chamber,
      'Mobile': doctor.mobile,
    };

    return Column(
      children: [
        for (final MapEntry(key: label, :value) in details.entries)
          if (value != null && value.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 5,
                    child: Text(value, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton.icon(
          onPressed: onOpenRxHistory,
          icon: const Icon(Icons.receipt_long_outlined, size: 20),
          label: const Text('Rx history'),
        ),
      ],
    );
  }
}
