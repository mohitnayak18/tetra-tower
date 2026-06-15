import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'package:tetratower/game/components/game_overlay.dart';
import 'package:tetratower/game/components/game_hud.dart';
import 'package:tetratower/game/tetra_tower_game.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const TetraTowerApp());
}

class TetraTowerApp extends StatelessWidget {
  const TetraTowerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tetra Tower',
      theme: ThemeData(useMaterial3: true),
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
  late final TetraTowerGame game;

  @override
  void initState() {
    super.initState();
    game = TetraTowerGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          GameWidget(
  game: game,
  overlayBuilderMap: {

    'HUD': (_, game) {
      final g = game as TetraTowerGame;

      return AnimatedBuilder(
        animation: g.uiNotifier,
        builder: (_, __) {
          return GameHud(
            score: g.score,
            height: g.height,
            lives: g.lives,
            dangerLevel: g.balanceDanger,
            nextBlock: g.nextBlockType,
            onPause: () {
              g.togglePause();
            },
          );
        },
      );
    },

    'GAME_OVER': (_, game) {
      return GameOverOverlay(
        game: game as TetraTowerGame,
      );
    },

    'PAUSE': (_, game) {
      return PauseOverlay(
        game: game as TetraTowerGame,
      );
    },
  },

  initialActiveOverlays: const [
    'HUD',
  ],
)
        ],
      ),
    );
  }
}

class HudOverlay extends StatelessWidget {
  final TetraTowerGame game;

  const HudOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: AnimatedBuilder(
        animation: game.uiNotifier,
        builder: (_, __) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.favorite, color: Colors.red),
                    const SizedBox(width: 4),
                    Text(
                      '${game.lives}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Score ${game.score}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                LinearProgressIndicator(
                  value: game.balanceDanger,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(20),
                ),

                const Spacer(),

                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Height : ${game.height}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}

class GameOverOverlay extends StatelessWidget {
  final TetraTowerGame game;

  const GameOverOverlay({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'GAME OVER',
              style: TextStyle(
                color: Colors.white,
                fontSize: 38,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Score : ${game.score}',
              style: const TextStyle(color: Colors.white, fontSize: 24),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                game.resetGame();
              },
              child: const Text('Play Again'),
            ),
          ],
        ),
      ),
    );
  }
}
