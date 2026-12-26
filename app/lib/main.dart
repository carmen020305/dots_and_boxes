import 'package:flutter/material.dart';
import 'widgets/board.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dots and Boxes',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2457C5)),
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final int size = 4;
  final List<String> names = ['Blue', 'Red'];
  late List<List<int>> horizontal;
  late List<List<int>> vertical;
  late List<List<int>> boxes;
  late List<int> scores;
  int turn = 0;

  @override
  void initState() {
    super.initState();
    resetGame();
  }

  void resetGame() {
    horizontal = makeGrid(size + 1, size);
    vertical = makeGrid(size, size + 1);
    boxes = makeGrid(size, size);
    scores = [0, 0];
    turn = 0;
  }

  List<List<int>> makeGrid(int rows, int cols) {
    return List.generate(rows, (row) => List.filled(cols, -1));
  }

  int closeBox(int row, int col) {
    if (row < 0 || row >= size || col < 0 || col >= size) {
      return 0;
    }
    if (horizontal[row][col] == -1 || horizontal[row + 1][col] == -1) {
      return 0;
    }
    if (vertical[row][col] == -1 || vertical[row][col + 1] == -1) {
      return 0;
    }
    boxes[row][col] = turn;
    return 1;
  }

  void playLine(String kind, int row, int col) {
    final List<List<int>> lines = kind == 'horizontal' ? horizontal : vertical;
    if (lines[row][col] != -1) {
      return;
    }
    setState(() {
      lines[row][col] = turn;
      int closed = closeBox(row, col);
      if (kind == 'horizontal') {
        closed = closed + closeBox(row - 1, col);
      } else {
        closed = closed + closeBox(row, col - 1);
      }
      scores[turn] = scores[turn] + closed;
      if (closed == 0) {
        turn = 1 - turn;
      }
    });
  }

  bool isFinished() {
    return scores[0] + scores[1] == size * size;
  }

  String statusText() {
    if (!isFinished()) {
      return '${names[turn]} plays';
    }
    if (scores[0] == scores[1]) {
      return 'It is a draw!';
    }
    if (scores[0] > scores[1]) {
      return '${names[0]} wins!';
    }
    return '${names[1]} wins!';
  }

  Widget scoreText(int player) {
    return Text(
      '${names[player]}: ${scores[player]}',
      style: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.bold,
        color: playerColors[player],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dots and Boxes')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [scoreText(0), scoreText(1)],
                ),
                const SizedBox(height: 12),
                Text(statusText(), style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 12),
                Expanded(
                  child: Center(
                    child: Board(
                      size: size,
                      horizontal: horizontal,
                      vertical: vertical,
                      boxes: boxes,
                      onLineTap: playLine,
                    ),
                  ),
                ),
                if (isFinished())
                  FilledButton(
                    onPressed: () => setState(resetGame),
                    child: const Text('Play again'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}