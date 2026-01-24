import 'package:flutter/material.dart';

class ModernEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onAction;
  final String? actionText;

  const ModernEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onAction,
    this.actionText,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
        child: Column(
          mainAxisSize:
              MainAxisSize.min, // Critical for centering in flexible spaces
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Glassmorphic Icon Container with Intense Lighting Effect
            Container(
              padding: const EdgeInsets.all(30),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: icon == Icons.lightbulb_outline_rounded ||
                        icon == Icons.lightbulb_rounded
                    ? RadialGradient(
                        colors: [
                          Colors.amber.withOpacity(0.2),
                          Colors.amber.withOpacity(0.05),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      )
                    : null,
                color: icon == Icons.lightbulb_outline_rounded ||
                        icon == Icons.lightbulb_rounded
                    ? null
                    : Colors.white.withOpacity(0.05),
                border: Border.all(
                  color: icon == Icons.lightbulb_outline_rounded ||
                          icon == Icons.lightbulb_rounded
                      ? Colors.amber.withOpacity(0.3)
                      : Colors.white.withOpacity(0.1),
                  width: 2,
                ),
                boxShadow: [
                  // Outer Ambient Glow
                  BoxShadow(
                    color: icon == Icons.lightbulb_outline_rounded ||
                            icon == Icons.lightbulb_rounded
                        ? Colors.amber.withOpacity(0.2)
                        : Colors.white.withOpacity(0.05),
                    blurRadius: 40,
                    spreadRadius: 15,
                  ),
                  // Intense Inner Glow
                  if (icon == Icons.lightbulb_outline_rounded ||
                      icon == Icons.lightbulb_rounded)
                    BoxShadow(
                      color: Colors.amber.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: -5,
                    ),
                ],
              ),
              child: Icon(
                icon,
                size: 80,
                color: icon == Icons.lightbulb_outline_rounded ||
                        icon == Icons.lightbulb_rounded
                    ? Colors.amber.shade400
                    : Colors.white.withOpacity(0.15),
              ),
            ),
            const SizedBox(height: 32),
            // Title
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 12),
            // Subtitle
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 15,
                height: 1.5,
              ),
            ),
            if (onAction != null && actionText != null) ...[
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.1),
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: Colors.white.withOpacity(0.1)),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  actionText!,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
