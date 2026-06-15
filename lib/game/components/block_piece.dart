import 'dart:math';

import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'package:tetratower/game/tetra_tower_game.dart';

enum TetrominoType { I, O, T, L, J, S, Z }

class BlockPiece extends PositionComponent {
  final TetrominoType type;
  TetraTowerGame? game; // Make it nullable and don't require in constructor

  bool isPlaced = false;
 bool isDropping = false;
bool isMovingHorizontally = true;
double moveDirection = 1;

  late List<List<int>> shape;
  late Color color;

  double dropSpeed = 300; // pixels per second
  double _fallDelay = 0;

  BlockPiece({
  required this.type,
  required Vector2 position,
  this.game,
}) : super(position: position) {
  _initializeBlock();

  isDropping = false;
  isMovingHorizontally = true;
}

  double moveDir = 1;

@override
void update(double dt) {
  super.update(dt);

  if (isPlaced) return;

  // Left-right movement
  if (isMovingHorizontally && game != null) {
    position.x += moveDirection * 180 * dt;

    if (position.x <= 20) {
      moveDirection = 1;
    }

    if (position.x >= game!.size.x - size.x - 20) {
      moveDirection = -1;
    }
  }

  // Falling after tap
  if (isDropping) {
    position.y += dropSpeed * dt;
  }
}
  void _initializeBlock() {
    switch (type) {
      case TetrominoType.I:
        shape = [
          [1, 1, 1, 1],
        ];
        color = Colors.cyan;
        size = Vector2(64, 16);
        break;
      case TetrominoType.O:
        shape = [
          [1, 1],
          [1, 1],
        ];
        color = Colors.yellow;
        size = Vector2(32, 32);
        break;
      case TetrominoType.T:
        shape = [
          [1, 1, 1],
          [0, 1, 0],
        ];
        color = Colors.purple;
        size = Vector2(48, 32);
        break;
      case TetrominoType.L:
        shape = [
          [1, 0],
          [1, 0],
          [1, 1],
        ];
        color = Colors.orange;
        size = Vector2(32, 48);
        break;
      case TetrominoType.J:
        shape = [
          [0, 1],
          [0, 1],
          [1, 1],
        ];
        color = Colors.blue;
        size = Vector2(32, 48);
        break;
      case TetrominoType.S:
        shape = [
          [0, 1, 1],
          [1, 1, 0],
        ];
        color = Colors.green;
        size = Vector2(48, 32);
        break;
      case TetrominoType.Z:
        shape = [
          [1, 1, 0],
          [0, 1, 1],
        ];
        color = Colors.red;
        size = Vector2(48, 32);
        break;
    }
  }

  @override
  void render(Canvas canvas) {
    final paint = Paint()..color = color;
    final cellSize = 16.0;

    for (int y = 0; y < shape.length; y++) {
      for (int x = 0; x < shape[y].length; x++) {
        if (shape[y][x] == 0) continue;

        final rect = Rect.fromLTWH(
          x * cellSize,
          y * cellSize,
          cellSize - 2,
          cellSize - 2,
        );

        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          paint,
        );

        // Add border
        final borderPaint = Paint()
          ..color = Colors.white.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;

        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          borderPaint,
        );
      }
    }
  }

  // @override
  // void update(double dt) {
  //   super.update(dt);

    // if (isPlaced) return;
    // if (!isDropping) return;

    // position.y += dropSpeed * dt;

    // print("Block Y: ${position.y}");
  // }

  void rotate() {
    if (isPlaced) return;

    // Rotate the shape matrix
    final oldShape = shape;
    final rows = oldShape.length;
    final cols = oldShape[0].length;

    final newShape = List.generate(
      cols,
      (i) => List.generate(rows, (j) => oldShape[rows - 1 - j][i]),
    );

    // Check boundaries before applying rotation
    bool wouldCollide = false;

    // Simple boundary check
    if (game != null) {
      for (int y = 0; y < newShape.length; y++) {
        for (int x = 0; x < newShape[y].length; x++) {
          if (newShape[y][x] == 1) {
            final worldX = position.x + x * 16;
            if (worldX < 40 || worldX > game!.size.x - 40) {
              wouldCollide = true;
              break;
            }
          }
        }
        if (wouldCollide) break;
      }
    }

    if (!wouldCollide) {
      shape = newShape;
      // Update size after rotation
      size = Vector2(newShape[0].length * 16.0, newShape.length * 16.0);
    }
  }

 void drop() {
  if (isPlaced) return;

  isMovingHorizontally = false;
  isDropping = true;
  dropSpeed = 500;
}

  static TetrominoType randomType() {
    final values = TetrominoType.values;
    return values[Random().nextInt(values.length)];
  }
}
