import 'package:flutter/material.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isSecondary = false,
    this.expanded = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isSecondary;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    final panelRadius = BorderRadius.circular(24);
    final button = AnimatedOpacity(
      duration: const Duration(milliseconds: 160),
      opacity: isEnabled ? 1 : 0.5,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: panelRadius,
          gradient: isSecondary
              ? null
              : const LinearGradient(
                  colors: <Color>[Color(0xFF223454), Color(0xFF14233B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
          color: isSecondary ? Colors.white.withValues(alpha: 0.78) : null,
          border: Border.all(
            color: isSecondary
                ? Colors.white.withValues(alpha: 0.75)
                : const Color(0x33253A5D),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: isSecondary
                  ? const Color(0x0D0F172A)
                  : const Color(0x2412233B),
              blurRadius: 24,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            foregroundColor: isSecondary
                ? const Color(0xFF162033)
                : Colors.white,
            minimumSize: const Size.fromHeight(58),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: panelRadius),
          ),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(
                label,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (expanded) {
      return SizedBox(width: double.infinity, child: button);
    }

    return button;
  }
}
