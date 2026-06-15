import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class BalanceBase extends PositionComponent {
  double _currentTilt = 0.0;
  bool _isCollapsed = false;
  double _collapseAnimation = 0.0;
  
  final Paint basePaint = Paint()
    ..color = Colors.brown
    ..style = PaintingStyle.fill;
  
  final Paint topPaint = Paint()
    ..color = Colors.brown.shade300;
  
  final Paint leftArmPaint = Paint()
    ..color = Colors.grey.shade600;
  
  final Paint rightArmPaint = Paint()
    ..color = Colors.grey.shade600;
  
  final Paint pivotPaint = Paint()
    ..color = Colors.grey.shade400;

  BalanceBase({required super.position}) {
    size = Vector2(200.0, 40.0);
    anchor = Anchor.center;
  }

  void setTilt(double angle) {
    if (_isCollapsed) return;
    _currentTilt = angle.clamp(-0.8, 0.8);
  }

  void collapse() {
    _isCollapsed = true;
    _collapseAnimation = 0.0;
  }

  void resetBase() {
    _isCollapsed = false;
    _currentTilt = 0.0;
    _collapseAnimation = 0.0;
  }

  @override
  void update(double dt) {
    super.update(dt);
    
    if (_isCollapsed) {
      _collapseAnimation += dt * 5.0;
      if (_collapseAnimation >= 1.0) {
        _collapseAnimation = 1.0;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    canvas.save();
    
    if (_isCollapsed) {
      // Collapse animation - tilt and fade
      final collapseAngle = _collapseAnimation * 1.5;
      canvas.translate(position.x, position.y);
      canvas.rotate(collapseAngle);
    } else {
      canvas.translate(position.x, position.y);
      canvas.rotate(_currentTilt);
    }
    
    // Draw base platform
    final baseRect = Rect.fromLTWH(-size.x / 2, -size.y / 2, size.x, size.y);
    canvas.drawRect(baseRect, basePaint);
    
    // Draw top surface
    final topRect = Rect.fromLTWH(-size.x / 2, -size.y / 2, size.x, 8.0);
    canvas.drawRect(topRect, topPaint);
    
    // Draw arms
    final leftArmRect = Rect.fromLTWH(-size.x / 2 - 30.0, -5.0, 30.0, 10.0);
    canvas.drawRect(leftArmRect, leftArmPaint);
    
    final rightArmRect = Rect.fromLTWH(size.x / 2, -5.0, 30.0, 10.0);
    canvas.drawRect(rightArmRect, rightArmPaint);
    
    // Draw pivot point
    canvas.drawCircle(Offset.zero, 8.0, pivotPaint);
    canvas.drawCircle(Offset.zero, 4.0, Paint()..color = Colors.black);
    
    canvas.restore();
    
    // Draw shadow - Fixed deprecated withOpacity
    if (!_isCollapsed) {
      final shadowPaint = Paint()
        ..color = Colors.black.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);
      
      canvas.drawRect(
        Rect.fromLTWH(position.x - size.x / 2, position.y + 5.0, size.x, size.y),
        shadowPaint,
      );
    }
  }
}