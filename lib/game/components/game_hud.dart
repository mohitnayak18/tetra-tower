import 'package:flutter/material.dart';
import 'block_piece.dart';

class GameHud extends StatelessWidget {
  final int score;
  final int height;
  final int lives;
  final double dangerLevel;
  final TetrominoType? nextBlock;
  final VoidCallback onPause;

  const GameHud({
    super.key,
    required this.score,
    required this.height,
    required this.lives,
    required this.dangerLevel,
    required this.nextBlock,
    required this.onPause,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: IgnorePointer(
        ignoring: false,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              _topBar(),
              const SizedBox(height: 12),
              _dangerBar(),
              const Spacer(),
              _bottomPanel(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar() {
    return Row(
      children: [
        _livesWidget(),
        const Spacer(),
        _scoreWidget(),
        const SizedBox(width: 12),
        _pauseButton(),
      ],
    );
  }

  Widget _livesWidget() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: _panelDecoration(),
      child: Row(
        children: [
          for (int i = 0; i < lives; i++)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: Icon(Icons.favorite, color: Colors.red, size: 22),
            ),
          if (lives == 0)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 2),
              child: Icon(Icons.favorite_border, color: Colors.grey, size: 22),
            ),
        ],
      ),
    );
  }

  Widget _scoreWidget() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'SCORE',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white70,
            ),
          ),
          Text(
            '$score',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 208, 95, 95),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pauseButton() {
    return Container(
      decoration: _panelDecoration(),
      child: IconButton(
        onPressed: onPause,
        icon: const Icon(Icons.pause, color: Colors.white),
      ),
    );
  }

  Widget _dangerBar() {
    Color barColor = Colors.green;
    String dangerText = 'STABLE';

    if (dangerLevel > 0.45) {
      barColor = Colors.orange;
      dangerText = 'UNSTABLE';
    }

    if (dangerLevel > 0.75) {
      barColor = Colors.red;
      dangerText = 'DANGER!';
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _panelDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'BALANCE',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Text(
                dangerText,
                style: TextStyle(
                  color: barColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: LinearProgressIndicator(
              value: dangerLevel,
              minHeight: 14,
              valueColor: AlwaysStoppedAnimation(barColor),
              backgroundColor: Colors.white.withValues(
                alpha: 0.2,
              ), // Fixed deprecated
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomPanel() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: _heightWidget()),
        const SizedBox(width: 12),
        _nextBlockWidget(),
      ],
    );
  }

  Widget _heightWidget() {
    return Container(
      height: 120,
      padding: const EdgeInsets.all(12),
      decoration: _panelDecoration(),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'HEIGHT',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$height',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _nextBlockWidget() {
    return Container(
      width: 120,
      height: 120,
      padding: const EdgeInsets.all(8),
      decoration: _panelDecoration(),
      child: Column(
        children: [
          const Text(
            'NEXT',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Center(child: NextBlockPreview(type: nextBlock)),
          ),
        ],
      ),
    );
  }

  BoxDecoration _panelDecoration() {
    return BoxDecoration(
      color: Colors.black.withValues(alpha: 0.45), // Fixed deprecated
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.15),
      ), // Fixed deprecated
    );
  }
}

class NextBlockPreview extends StatelessWidget {
  final TetrominoType? type;

  const NextBlockPreview({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    if (type == null) {
      return const SizedBox();
    }

    return CustomPaint(
      size: const Size(70, 70),
      painter: _TetrominoPainter(type!),
    );
  }
}

class _TetrominoPainter extends CustomPainter {
  final TetrominoType type;

  _TetrominoPainter(this.type);

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 16.0;

    final shape = _shape();

    final paint = Paint()..color = _color();

    for (int y = 0; y < shape.length; y++) {
      for (int x = 0; x < shape[y].length; x++) {
        if (shape[y][x] == 0) continue;

        final rect = Rect.fromLTWH(x * cell, y * cell, cell - 2, cell - 2);

        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          paint,
        );
      }
    }
  }

  Color _color() {
    switch (type) {
      case TetrominoType.I:
        return Colors.cyan;
      case TetrominoType.O:
        return Colors.yellow;
      case TetrominoType.T:
        return Colors.purple;
      case TetrominoType.L:
        return Colors.orange;
      case TetrominoType.J:
        return Colors.blue;
      case TetrominoType.S:
        return Colors.green;
      case TetrominoType.Z:
        return Colors.red;
    }
  }

  List<List<int>> _shape() {
    switch (type) {
      case TetrominoType.I:
        return [
          [1, 1, 1, 1],
        ];
      case TetrominoType.O:
        return [
          [1, 1],
          [1, 1],
        ];
      case TetrominoType.T:
        return [
          [1, 1, 1],
          [0, 1, 0],
        ];
      case TetrominoType.L:
        return [
          [1, 0],
          [1, 0],
          [1, 1],
        ];
      case TetrominoType.J:
        return [
          [0, 1],
          [0, 1],
          [1, 1],
        ];
      case TetrominoType.S:
        return [
          [0, 1, 1],
          [1, 1, 0],
        ];
      case TetrominoType.Z:
        return [
          [1, 1, 0],
          [0, 1, 1],
        ];
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
