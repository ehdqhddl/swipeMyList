import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../models/list_item.dart';

enum SwipeDirection { right, left, up, none }

class SwipeCardWidget extends StatefulWidget {
  final ListItem item;
  final int remaining;
  final VoidCallback onDone;
  final VoidCallback onPending;
  final VoidCallback onDelete;

  const SwipeCardWidget({
    super.key,
    required this.item,
    required this.remaining,
    required this.onDone,
    required this.onPending,
    required this.onDelete,
  });

  @override
  State<SwipeCardWidget> createState() => _SwipeCardWidgetState();
}

class _SwipeCardWidgetState extends State<SwipeCardWidget>
    with SingleTickerProviderStateMixin {
  Offset _offset = Offset.zero;
  double _rotation = 0;
  SwipeDirection _direction = SwipeDirection.none;
  bool _isDragging = false;

  static const double _swipeThreshold = 100;
  static const double _maxRotation = 0.2;

  void _onPanStart(DragStartDetails details) {
    setState(() => _isDragging = true);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _offset += details.delta;
      _rotation = (_offset.dx / 300) * _maxRotation;

      if (_offset.dx.abs() > _offset.dy.abs()) {
        _direction =
            _offset.dx > 0 ? SwipeDirection.right : SwipeDirection.left;
      } else if (_offset.dy < -50) {
        _direction = SwipeDirection.up;
      } else {
        _direction = SwipeDirection.none;
      }
    });
  }

  void _onPanEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond;

    bool swiped = false;

    if (_offset.dx > _swipeThreshold ||
        (velocity.dx > 600 && _offset.dx > 0)) {
      _completeSwipe(SwipeDirection.right);
      swiped = true;
    } else if (_offset.dx < -_swipeThreshold ||
        (velocity.dx < -600 && _offset.dx < 0)) {
      _completeSwipe(SwipeDirection.left);
      swiped = true;
    } else if (_offset.dy < -_swipeThreshold ||
        (velocity.dy < -600 && _offset.dy < 0)) {
      _completeSwipe(SwipeDirection.up);
      swiped = true;
    }

    if (!swiped) {
      setState(() {
        _offset = Offset.zero;
        _rotation = 0;
        _direction = SwipeDirection.none;
        _isDragging = false;
      });
    }
  }

  void _completeSwipe(SwipeDirection dir) async {
    final targetOffset = switch (dir) {
      SwipeDirection.right => const Offset(500, 100),
      SwipeDirection.left => const Offset(-500, 100),
      SwipeDirection.up => const Offset(0, -600),
      _ => Offset.zero,
    };

    if (dir == SwipeDirection.right) {
      await HapticFeedback.mediumImpact();
    } else if (dir == SwipeDirection.left) {
      await HapticFeedback.lightImpact();
    } else if (dir == SwipeDirection.up) {
      await HapticFeedback.heavyImpact();
    }

    setState(() {
      _offset = targetOffset;
      _isDragging = false;
    });

    await Future.delayed(const Duration(milliseconds: 200));

    switch (dir) {
      case SwipeDirection.right:
        widget.onDone();
      case SwipeDirection.left:
        widget.onPending();
      case SwipeDirection.up:
        widget.onDelete();
      case SwipeDirection.none:
        break;
    }
  }

  Color get _overlayColor => switch (_direction) {
        SwipeDirection.right => AppColors.swipeRight.withValues(alpha: 0.85),
        SwipeDirection.left => AppColors.swipeLeft.withValues(alpha: 0.85),
        SwipeDirection.up => AppColors.swipeUp.withValues(alpha: 0.85),
        _ => Colors.transparent,
      };

  IconData get _overlayIcon => switch (_direction) {
        SwipeDirection.right => Icons.check_circle_rounded,
        SwipeDirection.left => Icons.schedule_rounded,
        SwipeDirection.up => Icons.delete_rounded,
        _ => Icons.check,
      };

  String _overlayLabel(AppLocalizations l10n) => switch (_direction) {
        SwipeDirection.right => l10n.swipeRight,
        SwipeDirection.left => l10n.swipeLeft,
        SwipeDirection.up => l10n.swipeUp,
        _ => '',
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final overlayOpacity = ((_offset.distance - 30) / 70).clamp(0.0, 1.0);
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth - 48;
    final cardHeight = cardWidth * 1.2;

    return GestureDetector(
      onPanStart: _onPanStart,
      onPanUpdate: _onPanUpdate,
      onPanEnd: _onPanEnd,
      child: AnimatedContainer(
        duration:
            _isDragging ? Duration.zero : const Duration(milliseconds: 300),
        curve: Curves.elasticOut,
        transform: Matrix4.identity()
          ..translateByDouble(_offset.dx, _offset.dy, 0, 1)
          ..rotateZ(_rotation),
        transformAlignment: Alignment.center,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: cardWidth,
              height: cardHeight,
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(28),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadow,
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                    spreadRadius: 0,
                  ),
                  BoxShadow(
                    color: AppColors.shadow.withValues(alpha: 0.08),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.divider,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        l10n.remaining(widget.remaining),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      widget.item.name,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.3,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 48),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _hint(Icons.arrow_back_rounded, AppColors.swipeLeft,
                            l10n.swipeLeft),
                        const SizedBox(width: 24),
                        _hint(Icons.arrow_upward_rounded, AppColors.swipeUp,
                            l10n.swipeUp),
                        const SizedBox(width: 24),
                        _hint(Icons.arrow_forward_rounded, AppColors.swipeRight,
                            l10n.swipeRight),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_direction != SwipeDirection.none && overlayOpacity > 0)
              Positioned.fill(
                child: Opacity(
                  opacity: overlayOpacity,
                  child: Container(
                    width: cardWidth,
                    height: cardHeight,
                    decoration: BoxDecoration(
                      color: _overlayColor,
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(_overlayIcon, color: Colors.white, size: 64),
                        const SizedBox(height: 12),
                        Text(
                          _overlayLabel(l10n),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _hint(IconData icon, Color color, String label) {
    return Column(
      children: [
        Icon(icon, color: color.withValues(alpha: 0.6), size: 20),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: color.withValues(alpha: 0.7),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
