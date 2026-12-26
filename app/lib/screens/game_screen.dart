import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/game_cubit.dart';
import '../models/room_info.dart';
import '../widgets/board.dart';
import '../widgets/player_card.dart';

class GameScreen extends StatelessWidget {
  final RoomInfo room;

  const GameScreen({super.key, required this.room});

  int connectedCount() {
    return room.players.where((player) => player.connected).length;
  }

  String statusText() {
    if (!room.finished) {
      if (room.turn == room.you) {
        return 'Your turn';
      }
      return '${room.players[room.turn].name} plays';
    }

    int total = 0;
    int best = 0;
    for (final PlayerInfo player in room.players) {
      total = total + player.score;
      if (player.score > best) {
        best = player.score;
      }
    }
    if (total < room.size * room.size) {
      return 'The other players left';
    }

    final List<PlayerInfo> winners =
        room.players.where((player) => player.score == best).toList();
    if (winners.length > 1) {
      return 'It is a draw!';
    }
    return '${winners.first.name} wins!';
  }

  @override
  Widget build(BuildContext context) {
    final GameCubit cubit = context.read<GameCubit>();
    return Scaffold(
      appBar: AppBar(
        title: Text('Room ${room.code}'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: cubit.leaveRoom,
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              children: [
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (int i = 0; i < room.players.length; i++)
                      PlayerCard(
                        player: room.players[i],
                        color: playerColors[i],
                        active: !room.finished && i == room.turn,
                        showScore: true,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(statusText(), style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 12),
                Expanded(
                  child: Center(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFDCE3EC)),
                      ),
                      child: Board(
                        size: room.size,
                        horizontal: room.horizontal,
                        vertical: room.vertical,
                        boxes: room.boxes,
                        onLineTap: cubit.playLine,
                      ),
                    ),
                  ),
                ),
                if (room.finished &&
                    room.you == room.host &&
                    connectedCount() > 1)
                  FilledButton(
                    onPressed: cubit.startGame,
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