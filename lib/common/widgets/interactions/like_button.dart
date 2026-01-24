import 'package:flutter/material.dart';

class ModernLikeButton extends StatefulWidget {
  final bool isLiked;
  final VoidCallback onTap;
  final int? likeCount;

  const ModernLikeButton({
    super.key,
    required this.isLiked,
    required this.onTap,
    this.likeCount,
  });

  @override
  State<ModernLikeButton> createState() => _ModernLikeButtonState();
}

class _ModernLikeButtonState extends State<ModernLikeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.3), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.3, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void didUpdateWidget(ModernLikeButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLiked && !oldWidget.isLiked) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            customBorder: const CircleBorder(),
            splashColor: Colors.red.withOpacity(0.2),
            highlightColor: Colors.red.withOpacity(0.1),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    widget.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey<bool>(widget.isLiked),
                    color: widget.isLiked ? Colors.redAccent : Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.likeCount != null && widget.likeCount! > 0) ...[
          const SizedBox(width: 4),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
            child: Text("${widget.likeCount}"),
          ),
        ],
      ],
    );
  }
}
