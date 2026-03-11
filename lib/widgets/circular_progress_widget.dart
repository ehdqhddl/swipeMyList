import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CircularProgressWidget extends StatelessWidget {
  final int done;
  final int total;
  final double size;

  const CircularProgressWidget({
    super.key,
    required this.done,
    required this.total,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context) {
    final progress = total == 0 ? 0.0 : done / total;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            backgroundColor: AppColors.divider,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.swipeRight),
            strokeCap: StrokeCap.round,
          ),
          Center(
            child: Text(
              total == 0 ? '0' : '$done',
              style: TextStyle(
                fontSize: size * 0.28,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
