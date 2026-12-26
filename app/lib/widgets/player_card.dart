import 'package:flutter/material.dart';

import '../models/room_info.dart';

class PlayerCard extends StatelessWidget {
  final PlayerInfo player;
  final Color color;
  final bool active;
  final bool showScore;

  const PlayerCard({
    super.key,
    required this.player,
    required this.color,
    required this.active,
    required this.showScore,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: player.connected ? 1 : 0.4,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: active ? color : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 2),
        ),
        child: Text(
          showScore ? '${player.name}  ${player.score}' : player.name,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: active ? Colors.white : color,
          ),
        ),
      ),
    );
  }
}