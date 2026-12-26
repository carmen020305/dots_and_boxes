import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/game_cubit.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  int size = 4;

  @override
  void dispose() {
    nameController.dispose();
    codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final GameCubit cubit = context.read<GameCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Dots and Boxes')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              TextField(
                controller: nameController,
                maxLength: 12,
                decoration: const InputDecoration(
                  labelText: 'Your name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<int>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: 3, label: Text('3 x 3')),
                  ButtonSegment(value: 4, label: Text('4 x 4')),
                  ButtonSegment(value: 5, label: Text('5 x 5')),
                  ButtonSegment(value: 6, label: Text('6 x 6')),
                ],
                selected: {size},
                onSelectionChanged: (selection) {
                  setState(() {
                    size = selection.first;
                  });
                },
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => cubit.createRoom(nameController.text, size),
                child: const Text('Create a room'),
              ),
              const SizedBox(height: 40),
              TextField(
                controller: codeController,
                maxLength: 4,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Room code',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () =>
                    cubit.joinRoom(nameController.text, codeController.text),
                child: const Text('Join a room'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}