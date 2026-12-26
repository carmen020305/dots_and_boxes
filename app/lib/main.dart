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
  late List<List<int>> horizontal;
  late List<List<int>> vertical;

  @override
  void initState() {
    super.initState();
    horizontal = makeGrid(size + 1, size);
    vertical = makeGrid(size, size + 1);
  }

  List<List<int>> makeGrid(int rows, int cols) {
    return List.generate(rows, (row) => List.filled(cols, -1));
  }

  void playLine(String kind, int row, int col) {
    setState(() {
      if (kind == 'horizontal') {
        horizontal[row][col] = 0;
      } else {
        vertical[row][col] = 0;
      }
    });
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
            child: Board(
              size: size,
              horizontal: horizontal,
              vertical: vertical,
              onLineTap: playLine,
            ),
          ),
        ),
      ),
    );
  }
}