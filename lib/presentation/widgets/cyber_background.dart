import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

class CyberBackground extends StatefulWidget {
  final Widget child;
  const CyberBackground({super.key, required this.child});

  @override
  State<CyberBackground> createState() => _CyberBackgroundState();
}

class _CyberBackgroundState extends State<CyberBackground> with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  final List<_Particle> _particles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _initParticles();
    _ticker = createTicker((elapsed) {
      _updateParticles();
    })..start();
  }

  void _initParticles() {
    // 🔥 OPTIMIZATSIYA: 50 tadan 25 taga tushirdik. Telefon qiynalmaydi.
    for (int i = 0; i < 25; i++) {
      _particles.add(_Particle(random: _random));
    }
  }

  void _updateParticles() {
    setState(() {
      for (var particle in _particles) {
        particle.update();
      }
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Orqa fon rangi (Static)
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF050505),
                Color(0xFF0A0F1C),
                Color(0xFF020205),
              ],
            ),
          ),
        ),

        // 🔥 MUHIM: RepaintBoundary faqat animatsiyani qayta chizadi, butun oynani emas
        RepaintBoundary(
          child: CustomPaint(
            painter: _ParticlePainter(particles: _particles),
            size: Size.infinite,
          ),
        ),

        // Kontent (Widgetlar)
        widget.child,
      ],
    );
  }
}

class _Particle {
  late double x;
  late double y;
  late double speedX;
  late double speedY;
  late double size;
  late double opacity;
  final Random random;

  _Particle({required this.random}) {
    reset(true);
  }

  void reset(bool startRandom) {
    x = startRandom ? random.nextDouble() : random.nextDouble();
    y = startRandom ? random.nextDouble() : (random.nextBool() ? -0.1 : 1.1);
    speedX = (random.nextDouble() - 0.5) * 0.001; // Biroz sekinlashtirildi
    speedY = (random.nextDouble() - 0.5) * 0.001;
    size = random.nextDouble() * 3 + 1;
    opacity = random.nextDouble() * 0.5 + 0.1;
  }

  void update() {
    x += speedX;
    y += speedY;

    if (x < -0.1 || x > 1.1 || y < -0.1 || y > 1.1) {
      reset(false);
    }
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;

  _ParticlePainter({required this.particles});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < particles.length; i++) {
      final p = particles[i];
      final px = p.x * size.width;
      final py = p.y * size.height;

      paint.color = const Color(0xFF00F0FF).withOpacity(p.opacity);
      canvas.drawCircle(Offset(px, py), p.size, paint);

      for (var j = i + 1; j < particles.length; j++) {
        final p2 = particles[j];
        final p2x = p2.x * size.width;
        final p2y = p2.y * size.height;

        final dx = px - p2x;
        final dy = py - p2y;
        final distSq = dx * dx + dy * dy;

        // Optimallashtirilgan masofa tekshiruvi (sqrt ishlatmasdan)
        if (distSq < 150 * 150) {
          final dist = sqrt(distSq);
          final lineOpacity = (1 - (dist / 150)) * 0.15;
          final linePaint = Paint()
            ..color = const Color(0xFF00F0FF).withOpacity(lineOpacity)
            ..strokeWidth = 1;
          canvas.drawLine(Offset(px, py), Offset(p2x, p2y), linePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}