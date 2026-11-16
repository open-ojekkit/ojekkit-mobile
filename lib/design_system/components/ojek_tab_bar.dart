import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_colors.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_typography.dart';

class OjekTabBar extends StatelessWidget {
  const OjekTabBar({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.borderSubtle)),
      ),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final selected = index == selectedIndex;
          return Expanded(
            child: InkWell(
              onTap: () => onChanged(index),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: selected ? colors.inkPrimary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  tabs[index].toUpperCase(),
                  textAlign: TextAlign.center,
                  style: OjekTypography.labelCaps.copyWith(
                    color: selected ? colors.inkPrimary : colors.inkMuted,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
