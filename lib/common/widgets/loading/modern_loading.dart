import 'package:flutter/material.dart';
import 'package:hexco_app/core/configs/theme/app_colors.dart';

class ModernLoading extends StatefulWidget {
  final double size;
  final Color? color;
  const ModernLoading({super.key, this.size = 40, this.color});

  @override
  State<ModernLoading> createState() => _ModernLoadingState();
}

class _ModernLoadingState extends State<ModernLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _ModernLoadingPainter(
                progress: _controller.value,
                color: widget.color ?? AppColors.primaryColor,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ModernLoadingPainter extends CustomPainter {
  final double progress;
  final Color color;

  _ModernLoadingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw background track
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color.withOpacity(0.1)
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );

    // Draw animated arc
    final startAngle = progress * 2 * 3.141592653589793;
    const sweepAngle = 3.141592653589793 * 0.7; // 70% of a circle

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
