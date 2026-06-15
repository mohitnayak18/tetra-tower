import 'dart:math';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import 'components/balance_base.dart';
import 'components/block_piece.dart';
import 'components/sky_background.dart';
import 'components/tower_stack.dart';

class TetraTowerGame extends FlameGame
    with HasCollisionDetection, TapCallbacks, DragCallbacks {
  final ValueNotifier<int> uiNotifier = ValueNotifier<int>(0);

  final Random random = Random();
  DateTime? lastTap;
  late SkyBackground sky;
  late BalanceBase balanceBase;
  late TowerStack towerStack;

  BlockPiece? currentBlock;

  TetrominoType? nextBlockType;

  int score = 0;
  int height = 0;
  int lives = 3;

  bool gameEnded = false;

  double balanceDanger = 0.0;

  bool pausedState = false;

  double _lastNotifiedDanger = 0.0;
  int _lastNotifiedScore = 0;
  int _lastNotifiedHeight = 0;
  int _lastNotifiedLives = 0;

  static const double collapseAngle = 0.55;

@override
void onTapDown(TapDownEvent event) {
  super.onTapDown(event);

  if (currentBlock == null) return;
  if (currentBlock!.isPlaced) return;

  final now = DateTime.now();

  if (lastTap != null &&
      now.difference(lastTap!).inMilliseconds < 250) {
    currentBlock!.rotate();
  } else {
    currentBlock!.isMovingHorizontally = false;
    currentBlock!.drop();
  }

  lastTap = now;
}

  @override
  void update(double dt) {
    super.update(dt);

    if (gameEnded || pausedState) return;

    _checkCurrentBlockLanding();
  }

  @override
  void resumeEngine() {
    if (!gameEnded) {
      pausedState = false;
      super.resumeEngine();
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    super.onDragUpdate(event);

    if (currentBlock == null) return;
    if (currentBlock!.isPlaced) return;

    currentBlock!.position.x += event.localDelta.x;

    // screen bounds with padding
    currentBlock!.position.x = currentBlock!.position.x.clamp(
      20.0,
      size.x - currentBlock!.size.x - 20.0,
    );
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);

    if (currentBlock == null) return;
    if (currentBlock!.isPlaced) return;

    // Swipe down = Drop
    if (event.velocity.y > 500) {
      // currentBlock!.drop();
    }
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Fix: Use double values
    camera.viewfinder.anchor = Anchor.topLeft;

    sky = SkyBackground();
    await add(sky);

    towerStack = TowerStack();
    await add(towerStack);

    balanceBase = BalanceBase(position: Vector2(size.x / 2.0, size.y - 140.0));
    await add(balanceBase);

    nextBlockType = BlockPiece.randomType();

    spawnNextBlock();
  }

  void spawnNextBlock() {
    if (gameEnded) return;

    final type = nextBlockType ?? BlockPiece.randomType();

    nextBlockType = BlockPiece.randomType();

    currentBlock = BlockPiece(
      type: type,
      position: Vector2(
  30,
  100,
),
      game: this,
    );

    add(currentBlock!);

    _notifyUIUpdate();
  }

  void _checkCurrentBlockLanding() {
    if (currentBlock == null) return;
    if (!currentBlock!.isDropping) return;

    // Add threshold to prevent floating blocks
    double landingY;

if (towerStack.blocks.isEmpty) {
  landingY =
      balanceBase.position.y - 20;
} else {
  final topBlock = towerStack.blocks.last;

  landingY = topBlock.position.y;
}

    if (currentBlock!.position.y + currentBlock!.size.y >= landingY) {
      currentBlock!.isDropping = false;

      currentBlock!.position.y =
          landingY - currentBlock!.size.y; // Snap to position

      final success = towerStack.addBlock(currentBlock!, balanceBase.position);

      if (!success) {
        collapseTower();
        return;
      }

      score +=
    (10 *
            towerStack
                .alignmentBonus(
                    currentBlock!))
        .toInt();
      height = towerStack.stackHeight;

      spawnNextBlock();
      _updateTowerPhysics();
      _notifyUIUpdate();
    }
  }

  void _updateTowerPhysics() {
    balanceBase.setTilt(towerStack.towerAngle);
    balanceDanger = towerStack.dangerLevel;

    if (towerStack.isCollapsed || towerStack.towerAngle.abs() > collapseAngle) {
      collapseTower();
    }

    _notifyUIUpdate();
  }

  void _notifyUIUpdate() {
    // Only notify when significant changes occur
    bool needsUpdate = false;

    if ((balanceDanger - _lastNotifiedDanger).abs() > 0.05) {
      _lastNotifiedDanger = balanceDanger;
      needsUpdate = true;
    }

    if (score != _lastNotifiedScore) {
      _lastNotifiedScore = score;
      needsUpdate = true;
    }

    if (height != _lastNotifiedHeight) {
      _lastNotifiedHeight = height;
      needsUpdate = true;
    }

    if (lives != _lastNotifiedLives) {
      _lastNotifiedLives = lives;
      needsUpdate = true;
    }

    if (needsUpdate) {
      uiNotifier.value++;
    }
  }

  void collapseTower() {
    if (gameEnded) return;

    balanceBase.collapse();
    lives--;

    _notifyUIUpdate();

    if (lives <= 0) {
      gameOver();
      return;
    }

    Future.delayed(const Duration(milliseconds: 1), () {
      if (!gameEnded) {
        resetRound();
      }
    });
    camera.viewfinder.position.add(
  Vector2(
    random.nextDouble() * 10 - 5,
    0,
  ),
);
  }

  void resetRound() {
    towerStack.clear();

    for (final component in children.whereType<BlockPiece>().toList()) {
      component.removeFromParent();
    }

    balanceBase.resetBase();

    currentBlock = null;

    spawnNextBlock();

    _notifyUIUpdate();
  }

  void gameOver() {
  gameEnded = true;

  overlays.add('GAME_OVER');

  pauseEngine();
}

void resetGame() {
  overlays.remove('GAME_OVER');
  overlays.remove('PAUSE');

  score = 0;
  height = 0;
  lives = 3;

  balanceDanger = 0;

  gameEnded = false;
  pausedState = false;

  towerStack.clear();

  balanceBase.resetBase();

  for (final block in children.whereType<BlockPiece>().toList()) {
    block.removeFromParent();
  }

  currentBlock = null;

  nextBlockType = BlockPiece.randomType();

  super.resumeEngine();

  spawnNextBlock();

  _notifyUIUpdate();
}

void togglePause() {
  if (gameEnded) return;

  if (pausedState) {
    overlays.remove('PAUSE');
    resumeEngine();
  } else {
    overlays.add('PAUSE');
    pauseEngine();
  }
}

  @override
  void pauseEngine() {
    if (!gameEnded) {
      pausedState = true;
      super.pauseEngine();
      _notifyUIUpdate();
    }
  }
}
