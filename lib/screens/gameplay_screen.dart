import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/level_manager.dart';
import '../core/player.dart';
import '../core/enemy.dart';
import '../models/game_models.dart';

class GamePlayScreen extends StatefulWidget {
  final int levelNumber;

  const GamePlayScreen({super.key, required this.levelNumber});

  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen>
    with TickerProviderStateMixin {
  late LevelManager levelManager;
  late AnimationController gameLoopController;
  Player? player;
  List<Enemy> enemies = [];
  String? mapImagePath;
  String levelTitle = '';
  bool levelComplete = false;

  // Keep a mutable current level so we can load the next level inside this screen
  late int currentLevel;

  // Battle system
  int currentEnemyIndex = 0;
  Enemy? activeEnemy;
  bool inBattle = false;
  Quiz? currentQuiz;
  bool quizShown = false;

  // Input handling
  final Set<LogicalKeyboardKey> pressedKeys = {};
  // Mobile touch controls
  bool leftPressed = false;
  bool rightPressed = false;
  bool jumpTriggered = false;

  // Tweak: how many pixels above bottom to consider ground
  static const double _groundOffset = 20.0;

  @override
  void initState() {
    super.initState();

    // store starting level
    currentLevel = widget.levelNumber;

    // Force landscape mode while on gameplay screen so maps always show in landscape.
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    levelManager = LevelManager();

    // We'll load the level after we know camera dimensions (after first frame)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final size = MediaQuery.of(context).size;

      // Use entire available area for camera (we subtract AppBar height later if needed)
      levelManager.cameraWidth = size.width;
      // Reserve some for AppBar; make sure cameraHeight is positive
      levelManager.cameraHeight =
          (size.height - kToolbarHeight - 8).clamp(100.0, double.infinity);

      // load the level using helper so we can reposition sprites to the ground
      _loadLevel(currentLevel);
    });

    // Game loop for updates
    gameLoopController = AnimationController(
      duration: const Duration(milliseconds: 16), // ~60 FPS
      vsync: this,
    );
    gameLoopController.addListener(_updateGame);
    gameLoopController.repeat();

