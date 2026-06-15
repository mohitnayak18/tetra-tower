import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'block_piece.dart';

class TowerStack extends Component {
  final List<BlockPiece> blocks = [];
  double towerAngle = 0.0;
  double dangerLevel = 0.0;
  bool isCollapsed = false;
  int stackHeight = 0; // Changed from 'height' to avoid conflict

  static const double maxAngle = 0.8;
  static const double stabilityThreshold = 0.3;

  TowerStack();
 double alignmentBonus(
    BlockPiece block) {

  if (blocks.isEmpty) return 1;

  final prev = blocks.last;

  final diff =
      (block.position.x -
              prev.position.x)
          .abs();

  if (diff < 5) {
    return 3;
  }

  if (diff < 15) {
    return 2;
  }

  return 1;
}
 bool addBlock(BlockPiece block, Vector2 basePosition) {
  block.isPlaced = true;
  block.isDropping = false;
  
  if (blocks.isEmpty) {
    block.position.y =
        basePosition.y - block.size.y;
  } else {
    final topBlock = blocks.last;

    block.position.y =
        topBlock.position.y - block.size.y;
  }

  blocks.add(block);

  stackHeight = blocks.length;

  _updatePhysics();

  return !isCollapsed;
}
void _updatePhysics() {
  if (blocks.isEmpty) {
    towerAngle = 0;
    dangerLevel = 0;
    isCollapsed = false;
    return;
  }

  final baseCenter =
      blocks.first.position.x +
      blocks.first.size.x / 2;

  double torque = 0;

  for (int i = 0; i < blocks.length; i++) {
    final block = blocks[i];

    final center =
        block.position.x +
        block.size.x / 2;

    final offset =
        center - baseCenter;

    torque += offset *
        ((i + 1) * 0.15);
  }

  towerAngle =
      (torque / 300)
          .clamp(-0.8, 0.8);

  dangerLevel =
      (towerAngle.abs() / 0.8)
          .clamp(0, 1);

  isCollapsed =
      towerAngle.abs() > 0.65;
}

  void clear() {
    for (final block in blocks) {
      block.removeFromParent();
    }
    blocks.clear();
    stackHeight = 0;
    towerAngle = 0.0;
    dangerLevel = 0.0;
    isCollapsed = false;
  }
}
