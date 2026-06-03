import 'package:flutter/material.dart';
import 'package:pointofu_flutter/core/theme/theme.dart';

class SubmitAppButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final bool isSecondary;
  final bool isLoading;
  final Color? backgroundColor;

  const SubmitAppButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.isSecondary = false,
    this.isLoading = false,
    this.backgroundColor,
  });

  @override
  State<SubmitAppButton> createState() => _SubmitAppButtonState();
}

class _SubmitAppButtonState extends State<SubmitAppButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final bg =
        widget.backgroundColor ??
        (widget.isSecondary ? AppColors.white : AppColors.brandPurple);
    final fg = widget.isSecondary ? AppColors.brandDeepPurple : AppColors.white;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              color: bg.withAlpha(_isHovering ? 50 : 30),
              blurRadius: _isHovering ? 25 : 15,
              offset: Offset(0, _isHovering ? 10 : 6),
              spreadRadius: _isHovering ? 2 : 0,
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: widget.isLoading ? null : widget.onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: bg,
            foregroundColor: fg,
            minimumSize: const Size(double.infinity, 60),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
              side: BorderSide(
                color: widget.isSecondary
                    ? AppColors.black.withAlpha(20)
                    : AppColors.black.withAlpha(20),
                width: 1.5,
              ),
            ),
          ),
          child: widget.isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.label,
                      style: AppTextStyles.inter13Medium.copyWith(
                        color: fg,
                        letterSpacing: 2,
                      ),
                    ),
                    if (widget.icon != null) ...[
                      const SizedBox(width: 10),
                      Icon(widget.icon, size: 16, color: fg),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
