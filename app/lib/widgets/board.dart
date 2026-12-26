import 'package:flutter/material.dart';

const double boardPadding = 24;

const List<Color> playerColors = [
  Color(0xFF2457C5),
  Color(0xFFD1383D),
  Color(0xFF1E8A5A),
  Color(0xFF8A3FB0),
];

class Board extends StatelessWidget {
  final int size;
  final List<List<int>> horizontal;
  final List<List<int>> vertical;
  final List<List<int>> boxes;
  final void Function(String kind, int row, int col) onLineTap;

  const Board({
    super.key,
    required this.size,
    required this.horizontal,
    required this.vertical,
    required this.boxes,
    required this.onLineTap,
  });

  void handleTap(Offset position, double side) {
    final double gap = (side - 2 * boardPadding) / size;
    final double x = (position.dx - boardPadding) / gap;
    final double y = (position.dy - boardPadding) / gap;

    final int horizontalRow = y.round().clamp(0, size);
    final int horizontalCol = x.floor().clamp(0, size - 1);
    final double horizontalDistance = (y - horizontalRow).abs();

    final int verticalRow = y.floor().clamp(0, size - 1);
    final int verticalCol = x.round().clamp(0, size);
    final double verticalDistance = (x - verticalCol).abs();

    if (horizontalDistance < verticalDistance) {
      if (horizontalDistance < 0.35) {
        onLineTap('horizontal', horizontalRow, horizontalCol);
      }
    } else {
      if (verticalDistance < 0.35) {
        onLineTap('vertical', verticalRow, verticalCol);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double side = constraints.maxWidth;
          return GestureDetector(
            onTapUp: (details) => handleTap(details.localPosition, side),
            child: CustomPaint(
              size: Size(side, side),
              painter: BoardPainter(
                size: size,
                horizontal: horizontal,
                vertical: vertical,
                boxes: boxes,
              ),
            ),
          );
        },
      ),
    );
  }
}

class BoardPainter extends CustomPainter {
  final int size;
  final List<List<int>> horizontal;
  final List<List<int>> vertical;
  final List<List<int>> boxes;

  BoardPainter({
    required this.size,
    required this.horizontal,
    required this.vertical,
    required this.boxes,
  });

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final double gap = (canvasSize.width - 2 * boardPadding) / size;

    Offset dot(int row, int col) {
      return Offset(boardPadding + col * gap, boardPadding + row * gap);
    }

    void drawLine(Offset start, Offset end, int owner) {
      final Paint paint = Paint();
      paint.strokeCap = StrokeCap.round;
      if (owner == -1) {
        paint.color = const Color(0xFFDCE3EC);
        paint.strokeWidth = 3;
      } else {
        paint.color = playerColors[owner];
        paint.strokeWidth = 7;
      }
      canvas.drawLine(start, end, paint);
    }

    for (int row = 0; row < size; row++) {
      for (int col = 0; col < size; col++) {
        final int owner = boxes[row][col];
        if (owner != -1) {
          final Paint boxPaint = Paint();
          boxPaint.color = playerColors[owner].withAlpha(70);
          canvas.drawRect(
            Rect.fromPoints(dot(row, col), dot(row + 1, col + 1)),
            boxPaint,
          );
        }
      }
    }

    for (int row = 0; row <= size; row++) {
      for (int col = 0; col < size; col++) {
        drawLine(dot(row, col), dot(row, col + 1), horizontal[row][col]);
      }
    }

    for (int row = 0; row < size; row++) {
      for (int col = 0; col <= size; col++) {
        drawLine(dot(row, col), dot(row + 1, col), vertical[row][col]);
      }
    }

    final Paint dotPaint = Paint();
    dotPaint.color = const Color(0xFF22304F);
    for (int row = 0; row <= size; row++) {
      for (int col = 0; col <= size; col++) {
        canvas.drawCircle(dot(row, col), 7, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(BoardPainter oldDelegate) {
    return true;
  }
}