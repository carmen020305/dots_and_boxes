import 'dart:io';

class Player {
  final WebSocket socket;
  String name = '';
  int score = 0;
  bool connected = true;
  Room? room;

  Player(this.socket);
}

class Room {
  final String code;
  final Game game;

  Room(this.code, this.game);
}

class Game {
  final int size;
  final List<Player> players = [];
  List<List<int>> horizontal = [];
  List<List<int>> vertical = [];
  List<List<int>> boxes = [];
  int turn = 0;
  bool started = false;
  bool finished = false;

  Game(this.size) {
    reset();
  }

  void reset() {
    horizontal = makeGrid(size + 1, size);
    vertical = makeGrid(size, size + 1);
    boxes = makeGrid(size, size);
    turn = 0;
    finished = false;
    for (final Player player in players) {
      player.score = 0;
    }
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

  String play(Player player, String kind, int row, int col) {
    if (!started || finished) {
      return 'The game is not running';
    }
    if (players.indexOf(player) != turn) {
      return 'It is not your turn';
    }
    final List<List<int>> lines = kind == 'horizontal' ? horizontal : vertical;
    if (row < 0 || row >= lines.length || col < 0 || col >= lines[row].length) {
      return 'This line is outside the board';
    }
    if (lines[row][col] != -1) {
      return 'This line is already drawn';
    }

    lines[row][col] = turn;
    int closed = closeBox(row, col);
    if (kind == 'horizontal') {
      closed = closed + closeBox(row - 1, col);
    } else {
      closed = closed + closeBox(row, col - 1);
    }
    player.score = player.score + closed;

    if (boardFull()) {
      finished = true;
    } else if (closed == 0) {
      nextTurn();
    }
    return '';
  }

  bool boardFull() {
    int total = 0;
    for (final Player player in players) {
      total = total + player.score;
    }
    return total == size * size;
  }

  void nextTurn() {
    for (int i = 0; i < players.length; i++) {
      turn = (turn + 1) % players.length;
      if (players[turn].connected) {
        return;
      }
    }
  }

  List<Player> connectedPlayers() {
    return players.where((player) => player.connected).toList();
  }

  Map<String, dynamic> toJson() {
    return {
      'size': size,
      'started': started,
      'finished': finished,
      'turn': turn,
      'horizontal': horizontal,
      'vertical': vertical,
      'boxes': boxes,
      'players': players.map((player) {
        return {
          'name': player.name,
          'score': player.score,
          'connected': player.connected,
        };
      }).toList(),
    };
  }
}