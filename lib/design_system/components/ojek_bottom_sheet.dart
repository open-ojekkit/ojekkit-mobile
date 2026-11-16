import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_colors.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_spacing.dart';

class OjekSheetContainer extends StatelessWidget {
  const OjekSheetContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      OjekSpacing.md,
      OjekSpacing.sm,
      OjekSpacing.md,
      OjekSpacing.lg,
    ),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(OjekRadius.sheet),
        ),
        border: Border(top: BorderSide(color: colors.borderSubtle)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: OjekSpacing.xs),
          Container(
            width: 38,
            height: 4,
            decoration: BoxDecoration(
              color: colors.borderSubtle,
              borderRadius: BorderRadius.circular(OjekRadius.pill),
            ),
          ),
          Padding(padding: padding, child: child),
        ],
      ),
    );
  }
}

Future<T?> showOjekBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => SafeArea(
      top: false,
      child: OjekSheetContainer(child: builder(ctx)),
    ),
  );
}
