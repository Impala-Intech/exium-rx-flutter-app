import 'package:exium_rx_app/core/config/theme/app_spacing.dart';
import 'package:exium_rx_app/features/report/domain/entity/colleague.dart';
import 'package:material_ui/material_ui.dart';

/// The user ID, designation and region of a colleague, in one line.
String colleagueDetails(Colleague colleague) => [
  colleague.userId,
  colleague.designation,
  colleague.regionName,
].whereType<String>().where((value) => value.trim().isNotEmpty).join(' · ');

/// Who a colleague is: their designation, area and region. The name is shown
/// elsewhere. Leaves out what is not known.
class ColleagueBrief extends StatelessWidget {
  const ColleagueBrief({super.key, required this.colleague});

  final Colleague colleague;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final lines = <(IconData, String, String?)>[
      (Icons.badge_outlined, 'User ID', colleague.userId),
      (Icons.work_outline_rounded, 'Designation', colleague.designation),
      (Icons.map_outlined, 'Region', colleague.regionName),
      (Icons.location_on_outlined, 'Area', colleague.areaName),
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
                            TextSpan(
                              text: '$label  ',
                              style: TextStyle(color: colors.onSurfaceVariant),
                            ),
                            TextSpan(text: value.trim()),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium,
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
