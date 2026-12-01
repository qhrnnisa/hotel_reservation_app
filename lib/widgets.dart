import 'package:flutter/material.dart';

import 'animations.dart';
import 'app_theme.dart';

/// Rounded pink text-field decoration shared by every form.
InputDecoration pinkInput({
  required String label,
  required IconData icon,
  String? hint,
  Widget? suffix,
}) {
  OutlineInputBorder border(Color color, [double width = 1.2]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width),
      );

  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon, color: AppColors.pink),
    suffixIcon: suffix,
    filled: true,
    fillColor: Colors.white,
    labelStyle: const TextStyle(color: AppColors.textSoft),
    floatingLabelStyle: const TextStyle(
      color: AppColors.purple,
      fontWeight: FontWeight.w600,
    ),
    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
    border: border(AppColors.lavender),
    enabledBorder: border(AppColors.lavender),
    focusedBorder: border(AppColors.purple, 2),
    errorBorder: border(Colors.redAccent),
    focusedErrorBorder: border(Colors.redAccent, 2),
  );
}

/// Pill-shaped button with a pink → purple gradient
/// and a shiny highlight that sweeps across it.
class GradientButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final IconData? icon;

  const GradientButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.icon,
  });

  @override
  State<GradientButton> createState() => _GradientButtonState();
}

class _GradientButtonState extends State<GradientButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shine;

  @override
  void initState() {
    super.initState();
    _shine = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 54,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: AppGradients.primary,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Moving shine
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _shine,
                builder: (context, _) {
                  final p = -0.3 + 1.6 * _shine.value;
                  return DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: const [
                          Color(0x00FFFFFF),
                          Color(0x66FFFFFF),
                          Color(0x00FFFFFF),
                        ],
                        stops: [
                          (p - 0.15).clamp(0.0, 1.0),
                          p.clamp(0.0, 1.0),
                          (p + 0.15).clamp(0.0, 1.0),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            ElevatedButton(
              onPressed: widget.onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    widget.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.6,
                    ),
                  ),
                  if (widget.icon != null) ...[
                    const SizedBox(width: 8),
                    Icon(widget.icon, color: Colors.white, size: 20),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Section heading with a small heart accent.
class SectionTitle extends StatelessWidget {
  final String title;
  final String? actionText;
  final VoidCallback? onAction;

  const SectionTitle(this.title, {super.key, this.actionText, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.favorite, color: AppColors.pink, size: 18),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
        ),
        if (actionText != null)
          TextButton(
            onPressed: onAction,
            child: Text(
              actionText!,
              style: const TextStyle(
                color: AppColors.purple,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

/// White rounded card with a soft purple shadow.
class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const SoftCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Network image with a pretty pink placeholder while loading
/// and a fallback if there is no internet.
class HotelImage extends StatelessWidget {
  final String url;
  final double? height;
  final double? width;
  final IconData fallbackIcon;

  const HotelImage(
    this.url, {
    super.key,
    this.height,
    this.width,
    this.fallbackIcon = Icons.hotel,
  });

  Widget _placeholder({bool loading = false}) {
    return Container(
      height: height,
      width: width,
      decoration: const BoxDecoration(gradient: AppGradients.primary),
      child: Center(
        child: loading
            ? const CircularProgressIndicator(color: Colors.white)
            : Icon(fallbackIcon, color: Colors.white, size: 48),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      height: height,
      width: width,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : _placeholder(loading: true),
      errorBuilder: (context, error, stack) => _placeholder(),
    );
  }
}

/// Curved gradient header used on the Signup and Login pages.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.icon = Icons.spa,
  });

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: _WaveClipper(),
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 70),
            decoration: const BoxDecoration(gradient: AppGradients.deep),
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                // Decorative bubbles (now floating)
                const Positioned(
                  right: -30,
                  top: -40,
                  child: FloatingWidget(distance: 14, child: _Bubble(120)),
                ),
                const Positioned(
                  left: -20,
                  bottom: -30,
                  child: FloatingWidget(
                    distance: 10,
                    duration: Duration(milliseconds: 3000),
                    child: _Bubble(80),
                  ),
                ),
                // Full-width column so the title is truly centred
                SizedBox(
                  width: double.infinity,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      FloatingWidget(
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.shadow,
                                blurRadius: 16,
                              ),
                            ],
                          ),
                          child: Icon(icon, size: 40, color: AppColors.hotPink),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Blush & Bloom Hotel',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.white85,
                          fontSize: 14,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.white85,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Twinkling sparkles over the header
          const Positioned.fill(
            child: SparkleOverlay(count: 22, maxSize: 11, seed: 3),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final double size;
  const _Bubble(this.size);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.white30,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 40);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height,
      size.width * 0.5,
      size.height - 30,
    );
    path.quadraticBezierTo(
      size.width * 0.75,
      size.height - 60,
      size.width,
      size.height - 25,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Small round social-login style icon (visual only).
class SocialCircle extends StatelessWidget {
  final IconData icon;
  const SocialCircle(this.icon, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.lavender),
      ),
      child: Icon(icon, color: AppColors.purple, size: 26),
    );
  }
}
