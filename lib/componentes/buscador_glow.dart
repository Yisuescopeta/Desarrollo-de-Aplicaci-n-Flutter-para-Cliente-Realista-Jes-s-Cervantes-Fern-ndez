// Componente de Buscador con efecto Glow animado
// Barra de búsqueda moderna con efectos de gradiente y animaciones

import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../configuracion/tema.dart';

class BuscadorGlow extends StatefulWidget {
  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;
  final Widget? suffixIcon;
  final bool showFilterIcon;
  final VoidCallback? onFilterTap;

  const BuscadorGlow({
    super.key,
    this.hintText = 'Buscar...',
    this.controller,
    this.onChanged,
    this.onClear,
    this.suffixIcon,
    this.showFilterIcon = false,
    this.onFilterTap,
  });

  @override
  State<BuscadorGlow> createState() => _BuscadorGlowState();
}

class _BuscadorGlowState extends State<BuscadorGlow>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late TextEditingController _textController;
  bool _isFocused = false;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    _textController = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    _animationController.dispose();
    if (widget.controller == null) {
      _textController.dispose();
    }
    super.dispose();
  }

  void _onFocusChange(bool hasFocus) {
    setState(() => _isFocused = hasFocus);
    if (hasFocus) {
      _animationController.repeat();
    } else {
      _animationController.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Container(
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Stack(
              children: [
                // Capa de glow exterior (blur fuerte)
                if (_isFocused || _isHovered)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: CustomPaint(
                        painter: _GlowPainter(
                          progress: _animationController.value,
                          glowIntensity: _isFocused ? 0.6 : 0.3,
                          blurRadius: 25,
                        ),
                      ),
                    ),
                  ),

                // Borde animado con gradiente
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: CustomPaint(
                      painter: _BorderPainter(
                        progress: _animationController.value,
                        isActive: _isFocused || _isHovered,
                      ),
                    ),
                  ),
                ),

                // Fondo principal
                Positioned.fill(
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A0A0B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                // Máscara rosa (efecto sutil)
                if (_isFocused)
                  Positioned(
                    top: 10,
                    left: 8,
                    child: Container(
                      width: 25,
                      height: 20,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCF30AA),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                // Campo de texto
                Positioned.fill(
                  child: _buildTextField(),
                ),

                // Icono de filtro (opcional)
                if (widget.showFilterIcon)
                  Positioned(
                    top: 7,
                    right: 7,
                    child: _buildFilterButton(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField() {
    return Focus(
      onFocusChange: _onFocusChange,
      child: TextField(
        controller: _textController,
        onChanged: widget.onChanged,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText,
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.5),
            fontSize: 16,
          ),
          prefixIcon: ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(
              colors: [Color(0xFFF8E7F8), Color(0xFFB6A9B7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ).createShader(bounds),
            child: const Icon(
              Icons.search_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          suffixIcon: _buildSuffixIcons(),
          filled: false,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget? _buildSuffixIcons() {
    final hasText = _textController.text.isNotEmpty;
    
    if (!hasText && widget.suffixIcon == null) return null;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasText)
          IconButton(
            icon: Icon(
              Icons.close_rounded,
              color: Colors.white.withOpacity(0.6),
              size: 20,
            ),
            onPressed: () {
              _textController.clear();
              widget.onChanged?.call('');
              widget.onClear?.call();
            },
          ),
        if (widget.suffixIcon != null) widget.suffixIcon!,
      ],
    );
  }

  Widget _buildFilterButton() {
    return GestureDetector(
      onTap: widget.onFilterTap,
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Container(
            width: 40,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF161329),
                  Color(0xFF000000),
                  Color(0xFF1D1B4B),
                ],
              ),
              border: Border.all(
                color: _isFocused
                    ? const Color(0xFF6366F1).withOpacity(0.5)
                    : const Color(0xFF3D3A4F).withOpacity(0.5),
                width: 1,
              ),
            ),
            child: Center(
              child: CustomPaint(
                size: const Size(22, 22),
                painter: _FilterIconPainter(),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Painter para el efecto de glow exterior
class _GlowPainter extends CustomPainter {
  final double progress;
  final double glowIntensity;
  final double blurRadius;

  _GlowPainter({
    required this.progress,
    required this.glowIntensity,
    required this.blurRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(14));

    final angle = progress * 2 * math.pi;

    final gradient = SweepGradient(
      center: Alignment.center,
      startAngle: angle,
      endAngle: angle + 2 * math.pi,
      colors: [
        Colors.transparent,
        const Color(0xFF402FB5).withOpacity(glowIntensity),
        Colors.transparent,
        Colors.transparent,
        const Color(0xFFCF30AA).withOpacity(glowIntensity),
        Colors.transparent,
      ],
      stops: const [0.0, 0.08, 0.15, 0.5, 0.58, 0.65],
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blurRadius);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _GlowPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.glowIntensity != glowIntensity;
  }
}

// Painter para el borde animado
class _BorderPainter extends CustomPainter {
  final double progress;
  final bool isActive;

  _BorderPainter({
    required this.progress,
    required this.isActive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(14));

    final angle = progress * 2 * math.pi;

    final gradient = SweepGradient(
      center: Alignment.center,
      startAngle: angle,
      endAngle: angle + 2 * math.pi,
      colors: isActive
          ? [
              const Color(0xFF1C191C),
              const Color(0xFF402FB5),
              const Color(0xFF1C191C),
              const Color(0xFF1C191C),
              const Color(0xFFCF30AA),
              const Color(0xFF1C191C),
            ]
          : [
              const Color(0xFF2A2A2E),
              const Color(0xFF2A2A2E),
            ],
      stops: isActive ? const [0.0, 0.05, 0.14, 0.5, 0.6, 0.64] : null,
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _BorderPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.isActive != isActive;
  }
}

// Painter para el icono de filtro
class _FilterIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD6D6E6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path();
    
    // Escalar las coordenadas del SVG al tamaño del canvas
    final scaleX = size.width / 14.832;
    final scaleY = size.height / 15.408;
    
    // Dibujar el icono de filtro
    path.moveTo((8.16 - 4.8) * scaleX, (6.65 - 4.56) * scaleY);
    path.lineTo((15.83 - 4.8) * scaleX, (6.65 - 4.56) * scaleY);
    path.quadraticBezierTo(
      (16.99 - 4.8) * scaleX, (6.65 - 4.56) * scaleY,
      (16.99 - 4.8) * scaleX, (7.81 - 4.56) * scaleY,
    );
    path.lineTo((16.99 - 4.8) * scaleX, (9.09 - 4.56) * scaleY);
    path.quadraticBezierTo(
      (16.99 - 4.8) * scaleX, (9.56 - 4.56) * scaleY,
      (16.41 - 4.8) * scaleX, (10.43 - 4.56) * scaleY,
    );
    path.lineTo((13.91 - 4.8) * scaleX, (12.64 - 4.56) * scaleY);
    path.quadraticBezierTo(
      (13.33 - 4.8) * scaleX, (12.93 - 4.56) * scaleY,
      (13.33 - 4.8) * scaleX, (13.98 - 4.56) * scaleY,
    );
    path.lineTo((13.33 - 4.8) * scaleX, (16.48 - 4.56) * scaleY);
    path.quadraticBezierTo(
      (13.33 - 4.8) * scaleX, (16.83 - 4.56) * scaleY,
      (12.81 - 4.8) * scaleX, (17.47 - 4.56) * scaleY,
    );
    path.lineTo((12 - 4.8) * scaleX, (17.98 - 4.56) * scaleY);
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Widget auxiliar para animaciones
class AnimatedBuilder extends StatelessWidget {
  final Animation<double> animation;
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const AnimatedBuilder({
    super.key,
    required this.animation,
    required this.builder,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder2(
      animation: animation,
      builder: builder,
      child: child,
    );
  }
}

class AnimatedBuilder2 extends AnimatedWidget {
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const AnimatedBuilder2({
    super.key,
    required Animation<double> animation,
    required this.builder,
    this.child,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}
