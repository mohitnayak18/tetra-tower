import 'package:flutter/material.dart';
import 'block_piece.dart';

class TetrominoPreview extends StatelessWidget {
  final TetrominoType? nextPiece;

  const TetrominoPreview({
    super.key,
    required this.nextPiece,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      height: 110,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(.45),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(.15),
        ),
      ),
      child: Column(
        children: [
          const Text(
            'NEXT',
            style: TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: Center(
              child: CustomPaint(
                size: const Size(70, 70),
                painter: TetrominoPreviewPainter(
                  nextPiece,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TetrominoPreviewPainter extends CustomPainter {
  final TetrominoType? type;

  TetrominoPreviewPainter(this.type);

  static const double cell = 14;

  @override
  void paint(Canvas canvas, Size size) {
    if (type == null) return;

    final shape = _shape(type!);

    final paint = Paint()
      ..color = _color(type!);

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.black26;

    final rows = shape.length;
    final cols = shape[0].length;

    final startX =
        (size.width - cols * cell) / 2;

    final startY =
        (size.height - rows * cell) / 2;

    for (int y = 0; y < rows; y++) {
      for (int x = 0; x < cols; x++) {
        if (shape[y][x] == 0) continue;

        final rect = Rect.fromLTWH(
          startX + x * cell,
          startY + y * cell,
          cell - 1,
          cell - 1,
        );

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect,
            const Radius.circular(3),
          ),
          paint,
        );

        canvas.drawRRect(
          RRect.fromRectAndRadius(
            rect,
            const Radius.circular(3),
          ),
          borderPaint,
        );

        canvas.drawRect(
          Rect.fromLTWH(
            rect.left + 1,
            rect.top + 1,
            rect.width * .45,
            rect.height * .2,
          ),
          Paint()
            ..color =
                Colors.white.withOpacity(.18),
        );
      }
    }
  }

  Color _color(TetrominoType type) {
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

  List<List<int>> _shape(TetrominoType type) {
    switch (type) {
      case TetrominoType.I:
        return [
          [1, 1, 1, 1]
        ];

      case TetrominoType.O:
        return [
          [1, 1],
          [1, 1]
        ];

      case TetrominoType.T:
        return [
          [1, 1, 1],
          [0, 1, 0]
        ];

      case TetrominoType.L:
        return [
          [1, 0],
          [1, 0],
          [1, 1]
        ];

      case TetrominoType.J:
        return [
          [0, 1],
          [0, 1],
          [1, 1]
        ];

      case TetrominoType.S:
        return [
          [0, 1, 1],
          [1, 1, 0]
        ];

      case TetrominoType.Z:
        return [
          [1, 1, 0],
          [0, 1, 1]
        ];
    }
  }

  @override
  bool shouldRepaint(
      covariant CustomPainter oldDelegate) {
    return true;
  }
}