import 'package:material_ui/material_ui.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_colors.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_spacing.dart';
import 'package:ojekkit_mobile/design_system/tokens/ojek_typography.dart';

class OjekSwipeButton extends StatefulWidget {
  const OjekSwipeButton({
    super.key,
    required this.label,
    required this.onConfirmed,
  });

  final String label;
  final VoidCallback onConfirmed;

  @override
  State<OjekSwipeButton> createState() => _OjekSwipeButtonState();
}

class _OjekSwipeButtonState extends State<OjekSwipeButton>
    with SingleTickerProviderStateMixin {
  static const double _trackHeight = 56;
  static const double _thumbSize = 48;
  static const double _trackPadding = 4;
  static const double _confirmThreshold = 0.78;

  late final AnimationController _resetController;
  Animation<double>? _resetAnimation;
  double _dragProgress = 0;

  @override
  void initState() {
    super.initState();
    _resetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    )..addListener(() {
        if (_resetAnimation != null) {
          setState(() => _dragProgress = _resetAnimation!.value);
        }
      });
  }

  @override
  void dispose() {
    _resetController.dispose();
    super.dispose();
  }

  void _animateTo(double target, {VoidCallback? onDone}) {
    _resetAnimation = Tween<double>(begin: _dragProgress, end: target).animate(
      CurvedAnimation(parent: _resetController, curve: Curves.easeOutCubic),
    );
    _resetController.forward(from: 0).then((_) {
      if (mounted) onDone?.call();
    });
  }

  void _handleDragUpdate(DragUpdateDetails details, double maxOffset) {
    if (maxOffset <= 0) return;
    _resetController.stop();
    setState(() {
      _dragProgress = (_dragProgress + details.delta.dx / maxOffset).clamp(0.0, 1.0);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dragProgress >= _confirmThreshold) {
      _animateTo(1.0, onDone: () {
        widget.onConfirmed();
        if (mounted) setState(() => _dragProgress = 0);
      });
    } else {
      _animateTo(0.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = OjekColors.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxOffset = constraints.maxWidth - _thumbSize - (_trackPadding * 2);
        final thumbLeft = _trackPadding + (_dragProgress * maxOffset).clamp(0.0, maxOffset);
        final labelOpacity = (1.0 - (_dragProgress * 1.6)).clamp(0.0, 1.0);

        return Container(
          width: constraints.maxWidth,
          height: _trackHeight,
          decoration: BoxDecoration(
            color: colors.brandAccent,
            borderRadius: BorderRadius.circular(OjekRadius.pill),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: labelOpacity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _thumbSize + 12),
                  child: Text(
                    widget.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: OjekTypography.subtitle.copyWith(
                      color: colors.brandAccentInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: thumbLeft,
                top: _trackPadding,
                child: GestureDetector(
                  onHorizontalDragUpdate: (d) => _handleDragUpdate(d, maxOffset),
                  onHorizontalDragEnd: _handleDragEnd,
                  child: Container(
                    width: _thumbSize,
                    height: _thumbSize,
                    decoration: BoxDecoration(
                      color: colors.brandAccentInk,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      size: 22,
                      color: colors.brandAccent,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
