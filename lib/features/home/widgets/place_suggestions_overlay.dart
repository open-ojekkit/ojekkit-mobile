import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/features/map/services/geocoding_service.dart';

class PlaceSuggestionsOverlay extends StatelessWidget {
  const PlaceSuggestionsOverlay({
    super.key,
    required this.suggestions,
    required this.isLoading,
    required this.onSelect,
  });

  final List<PlaceSuggestion> suggestions;
  final bool isLoading;
  final ValueChanged<PlaceSuggestion> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    if (!isLoading && suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(OjekSpacing.md, OjekSpacing.xs, OjekSpacing.md, 0),
      constraints: const BoxConstraints(maxHeight: 240),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(OjekRadius.md),
        border: Border.all(color: colors.borderSubtle),
      ),
      clipBehavior: Clip.antiAlias,
      child: isLoading
          ? Padding(
              padding: const EdgeInsets.all(OjekSpacing.md),
              child: Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(colors.brandAccent),
                    ),
                  ),
                  const SizedBox(width: OjekSpacing.sm),
                  Text(
                    'Searching...',
                    style: OjekTypography.caption.copyWith(color: colors.inkSecondary),
                  ),
                ],
              ),
            )
          : ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: suggestions.length,
              separatorBuilder: (_, _) => Divider(height: 1, color: colors.borderSubtle),
              itemBuilder: (context, index) {
                final item = suggestions[index];
                return InkWell(
                  onTap: () => onSelect(item),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: OjekSpacing.md,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 18,
                          color: colors.inkSecondary,
                        ),
                        const SizedBox(width: OjekSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: OjekTypography.body.copyWith(
                                  color: colors.inkPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (item.subtitle.isNotEmpty)
                                Text(
                                  item.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: OjekTypography.caption.copyWith(
                                    color: colors.inkSecondary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
