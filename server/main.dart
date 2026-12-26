import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'game.dart';

final Map<String, Room> rooms = {};
final Random random = Random();

void send(Player player, Map<String, dynamic> message) {
  if (player.socket.readyState == WebSocket.open) {
    player.socket.add(jsonEncode(message));
  }
}

void sendError(Player player, String text) {
  send(player, {'type': 'error', 'message': text});
}

void broadcast(Room room) {
  final List<Player> connected = room.game.connectedPlayers();
  for (final Player player in connected) {
    send(player, {
      'type': 'state',
      'code': room.code,
      'you': room.game.players.indexOf(player),
      'host': room.game.players.indexOf(connected.first),
      'game': room.game.toJson(),
    });
  }
}

String newCode() {
  const String letters = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
  String code = '';
  while (code == '' || rooms.containsKey(code)) {
    code = '';
    for (int i = 0; i < 4; i++) {
      code = code + letters[random.nextInt(letters.length)];
    }
  }
  return code;
}

void enterRoom(Player player, Room room, String name) {
  player.name = name;
  player.room = room;
  room.game.players.add(player);
  print('$name entered room ${room.code}');
  broadcast(room);
}

void createRoom(Player player, String name, int size) {
  if (size < 3 || size > 6) {
    sendError(player, 'The board size must be between 3 and 6');
    return;
  }
  final Room room = Room(newCode(), Game(size));
  rooms[room.code] = room;
  enterRoom(player, room, name);
}

void joinRoom(Player player, String name, String code) {
  final Room? room = rooms[code.trim().toUpperCase()];
  if (room == null) {
    sendError(player, 'There is no room with this code');
  } else if (room.game.started) {
    sendError(player, 'This game has already started');
  } else if (room.game.players.length >= 4) {
    sendError(player, 'This room is full');
  } else {
    enterRoom(player, room, name);
  }
}

void startGame(Player player, Room room) {
  final Game game = room.game;
  final List<Player> connected = game.connectedPlayers();
  if (connected.first != player) {
    sendError(player, 'Only the host can start the game');
  } else if (game.started && !game.finished) {
    sendError(player, 'The game is already running');
  } else if (connected.length < 2) {
    sendError(player, 'You need at least 2 players');
  } else {
    game.players.removeWhere((other) => !other.connected);
    game.reset();
    game.started = true;
    broadcast(room);
  }
}

void leaveRoom(Player player) {
  final Room? room = player.room;
  if (room == null) {
    return;
  }
  player.room = null;
  player.connected = false;
  print('${player.name} left room ${room.code}');

  final Game game = room.game;
  final List<Player> connected = game.connectedPlayers();
  if (connected.isEmpty) {
    rooms.remove(room.code);
    return;
  }
  if (!game.started) {
    game.players.remove(player);
  } else if (connected.length == 1) {
    game.finished = true;
  } else if (!game.players[game.turn].connected) {
    game.nextTurn();
  }
  broadcast(room);
}

void handleMessage(Player player, String text) {
  final Map<String, dynamic> message = jsonDecode(text);
  final String type = message['type'];
  final Room? room = player.room;

  if (type == 'create' || type == 'join') {
    final String name = message['name'].trim();
    if (room != null) {
      sendError(player, 'You are already in a room');
    } else if (name == '') {
      sendError(player, 'Please enter your name');
    } else if (type == 'create') {
      createRoom(player, name, message['size']);
    } else {
      joinRoom(player, name, message['code']);
    }
  } else if (room == null) {
    sendError(player, 'Join a room first');
  } else if (type == 'start') {
    startGame(player, room);
  } else if (type == 'move') {
    final String problem = room.game.play(
      player,
      message['kind'],
      message['row'],
      message['col'],
    );
    if (problem == '') {
      broadcast(room);
    } else {
      sendError(player, problem);
    }
  }
}

void handleSocket(WebSocket socket) {
  final Player player = Player(socket);
  socket.pingInterval = const Duration(seconds: 20);
  socket.listen(
    (data) {
      try {
        handleMessage(player, data);
      } catch (error) {
        print(error);
        sendError(player, 'The message is not valid');
      }
    },
    onDone: () => leaveRoom(player),
    onError: (error) => leaveRoom(player),
  );
}

Future<void> main() async {
  final HttpServer server = await HttpServer.bind(InternetAddress.anyIPv4, 8090);
  print('Server is running on port 8090');

  await for (final HttpRequest request in server) {
    if (WebSocketTransformer.isUpgradeRequest(request)) {
      handleSocket(await WebSocketTransformer.upgrade(request));
    } else {
      request.response.write('Dots and Boxes server is running');
      await request.response.close();
    }
  }
}