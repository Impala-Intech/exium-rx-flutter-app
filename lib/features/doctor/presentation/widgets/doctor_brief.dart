import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/doctor/domain/entity/doctor_entity.dart';
import 'package:material_ui/material_ui.dart';

/// Who a doctor is, in a few lines. The name is shown
/// elsewhere. Leaves out what is not known.
class DoctorBrief extends StatelessWidget {
  const DoctorBrief({super.key, required this.doctor});

  final DoctorEntity doctor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final colors = theme.colorScheme;
    // The two IDs look alike, so they are named
    final lines = <(IconData, String?, String?)>[
      (Icons.badge_outlined, 'Master ID', doctor.masterId),
      (Icons.storefront_outlined, 'Chamber ID', doctor.childId),
      (Icons.school_outlined, null, doctor.degrees),
      (Icons.medical_services_outlined, null, doctor.speciality),
      (Icons.location_on_outlined, null, doctor.chamber),
      (Icons.phone_outlined, null, doctor.mobile),
    ];

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
      decoration: BoxDecoration(
        color: colors.secondaryContainer.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (icon, label, value) in lines)
            if (value != null && value.trim().isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Icon(
                        icon,
                        size: 16,
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            if (label != null)
                              TextSpan(
                                text: '$label  ',
                                style: TextStyle(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            TextSpan(text: value.trim()),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: text.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
