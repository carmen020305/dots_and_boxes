class PlayerInfo {
  final String name;
  final int score;
  final bool connected;

  PlayerInfo.fromJson(Map<String, dynamic> json)
      : name = json['name'],
        score = json['score'],
        connected = json['connected'];
}

List<List<int>> readGrid(List<dynamic> rows) {
  return rows.map((row) => List<int>.from(row)).toList();
}

class RoomInfo {
  final String code;
  final int you;
  final int host;
  final int size;
  final int turn;
  final bool started;
  final bool finished;
  final List<List<int>> horizontal;
  final List<List<int>> vertical;
  final List<List<int>> boxes;
  final List<PlayerInfo> players;

  RoomInfo.fromJson(Map<String, dynamic> json)
      : code = json['code'],
        you = json['you'],
        host = json['host'],
        size = json['game']['size'],
        turn = json['game']['turn'],
        started = json['game']['started'],
        finished = json['game']['finished'],
        horizontal = readGrid(json['game']['horizontal']),
        vertical = readGrid(json['game']['vertical']),
        boxes = readGrid(json['game']['boxes']),
        players = List<dynamic>.from(json['game']['players'])
            .map((player) => PlayerInfo.fromJson(player))
            .toList();
}