    // Listen to keyboard input (modern keyboard handlers)
    ServicesBinding.instance.keyboard.addHandler(_handleKeyEvent);
  }

  /// Loads a level into levelManager and positions player/enemies to the ground.
  /// Returns true when load succeeded, false otherwise.
  Future<bool> _loadLevel(int levelNum) async {
    try {
      // Ensure camera size is set; LevelManager relies on cameraWidth/cameraHeight
      if (levelManager.cameraWidth <= 0 || levelManager.cameraHeight <= 0) {
        // Fallback to MediaQuery if possible
        final mq = MediaQuery.of(context);
        levelManager.cameraWidth = mq.size.width;
        levelManager.cameraHeight = (mq.size.height - kToolbarHeight - 8)
            .clamp(100.0, double.infinity);
      }

      // Reset enemy index and flags
      currentEnemyIndex = 0;
      inBattle = false;
      quizShown = false;
      levelComplete = false;

      // Load via LevelManager (wrap in try/catch in case the requested level does not exist)
      levelManager.loadLevel(levelNum);

      // Refresh local references
      player = levelManager.player;
      enemies = levelManager.enemies;
      mapImagePath = levelManager.currentLevelConfig?.mapImagePath;
      levelTitle =
          levelManager.currentLevelConfig?.title ?? 'Level $levelNum';

      // Place player and enemies on the visible "ground" (slightly above bottom)
      if (player != null) {
        final targetY =
            (levelManager.cameraHeight - player!.height - _groundOffset)
                .clamp(0.0, double.infinity);
        player!.y = targetY;
      }

      for (final e in enemies) {
        e.y = (levelManager.cameraHeight - e.height - _groundOffset)
            .clamp(0.0, double.infinity);
        // ensure enemies are inside horizontal bounds
        e.x = e.x.clamp(
            0.0, (levelManager.cameraWidth - e.width).clamp(0.0, double.infinity));
      }

      if (enemies.isNotEmpty) {
        activeEnemy = enemies[0];
      } else {
        activeEnemy = null;
      }

      // Ensure the game loop is running
      if (!gameLoopController.isAnimating) {
        gameLoopController.repeat();
      }

      setState(() {});
      return true;
    } catch (e) {
      // If a level can't be loaded, show a message and don't pop the gameplay screen accidentally.
      if (mounted) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.showSnackBar(SnackBar(
          content: Text('Could not load level $levelNum: ${e.toString()}'),
        ));
      }
      return false;
    }
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      pressedKeys.add(event.logicalKey);
    } else if (event is KeyUpEvent) {
      pressedKeys.remove(event.logicalKey);
    }
    return false;
  }

  void _updateGame() {
    if (player != null && !inBattle) {
      // Determine horizontal input from keyboard or mobile buttons
      double moveDir = 0;
      if (pressedKeys.contains(LogicalKeyboardKey.arrowLeft) ||
          pressedKeys.contains(LogicalKeyboardKey.keyA) ||
          leftPressed) {
        moveDir = -1;
      }
      if (pressedKeys.contains(LogicalKeyboardKey.arrowRight) ||
          pressedKeys.contains(LogicalKeyboardKey.keyD) ||
          rightPressed) {
        moveDir = 1;
      }

      // Apply horizontal movement
      if (moveDir != 0) {
        player!.x += moveDir * player!.speed * 0.025;
      }
      player!.velocityX = moveDir * player!.speed;

      // Jump trigger (one-shot when button pressed)
      if (jumpTriggered) {
        player!.startJump();
        jumpTriggered = false;
      }

      // Apply physics update
      player!.update(0.025);

      // Clamp player to horizontal screen bounds using camera width
      double maxX = (levelManager.cameraWidth - player!.width);
      if (maxX.isNaN || maxX.isInfinite) {
        maxX = MediaQuery.of(context).size.width - player!.width;
      }
      player!.x = player!.x.clamp(0, maxX);

      // Keep player on ground if falling past it
      final groundY =
          (levelManager.cameraHeight - player!.height - _groundOffset)
              .clamp(0.0, double.infinity);
      if (player!.y > groundY) {
        player!.y = groundY;
      }

      // Check collision with active enemy
      if (activeEnemy != null && !activeEnemy!.isDefeated) {
        if (_checkCollision(player!, activeEnemy!)) {
          inBattle = true;
          if (!quizShown) {
            setState(() {});
            _showQuizBattle();
          }
        }
      }

      levelManager.update(0.016);
      levelComplete = levelManager.levelComplete;

      setState(() {});
    }
  }

  bool _checkCollision(Player p, Enemy e) {
    return (p.x < e.x + e.width &&
        p.x + p.width > e.x &&
        p.y < e.y + e.height &&
        p.y + p.height > e.y);
  }

  // Show the quiz dialog. Pauses game loop and shows a large dialog aligned for mobile.
  void _showQuizBattle() {
    if (activeEnemy == null || activeEnemy!.quizzes.isEmpty) return;

    currentQuiz = activeEnemy!.quizzes.first;
    quizShown = true;

    // Pause game loop while dialog is shown
    if (gameLoopController.isAnimating) {
      gameLoopController.stop();
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final mq = MediaQuery.of(dialogContext).size;
        final dialogWidth = mq.width * 0.82;
        final dialogHeight = mq.height * 0.86;

        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: dialogWidth,
              height: dialogHeight,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[900],
                borderRadius: BorderRadius.circular(14),
              ),
              child: _QuizBattleDialog(
                quiz: currentQuiz!,
                enemy: activeEnemy!,
                onAnswerSubmitted: _handleQuizAnswer,
              ),
            ),
          ),
        );
      },
    ).then((_) {
      // Resume loop if not already resumed by handlers
      if (mounted && !gameLoopController.isAnimating && !levelComplete) {
        gameLoopController.repeat();
      }

      // Ensure battle flags don't remain stuck if dialog dismissed
      quizShown = false;
      inBattle = false;
    });
  }

  // Handles both correct and incorrect answers.
  void _handleQuizAnswer(bool isCorrect) {
    // Close any open dialog
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }

    // Stop animations briefly while processing
    if (gameLoopController.isAnimating) {
      gameLoopController.stop();
    }

    if (isCorrect) {
      // Player attack animation and mark enemy defeated
      player?.currentAnimationState = 'attack';
      activeEnemy?.isDefeated = true;
      quizShown = false;
      inBattle = false;

      // Move player a bit left to avoid re-collision
      if (player != null) {
        player!.x = (player!.x - 30).clamp(0.0, levelManager.cameraWidth - player!.width);
        // ensure player sits on ground
        player!.y = (levelManager.cameraHeight - player!.height - _groundOffset)
            .clamp(0.0, double.infinity);
      }

      // Advance index to point to the next enemy (next enemy will be activated when continue pressed)
      currentEnemyIndex++;

      if (currentEnemyIndex < enemies.length) {
        // Pre-set next enemy for when player continues
        activeEnemy = enemies[currentEnemyIndex];

        Future.delayed(const Duration(milliseconds: 150), () {
          _showNextEnemyPopup();
        });
      } else {
        // All enemies defeated -> show level complete popup
        levelComplete = true;
        Future.delayed(const Duration(milliseconds: 150), () {
          _showLevelCompletePopup();
        });
      }
    } else {
      // Wrong answer => player takes damage and battle ends (enemy remains)
      player?.currentAnimationState = 'hurt';
      if (player != null) {
        player!.health -= 15; // adjust as needed
        if (player!.health <= 0) {
          player!.health = 0;
          Future.delayed(const Duration(milliseconds: 150), () {
            _showGameOverPopup();
          });
        } else {
          // Release battle state and resume game; enemy remains alive
          inBattle = false;
          quizShown = false;
          player!.x = (player!.x - 20).clamp(0.0, levelManager.cameraWidth - player!.width);
          player!.y = (levelManager.cameraHeight - player!.height - _groundOffset)
              .clamp(0.0, double.infinity);

          Future.delayed(const Duration(milliseconds: 100), () {
            if (mounted && !gameLoopController.isAnimating) {
              gameLoopController.repeat();
            }
          });
        }
      } else {
        // No player instance - resume anyway
        inBattle = false;
        quizShown = false;
        if (!gameLoopController.isAnimating) {
          gameLoopController.repeat();
        }
      }
    }

    setState(() {});
  }

  void _showNextEnemyPopup() {
    // pause game loop
    if (gameLoopController.isAnimating) gameLoopController.stop();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final mq = MediaQuery.of(dialogContext).size;

        return Dialog(
          insetPadding: EdgeInsets.symmetric(
              horizontal: mq.width * 0.06, vertical: mq.height * 0.06),
          child: SizedBox(
            width: mq.width * 0.6,
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Enemy Defeated!',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text('Next: ${currentEnemyIndex + 1}/${enemies.length}'),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext); // close popup

                          // allow gameplay again and activate next enemy
                          inBattle = false;
                          quizShown = false;

                          if (currentEnemyIndex < enemies.length) {
                            activeEnemy = enemies[currentEnemyIndex];
                            // ensure enemy sits on ground
                            activeEnemy!.y = (levelManager.cameraHeight - activeEnemy!.height - _groundOffset)
                                .clamp(0.0, double.infinity);
                          }

                          // resume loop
                          if (!gameLoopController.isAnimating) {
                            gameLoopController.repeat();
                          }
                          setState(() {});
                        },
                        child: const Text('Continue'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showLevelCompletePopup() {
    // pause
    if (gameLoopController.isAnimating) gameLoopController.stop();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final mq = MediaQuery.of(dialogContext).size;
        return Dialog(
          insetPadding: EdgeInsets.symmetric(
              horizontal: mq.width * 0.06, vertical: mq.height * 0.06),
          child: SizedBox(
            width: mq.width * 0.7,
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Level Complete!',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('You have defeated all enemies!'),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () async {
                          // Close dialog first
                          Navigator.pop(dialogContext);

                          // Increment the currentLevel and attempt to load the next level.
                          // Use _loadLevel which returns a Future<bool> so we can detect failure.
                          final next = currentLevel + 1;

                          // Give the dialog a short time to close before loading the next level.
                          await Future.delayed(const Duration(milliseconds: 120));

                          final loaded = await _loadLevel(next);
                          if (loaded) {
                            // Only update currentLevel if load succeeded.
                            currentLevel = next;
                          } else {
                            // If next level couldn't be loaded, show a SnackBar with an actionable option.
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Next level ($next) not available. Returning to level select.'),
                                  duration: const Duration(seconds: 2),
                                ),
                              );
                              // keep user on current screen; optionally navigate back after short delay
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                        child: const Text('Next Level'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          // Stay on same screen but restart same level
                          Navigator.pop(dialogContext);
                          _loadLevel(currentLevel);
                        },
                        style:
                            ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                        child: const Text('Replay'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          // Exit to menu
                          Navigator.pop(dialogContext);
                          Navigator.pop(context); // return to previous screen/menu
                        },
                        style:
                            ElevatedButton.styleFrom(backgroundColor: Colors.grey),
                        child: const Text('Exit'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).then((_) {
      // ensure game loop resumes if still appropriate
      if (mounted && !gameLoopController.isAnimating) {
        gameLoopController.repeat();
      }
    });
  }

  void _showGameOverPopup() {
    if (gameLoopController.isAnimating) gameLoopController.stop();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final mq = MediaQuery.of(dialogContext).size;
        return Dialog(
          insetPadding: EdgeInsets.symmetric(
              horizontal: mq.width * 0.06, vertical: mq.height * 0.06),
          child: SizedBox(
            width: mq.width * 0.7,
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Game Over',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('You have been defeated.'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext); // Close popup
                          Navigator.pop(context); // Return to menu
                        },
                        style:
                            ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text('Back to Menu'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          // restart current level
                          _loadLevel(currentLevel);
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ).then((_) {
      if (mounted && !gameLoopController.isAnimating && !levelComplete) {
        gameLoopController.repeat();
      }
    });
  }

  @override
  void dispose() {
    gameLoopController.dispose();
    ServicesBinding.instance.keyboard.removeHandler(_handleKeyEvent);

    // Reset to portrait mode when leaving gameplay screen
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use SafeArea to avoid OS overlays hiding bottom of the map on Android
    return Scaffold(
      appBar: AppBar(
        title: Text(levelTitle.isNotEmpty ? levelTitle : 'Level $currentLevel'),
        actions: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text(
                'Health: ${player?.health.toStringAsFixed(0) ?? 0} | Enemy: ${(currentEnemyIndex < enemies.length ? currentEnemyIndex + 1 : enemies.length)}/${enemies.length}',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        bottom: true,
        child: Stack(
          children: [
            // Map Background - ensure bottom is visible by aligning to bottom center
            Positioned.fill(
              child: Container(
                color: Colors.grey[800],
                child: mapImagePath != null
                    ? Image.asset(
                        mapImagePath!,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        alignment: Alignment.bottomCenter,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[900],
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.image_not_supported,
                                      size: 64, color: Colors.grey),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Map: $mapImagePath',
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      )
                    : Container(
                        color: Colors.grey[900],
                        child: const Center(child: Text('No map available')),
                      ),
              ),
            ),

            // Game Canvas - Player and Active Enemy Only
            if (player != null)
              Positioned(
                left: player!.x,
                top: player!.y,
                child: _PlayerSprite(player: player!),
              ),

            // Active Enemy (only show current enemy)
            if (activeEnemy != null && !activeEnemy!.isDefeated)
              Positioned(
                left: activeEnemy!.x,
                top: activeEnemy!.y,
                child: _EnemySprite(enemy: activeEnemy!),
              ),

            // HUD - Controls and Info
            Positioned(
              top: 20,
              left: 0,
              right: 200,
              child: Column(
                children: [
                  if (levelComplete)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Column(
                        children: [
                          Text(
                            '✓ Level Complete!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Press Next to continue',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    )
                ],
              ),
            ),

            // On-screen mobile controls (left, right)
            Positioned(
              bottom: 16,
              left: 16,
              child: Row(
                children: [
                  // Left button
                  GestureDetector(
                    onTapDown: (_) {
                      setState(() {
                        leftPressed = true;
                      });
                    },
                    onTapUp: (_) {
                      setState(() {
                        leftPressed = false;
                      });
                    },
                    onTapCancel: () {
                      setState(() {
                        leftPressed = false;
                      });
                    },
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: leftPressed ? Colors.blueAccent : Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_left,
                          color: Colors.white, size: 36),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Right button
                  GestureDetector(
                    onTapDown: (_) {
                      setState(() {
                        rightPressed = true;
                      });
                    },
                    onTapUp: (_) {
                      setState(() {
                        rightPressed = false;
                      });
                    },
                    onTapCancel: () {
                      setState(() {
                        rightPressed = false;
                      });
                    },
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: rightPressed ? Colors.blueAccent : Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.arrow_right,
                          color: Colors.white, size: 36),
                    ),
                  ),
                ],
              ),
            ),

            // Quick Next button (appears after defeating an enemy) - alternative to popup
            if (activeEnemy != null &&
                activeEnemy!.isDefeated &&
                currentEnemyIndex < enemies.length)
              Positioned(
                bottom: 120,
                right: 16,
                child: ElevatedButton(
                  onPressed: () {
                    // Advance to the next enemy and allow movement
                    inBattle = false;
                    quizShown = false;
                    if (currentEnemyIndex < enemies.length) {
                      activeEnemy = enemies[currentEnemyIndex];
                      // ensure enemy is on ground
                      activeEnemy!.y = (levelManager.cameraHeight - activeEnemy!.height - _groundOffset)
                          .clamp(0.0, double.infinity);
                    }
                    if (!gameLoopController.isAnimating) {
                      gameLoopController.repeat();
                    }
                    setState(() {});
                  },
                  child: const Text('Next'),
                ),
              ),

            // Jump button on the right side
            Positioned(
              bottom: 16,
              right: 16,
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    jumpTriggered = true;
                  });
                },
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(40),
                  ),
                  child: const Center(
                    child: Icon(Icons.arrow_upward, color: Colors.black, size: 36),
                  ),
                ),
              ),
            ),

            // Enemy Counter
            Positioned(
              top: 80,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Enemies',
                      style: TextStyle(
                          color: Colors.amber, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${(currentEnemyIndex < enemies.length ? currentEnemyIndex + 1 : enemies.length)}/${enemies.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlayerSprite extends StatelessWidget {
  final Player player;

  const _PlayerSprite({required this.player});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: player.width,
      height: player.height,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Dynamic sprite based on animation state
          Image.asset(
            _PlayerSprite._getSpritePath(player.currentAnimationState),
            fit: BoxFit.cover,
            width: player.width,
            height: player.height,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue, Colors.cyan],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.person, color: Colors.white, size: 24),
              );
            },
          ),
          // Health bar
          Positioned(
            bottom: 2,
            left: 2,
            right: 2,
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Container(
                width: (player.health / player.maxHealth) * (player.width - 4),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _getSpritePath(String animationState) {
    switch (animationState) {
      case 'run':
        return 'assets/images/player/run.gif';
      case 'attack':
        return 'assets/images/player/attack.gif';
      case 'hurt':
        return 'assets/images/player/hurt.gif';
      default:
        return 'assets/images/player/player_idle.gif';
    }
  }
}

class _EnemySprite extends StatelessWidget {
  final Enemy enemy;

  const _EnemySprite({required this.enemy});

  @override
  Widget build(BuildContext context) {
    if (enemy.isDefeated) {
      return const SizedBox.shrink();
    }

    return Container(
      width: enemy.width,
      height: enemy.height,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            'assets/images/player/enemy.png',
            fit: BoxFit.cover,
            width: enemy.width,
            height: enemy.height,
            errorBuilder: (context, error, stackTrace) {
              Color enemyColor;
              switch (enemy.type) {
                case 'slime':
                  enemyColor = Colors.lime;
                  break;
                case 'math_fiend':
                  enemyColor = Colors.orange;
                  break;
                case 'logic_golem':
                  enemyColor = Colors.purple;
                  break;
                case 'loop_bug':
                  enemyColor = Colors.red;
                  break;
                default:
                  enemyColor = Colors.redAccent;
              }
              return Container(
                decoration: BoxDecoration(
                  color: enemyColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Icon(Icons.android, color: Colors.white, size: 24),
              );
            },
          ),
          // Enemy name label
          Positioned(
            top: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                color: Colors.black87,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                enemy.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          // Health bar
          Positioned(
            bottom: 2,
            left: 2,
            right: 2,
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(2),
              ),
              child: Container(
                width: (enemy.health / enemy.maxHealth) * (enemy.width - 4),
                decoration: BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Quiz dialog content widget.
/// NOTE: This widget builds the dialog content (not another Dialog) so it can be sized
/// by the parent showDialog builder above.
class _QuizBattleDialog extends StatefulWidget {
  final Quiz quiz;
  final Enemy enemy;
  final Function(bool) onAnswerSubmitted;

  const _QuizBattleDialog({
    required this.quiz,
    required this.enemy,
    required this.onAnswerSubmitted,
  });

  @override
  State<_QuizBattleDialog> createState() => _QuizBattleDialogState();
}

class _QuizBattleDialogState extends State<_QuizBattleDialog> {
  int selectedAnswer = -1;
  bool answered = false;
  bool isCorrect = false;
  bool submitting = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final answerFontSize = screenWidth < 600 ? 14.0 : 16.0;
    final questionFontSize = screenWidth < 600 ? 16.0 : 18.0;

    return Column(
      children: [
        // Title row
        Row(
          children: [
            const Icon(Icons.android, color: Colors.red),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.enemy.name,
                style: const TextStyle(color: Colors.white, fontSize: 18),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Question and answers with scroll
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.quiz.question,
                  style: TextStyle(
                    fontSize: questionFontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                ...List.generate(widget.quiz.options.length, (index) {
                  bool isSelected = selectedAnswer == index;
                  bool showCorrect = answered && widget.quiz.isAnswerCorrect(index);
                  bool showIncorrect = answered && isSelected && !isCorrect;

                  Color backgroundColor = Colors.grey[800]!;
                  if (showCorrect) backgroundColor = Colors.green[600]!;
                  if (showIncorrect) backgroundColor = Colors.red[600]!;
                  if (isSelected && !answered) backgroundColor = Colors.blue[600]!;

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: GestureDetector(
                      onTap: !answered && !submitting
                          ? () {
                              setState(() {
                                selectedAnswer = index;
                                answered = true;
                                isCorrect = widget.quiz.isAnswerCorrect(index);
                                submitting = true;
                              });

                              // Give the player a short moment to see feedback, then submit result.
                              Future.delayed(const Duration(milliseconds: 700), () {
                                try {
                                  widget.onAnswerSubmitted(isCorrect);
                                } catch (_) {}
                                if (mounted) {
                                  Navigator.of(context).maybePop();
                                }
                              });
                            }
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 14, horizontal: 12),
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: showCorrect
                                ? Colors.greenAccent
                                : showIncorrect
                                    ? Colors.redAccent
                                    : isSelected
                                        ? Colors.lightBlueAccent
                                        : Colors.grey[400]!,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            if (showCorrect)
                              const Padding(
                                padding: EdgeInsets.only(right: 8),
                                child: Icon(Icons.check_circle,
                                    color: Colors.greenAccent),
                              )
                            else if (showIncorrect)
                              const Padding(
                                padding: EdgeInsets.only(right: 8),
                                child:
                                    Icon(Icons.cancel, color: Colors.redAccent),
                              ),
                            Expanded(
                              child: Text(
                                widget.quiz.options[index],
                                style: TextStyle(
                                  fontSize: answerFontSize,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                if (answered) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[800], // background for explanation
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCorrect ? '✓ Correct!' : '✗ Wrong',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          widget.quiz.explanation,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),

        // Close / fallback button (in case user wants to manually close)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              if (!submitting) {
                // If user closes without selecting, resume gameplay
                Navigator.of(context).pop();
              }
            },
            child: const Text(
              'Close',
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }
}

/// Quiz model for enemy battles and lessons
class Quiz {
  final String id;
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String topic;
  final String difficulty; // 'easy', 'medium', 'hard'
  final String explanation;
  final int xpReward;

  Quiz({
    required this.id,
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.topic,
    required this.difficulty,
    required this.explanation,
    this.xpReward = 10,
  });

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      id: json['id'],
      question: json['question'],
      options: List<String>.from(json['options']),
      correctAnswerIndex: json['correctAnswerIndex'],
      topic: json['topic'],
      difficulty: json['difficulty'],
      explanation: json['explanation'],
      xpReward: json['xpReward'] ?? 10,
    );
  }

  bool isAnswerCorrect(int selectedIndex) => selectedIndex == correctAnswerIndex;
}

/// Enemy configuration
class EnemyConfig {
  final String id;
  final String name;
  final String type; // 'slime', 'math_fiend', 'logic_golem', 'loop_bug'
  final int level;
  final double hp;
  final double maxHp;
  final double attackPower;
  final List<Quiz> quizzes;
  final String spritePath;

  EnemyConfig({
    required this.id,
    required this.name,
    required this.type,
    required this.level,
    required this.hp,
    required this.maxHp,
    required this.attackPower,
    required this.quizzes,
    required this.spritePath,
  });
}

/// Level data structure
class LevelConfig {
  final int levelNumber;
  final String title;
  final String topic; // Java topic being taught
  final String description;
  final String mapImagePath;
  final List<EnemyConfig> enemies;
  final List<Quiz> lessonQuizzes;
  final String lessonContent;
  final int requiredScore;

  LevelConfig({
    required this.levelNumber,
    required this.title,
    required this.topic,
    required this.description,
    required this.mapImagePath,
    required this.enemies,
    required this.lessonQuizzes,
    required this.lessonContent,
    this.requiredScore = 70,
  });
}

/// Game state enum
enum GameStateEnum {
  mainMenu,
  levelSelect,
  playing,
  paused,
  inBattle,
  lessonActive,
  gameOver,
  levelComplete,
}

/// Player stats
class PlayerStats {
  double health;
  double maxHealth;
  double attackPower;
  int xp;
  int level;
  int coins;
  Map<String, int> defeatedEnemies;

  PlayerStats({
    this.health = 100,
    this.maxHealth = 100,
    this.attackPower = 25,
    this.xp = 0,
    this.level = 1,
    this.coins = 0,
    Map<String, int>? defeatedEnemies,
  }) : defeatedEnemies = defeatedEnemies ?? {};

  factory PlayerStats.fromJson(Map<String, dynamic> json) {
    return PlayerStats(
      health: json['health']?.toDouble() ?? 100,
      maxHealth: json['maxHealth']?.toDouble() ?? 100,
      attackPower: json['attackPower']?.toDouble() ?? 25,
      xp: json['xp'] ?? 0,
      level: json['level'] ?? 1,
      coins: json['coins'] ?? 0,
      defeatedEnemies:
          Map<String, int>.from(json['defeatedEnemies'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
    'health': health,
    'maxHealth': maxHealth,
    'attackPower': attackPower,
    'xp': xp,
    'level': level,
    'coins': coins,
    'defeatedEnemies': defeatedEnemies,
  };

  void addXp(int amount) {
    xp += amount;
    // Level up every 100 XP
    if (xp >= 100) {
      levelUp();
    }
  }

  void levelUp() {
    level++;
    xp = 0;
    maxHealth *= 1.15;
    health = maxHealth;
    attackPower *= 1.2;
  }
}

/// Battle result
class BattleResult {
  final bool playerWon;
  final int damageDealt;
  final int damageTaken;
  final int xpGained;
  final int coinsGained;

  BattleResult({
    required this.playerWon,
    required this.damageDealt,
    required this.damageTaken,
    required this.xpGained,
    required this.coinsGained,
  });
}

/// Quiz answer record
class QuizAnswer {
  final String quizId;
  final int selectedAnswerIndex;
  final bool isCorrect;
  final int timeSpentSeconds;

  QuizAnswer({
    required this.quizId,
    required this.selectedAnswerIndex,
    required this.isCorrect,
    required this.timeSpentSeconds,
  });

  factory QuizAnswer.fromJson(Map<String, dynamic> json) {
    return QuizAnswer(
      quizId: json['quizId'],
      selectedAnswerIndex: json['selectedAnswerIndex'],
      isCorrect: json['isCorrect'],
      timeSpentSeconds: json['timeSpentSeconds'],
    );
  }

  Map<String, dynamic> toJson() => {
    'quizId': quizId,
    'selectedAnswerIndex': selectedAnswerIndex,
    'isCorrect': isCorrect,
    'timeSpentSeconds': timeSpentSeconds,
  };
}

/// Game save data
class GameSaveData {
  final int currentLevel;
  final PlayerStats playerStats;
  final List<int> completedLevels;
  final Map<String, dynamic> lastPosition;

  GameSaveData({
    required this.currentLevel,
    required this.playerStats,
    required this.completedLevels,
    required this.lastPosition,
  });

  factory GameSaveData.fromJson(Map<String, dynamic> json) {
    return GameSaveData(
      currentLevel: json['currentLevel'],
      playerStats: PlayerStats.fromJson(json['playerStats']),
      completedLevels: List<int>.from(json['completedLevels'] ?? []),
      lastPosition: json['lastPosition'] ?? {'x': 50, 'y': 300},
    );
  }

  Map<String, dynamic> toJson() => {
    'currentLevel': currentLevel,
    'playerStats': playerStats.toJson(),
    'completedLevels': completedLevels,
    'lastPosition': lastPosition,
  };
}