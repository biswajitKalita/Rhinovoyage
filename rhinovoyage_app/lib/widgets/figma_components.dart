import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Primary Terracotta Action Button (#E8651A bg, #1A1209 bold text, 52px height, 16px radius)
class RhinoPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color backgroundColor;
  final Color textColor;

  const RhinoPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.backgroundColor = AppTheme.primaryOrange,
    this.textColor = AppTheme.textPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          disabledBackgroundColor: backgroundColor.withValues(alpha: 0.5),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: isLoading
            ? SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: textColor,
                ),
              )
            : Text(
                label,
                textAlign: TextAlign.center,
                style: AppTheme.nunito(
                  14,
                  weight: FontWeight.w700,
                  color: textColor,
                ),
              ),
      ),
    );
  }
}

/// Secondary Cream/White Bordered Button (#FFFFFF bg, #F0E8D8 border, #1B4332 text)
class RhinoSecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Color borderColor;
  final Color textColor;
  final Widget? leading;

  const RhinoSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.borderColor = AppTheme.borderCream,
    this.textColor = AppTheme.primaryGreen,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppTheme.surfaceWhite,
          foregroundColor: textColor,
          side: BorderSide(color: borderColor, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (leading != null)
              Align(
                alignment: Alignment.centerLeft,
                child: leading!,
              ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: AppTheme.nunito(
                14,
                weight: FontWeight.w700,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Brand Header Logo Banner (#1B4332 rounded 24px card)
class RhinoBrandBanner extends StatelessWidget {
  final double height;
  final double borderRadius;

  const RhinoBrandBanner({
    super.key,
    this.height = 112,
    this.borderRadius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppTheme.primaryGreen,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Image.asset(
        'assets/images/figma/logo_brand.png',
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// Crisp 4-color Google G Logo painted natively (zero SVG dependency)
class GoogleLogoMark extends StatelessWidget {
  final double size;

  const GoogleLogoMark({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = w * 0.21;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      w - stroke,
      h - stroke,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Red top-left arc
    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.55, 1.85, false, paint);

    // Yellow left arc
    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.5, 1.25, false, paint);

    // Green bottom arc
    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.75, 1.75, false, paint);

    // Blue right arc
    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.1, 0.9, false, paint);

    // Blue horizontal bar
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRect(
      Rect.fromLTWH(w * 0.5, h * 0.41, w * 0.48, h * 0.18),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Labeled Form Field matching Figma (#FFFFFF or #FAF8F3, 1px #F0E8D8 border, 12px radius)
class RhinoLabeledField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final bool obscureText;
  final TextInputType keyboardType;
  final Widget? suffix;
  final int maxLines;
  final String? helperText;
  final Color fillColor;
  final bool readOnly;
  final VoidCallback? onTap;

  const RhinoLabeledField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.suffix,
    this.maxLines = 1,
    this.helperText,
    this.fillColor = AppTheme.surfaceWhite,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.nunito(
            12,
            weight: FontWeight.w500,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          maxLines: maxLines,
          readOnly: readOnly,
          onTap: onTap,
          style: AppTheme.nunito(
            15,
            weight: FontWeight.w500,
            color: AppTheme.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTheme.nunito(
              14,
              color: AppTheme.textMuted.withValues(alpha: 0.75),
            ),
            filled: true,
            fillColor: fillColor,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 15,
            ),
            suffixIcon: suffix,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderCream),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderCream),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.primaryGreen, width: 1.5),
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            helperText!,
            style: AppTheme.nunito(12, color: AppTheme.textMuted),
          ),
        ],
      ],
    );
  }
}

/// Top green assurance card (#ECF3ED) explaining App-first + Email confirmation
class RhinoAssuranceBanner extends StatelessWidget {
  final String title;
  final String body;
  final bool usePlayfairTitle;

  const RhinoAssuranceBanner({
    super.key,
    this.title = 'Updates in My Trips + email',
    this.body =
        'Our team will review your requirements and confirm your booking directly in your App Dashboard, followed by an email notification within 30 minutes.',
    this.usePlayfairTitle = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.forestTint,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: usePlayfairTitle
                ? AppTheme.playfair(20, color: AppTheme.primaryGreen)
                : AppTheme.nunito(
                    16,
                    weight: FontWeight.w700,
                    color: AppTheme.primaryGreen,
                  ),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            style: AppTheme.nunito(14, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

/// Eyebrow breadcrumb back action (`‹ YOUR JOURNEYS`)
class RhinoBreadcrumbBack extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const RhinoBreadcrumbBack({
    super.key,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () => Navigator.pop(context),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.chevron_left,
              size: 16,
              color: AppTheme.primaryGreen,
            ),
            const SizedBox(width: 2),
            Text(
              label.toUpperCase(),
              style: AppTheme.nunito(
                11,
                weight: FontWeight.w700,
                color: AppTheme.primaryGreen,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
