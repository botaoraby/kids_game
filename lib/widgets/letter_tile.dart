import 'package:flutter/material.dart';

/// Big, easy-to-tap letter button for small fingers.
class LetterTile extends StatelessWidget {
  final String letter;
  final Color color;
  final Color textColor;
  final VoidCallback? onTap;
  final double size;

  const LetterTile({
    super.key,
    required this.letter,
    required this.color,
    this.textColor = Colors.white,
    this.onTap,
    this.size = 76,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: letter,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.45),
                offset: const Offset(0, 5),
                blurRadius: 6,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            letter,
            style: TextStyle(
              fontSize: size * 0.46,
              color: textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
