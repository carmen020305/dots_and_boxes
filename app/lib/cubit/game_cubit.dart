import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/room_info.dart';

class GameState {
  final RoomInfo? room;
  final String error;

  const GameState({this.room, this.error = ''});
}

class GameCubit extends Cubit<GameState> {
  GameCubit() : super(const GameState());

  WebSocketChannel? channel;
  StreamSubscription<dynamic>? subscription;
  bool connecting = false;

  String serverAddress() {
    if (kIsWeb) {
      return 'ws://localhost:8090';
    }
    return 'ws://10.0.2.2:8090';
  }

  Future<void> connectAndSend(Map<String, dynamic> message) async {
    if (connecting) {
      return;
    }
    connecting = true;
    disconnect();
    try {
      final WebSocketChannel newChannel =
          WebSocketChannel.connect(Uri.parse(serverAddress()));
      await newChannel.ready;
      channel = newChannel;
      subscription = newChannel.stream.listen(
        onMessage,
        onDone: onConnectionLost,
        onError: (error) => onConnectionLost(),
      );
      send(message);
    } catch (error) {
      emit(const GameState());
      emit(GameState(error: 'Could not reach the server'));
    }
    connecting = false;
  }

  void onMessage(dynamic data) {
    final Map<String, dynamic> message = jsonDecode(data);
    if (message['type'] == 'error') {
      emit(GameState(room: state.room, error: message['message']));
    } else {
      emit(GameState(room: RoomInfo.fromJson(message)));
    }
  }

  void onConnectionLost() {
    disconnect();
    emit(GameState(error: 'The connection was lost'));
  }

  void send(Map<String, dynamic> message) {
    channel?.sink.add(jsonEncode(message));
  }

  void createRoom(String name, int size) {
    connectAndSend({'type': 'create', 'name': name, 'size': size});
  }

  void joinRoom(String name, String code) {
    connectAndSend({'type': 'join', 'name': name, 'code': code});
  }

  void startGame() {
    send({'type': 'start'});
  }

  void playLine(String kind, int row, int col) {
    send({'type': 'move', 'kind': kind, 'row': row, 'col': col});
  }

  void leaveRoom() {
    disconnect();
    emit(const GameState());
  }

  void disconnect() {
    subscription?.cancel();
    channel?.sink.close();
    subscription = null;
    channel = null;
  }
}