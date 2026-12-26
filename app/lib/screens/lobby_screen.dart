import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/game_cubit.dart';
import '../models/room_info.dart';
import '../widgets/board.dart';
import '../widgets/player_card.dart';

class LobbyScreen extends StatelessWidget {
  final RoomInfo room;

  const LobbyScreen({super.key, required this.room});

  @override
  Widget build(BuildContext context) {
    final GameCubit cubit = context.read<GameCubit>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Waiting room'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: cubit.leaveRoom,
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Room code'),
            SelectableText(
              room.code,
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                letterSpacing: 8,
              ),
            ),
            const SizedBox(height: 24),
            for (int i = 0; i < room.players.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: PlayerCard(
                  player: room.players[i],
                  color: playerColors[i],
                  active: i == room.you,
                  showScore: false,
                ),
              ),
            const SizedBox(height: 24),
            if (room.players.length < 2)
              const Text('Waiting for another player')
            else if (room.you == room.host)
              FilledButton(
                onPressed: cubit.startGame,
                child: const Text('Start the game'),
              )
            else
              const Text('Waiting for the host to start'),
          ],
        ),
      ),
    );
  }
}