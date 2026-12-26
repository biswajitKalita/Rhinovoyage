import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class V3PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  const V3PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.v3Black,
          foregroundColor: AppTheme.v3White,
          disabledBackgroundColor: AppTheme.v3Divider,
          disabledForegroundColor: AppTheme.v3TextMuted,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              )
            : Text(
                label,
                style: AppTheme.inter(
                  16,
                  weight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

class V3SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const V3SecondaryButton({
    super.key,
    required this.label,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.v3Surface,
          foregroundColor: AppTheme.v3Black,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          style: AppTheme.inter(
            16,
            weight: FontWeight.w600,
            color: AppTheme.v3Black,
          ),
        ),
      ),
    );
  }
}

class V3LogoBadge extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const V3LogoBadge({
    super.key,
    this.width = 104,
    this.height = 45,
    this.radius = 10.5,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(height * 0.06),
      decoration: BoxDecoration(
        color: AppTheme.v3SplashGreen,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Image.asset(
        'assets/images/figma/logo_brand.png',
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => Center(
          child: Text(
            'RhinoVoyage',
            style: AppTheme.inter(
              height * 0.28,
              weight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

class V3BackButton extends StatelessWidget {
  final bool circular;
  final VoidCallback? onTap;

  const V3BackButton({
    super.key,
    this.circular = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final handler = onTap ?? () => Navigator.maybePop(context);
    if (circular) {
      return GestureDetector(
        onTap: handler,
        child: Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0x1F000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            '←',
            style: AppTheme.inter(22, weight: FontWeight.w600),
          ),
        ),
      );
    }
    return GestureDetector(
      onTap: handler,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 40,
        height: 36,
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            '←',
            style: AppTheme.inter(28, weight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class V3InputField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final bool readOnly;
  final VoidCallback? onTap;
  final int maxLines;

  const V3InputField({
    super.key,
    required this.label,
    required this.hint,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.readOnly = false,
    this.onTap,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppTheme.v3Surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTheme.inter(
                12,
                weight: FontWeight.w600,
                color: AppTheme.v3TextSecondary,
              ),
            ),
            const SizedBox(height: 2),
            if (controller != null && !readOnly)
              TextField(
                controller: controller,
                keyboardType: keyboardType,
                maxLines: maxLines,
                style: AppTheme.inter(15, weight: FontWeight.w500),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.only(top: 2, bottom: 2),
                  hintText: hint,
                  hintStyle: AppTheme.inter(
                    15,
                    color: AppTheme.v3TextMuted,
                  ),
                  border: InputBorder.none,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Text(
                  (controller != null && controller!.text.isNotEmpty)
                      ? controller!.text
                      : hint,
                  style: AppTheme.inter(
                    15,
                    weight: FontWeight.w500,
                    color: (controller != null && controller!.text.isNotEmpty)
                        ? AppTheme.v3Black
                        : AppTheme.v3TextSecondary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class V3ListRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? trailingText;
  final Widget? leading;
  final bool showChevron;
  final bool showCheck;
  final bool selected;
  final VoidCallback? onTap;

  const V3ListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.trailingText,
    this.leading,
    this.showChevron = true,
    this.showCheck = false,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppTheme.v3Surface : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 68),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: selected
                ? Border.all(color: AppTheme.v3Black, width: 1.5)
                : null,
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTheme.inter(
                        16,
                        weight: FontWeight.w600,
                        color: AppTheme.v3Black,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        subtitle!,
                        style: AppTheme.inter(
                          13,
                          color: AppTheme.v3TextSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (trailingText != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text(
                    trailingText!,
                    style: AppTheme.inter(
                      14,
                      weight: FontWeight.w600,
                      color: trailingText == 'Unavailable'
                          ? AppTheme.v3TextMuted
                          : AppTheme.v3Black,
                    ),
                  ),
                )
              else if (showCheck)
                Text(
                  '✓',
                  style: AppTheme.inter(
                    18,
                    weight: FontWeight.w700,
                    color: AppTheme.v3Green,
                  ),
                )
              else if (showChevron)
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Text(
                    '›',
                    style: AppTheme.inter(
                      22,
                      weight: FontWeight.w400,
                      color: AppTheme.v3TextMuted,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class V3Thumb extends StatelessWidget {
  final String assetPath;
  final double size;
  final double radius;
  final BoxFit fit;

  const V3Thumb({
    super.key,
    required this.assetPath,
    this.size = 56,
    this.radius = 10,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        color: AppTheme.v3MapTint,
        child: Image.asset(
          assetPath,
          fit: fit,
          errorBuilder: (_, _, _) => const Icon(
            Icons.landscape_outlined,
            color: AppTheme.v3TextMuted,
            size: 24,
          ),
        ),
      ),
    );
  }
}
