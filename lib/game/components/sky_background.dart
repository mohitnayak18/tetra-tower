import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class SkyBackground extends Component with HasGameRef {
  late Paint skyPaint;
  late Paint groundPaint;
  late List<Cloud> clouds;

  @override
  Future<void> onLoad() async {
    super.onLoad();

    skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.fromARGB(255, 191, 191, 198), Color.fromARGB(255, 208, 214, 230), Color(0xFF0f3460)],
      ).createShader(Rect.fromLTWH(0.0, 0.0, gameRef.size.x, gameRef.size.y));

    groundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.blueAccent,
          Color.fromARGB(255, 218, 218, 228),
        ],
      ).createShader(Rect.fromLTWH(0.0, 0.0, gameRef.size.x, gameRef.size.y));

    // Create clouds
    clouds = [];
    final random = Random();
    for (int i = 0; i < 5; i++) {
      clouds.add(
        Cloud(
          position: Vector2(
            random.nextDouble() * gameRef.size.x,
            random.nextDouble() * 200.0,
          ),
          speed: random.nextDouble() * 20.0 + 10.0,
          size: random.nextDouble() * 50.0 + 30.0,
        ),
      );
    }
  }

  @override
  void render(Canvas canvas) {
    // Draw sky
    canvas.drawRect(
      Rect.fromLTWH(0.0, 0.0, gameRef.size.x, gameRef.size.y),
      skyPaint,
    );

    // Draw ground
    canvas.drawRect(
      Rect.fromLTWH(0.0, gameRef.size.y - 100.0, gameRef.size.x, 100.0),
      groundPaint,
    );

    // Draw clouds
    for (final cloud in clouds) {
      cloud.render(canvas);
    }

    // Draw stars
    // final random = Random(12345);
    final starPaint = Paint()..color = Colors.white.withValues(alpha: 0.5);
    for (int i = 0; i < 100; i++) {
      final x = (i * 131) % gameRef.size.x.toInt();
      final y = (i * 253) % 300;
      canvas.drawCircle(Offset(x.toDouble(), y.toDouble()), 1.0, starPaint);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Move clouds
    for (final cloud in clouds) {
      cloud.position.x += cloud.speed * dt;
      if (cloud.position.x > gameRef.size.x + cloud.size) {
        cloud.position.x = -cloud.size;
      }
    }
  }
}

class Cloud {
  Vector2 position;
  double speed;
  double size;

  Cloud({required this.position, required this.speed, required this.size});

  void render(Canvas canvas) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10.0);

    canvas.drawCircle(position.toOffset(), size / 2.0, paint);

    canvas.drawCircle(
      Offset(position.x + size * 0.4, position.y - size * 0.2),
      size * 0.6,
      paint,
    );

    canvas.drawCircle(
      Offset(position.x - size * 0.3, position.y - size * 0.1),
      size * 0.5,
      paint,
    );
  }
}
