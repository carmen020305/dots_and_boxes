# Dots and Boxes

Multiplayer game for 2 to 4 players, made with Flutter and a Dart server. The app and the server talk through WebSockets.

## How to play

- Players take turns drawing a line between two neighbouring dots.
- The player who draws the fourth side of a box wins the box and plays again.
- When all the boxes are taken, the player with the most boxes wins.

## Start the server

```
cd server
dart main.dart
```

The server runs on port 8090.

## Start the app

Run this in a new terminal for each player:

```
cd app
flutter run -d chrome
```

## Start a game

1. One player writes a name, picks the board size and creates a room.
2. The other players write their names and join with the room code.
3. The player who created the room starts the game.

## Project structure

- `app`: the Flutter app
- `server`: the Dart server, which keeps the rooms and checks every move

## Author

Carmen-Ana-Maria Ioniță, 1231ED