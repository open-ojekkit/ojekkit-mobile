import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/design_system.dart';
import 'package:ojekkit_mobile/features/map/services/geocoding_service.dart';

/// Full-width suggestion list attached flush beneath the top route header.
class PlaceSuggestionsOverlay extends StatefulWidget {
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
  State<PlaceSuggestionsOverlay> createState() => _PlaceSuggestionsOverlayState();
}

class _PlaceSuggestionsOverlayState extends State<PlaceSuggestionsOverlay> {
  final _scrollController = ScrollController();
  bool _canScrollDown = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateScrollCue);
  }

  @override
  void didUpdateWidget(covariant PlaceSuggestionsOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.suggestions != oldWidget.suggestions) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateScrollCue());
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateScrollCue)
      ..dispose();
    super.dispose();
  }

  void _updateScrollCue() {
    if (!mounted || !_scrollController.hasClients) return;
    final pos = _scrollController.position;
    final next = pos.maxScrollExtent > 0 && pos.pixels < pos.maxScrollExtent - 4;
    if (next != _canScrollDown) {
      setState(() => _canScrollDown = next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    if (!widget.isLoading && widget.suggestions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      // 252dp intentionally peeks the next row to signal vertical scrollability.
      constraints: const BoxConstraints(maxHeight: 252),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.borderSubtle)),
      ),
      child: widget.isLoading
          ? Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: OjekSpacing.md,
                vertical: OjekSpacing.md,
              ),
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
                    style: OjekTypography.body.copyWith(color: colors.inkSecondary),
                  ),
                ],
              ),
            )
          : Stack(
              children: [
                Scrollbar(
                  controller: _scrollController,
                  thumbVisibility: true,
                  thickness: 3,
                  radius: const Radius.circular(OjekRadius.pill),
                  child: ListView.separated(
                    controller: _scrollController,
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    itemCount: widget.suggestions.length,
                    separatorBuilder: (_, _) => Divider(
                      height: 1,
                      indent: 48,
                      color: colors.borderSubtle,
                    ),
                    itemBuilder: (context, index) {
                      final item = widget.suggestions[index];
                      return InkWell(
                        onTap: () => widget.onSelect(item),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 56),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: OjekSpacing.md,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 20,
                                  color: colors.inkSecondary,
                                ),
                                const SizedBox(width: OjekSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: OjekTypography.subtitle.copyWith(
                                          color: colors.inkPrimary,
                                          fontSize: 14,
                                        ),
                                      ),
                                      if (item.subtitle.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          item.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: OjekTypography.caption.copyWith(
                                            color: colors.inkSecondary,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                if (_canScrollDown)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 28,
                    child: IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              colors.surface.withValues(alpha: 0),
                              colors.surface,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
