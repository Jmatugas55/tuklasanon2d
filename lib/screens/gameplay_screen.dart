import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vector_math/vector_math_64.dart' as vm;
import '../core/level_manager.dart';
import '../core/player.dart';
import '../core/enemy.dart';
import '../models/game_models.dart';
import '../services/audio_service.dart';

class GamePlayScreen extends StatefulWidget {
  final int levelNumber;

  const GamePlayScreen({super.key, required this.levelNumber});

  @override
  State<GamePlayScreen> createState() => _GamePlayScreenState();
}

class _GamePlayScreenState extends State<GamePlayScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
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
  int wrongAnswerCount = 0;

  // Input handling
  final Set<LogicalKeyboardKey> pressedKeys = {};
  // Mobile touch controls
  bool leftPressed = false;
  bool rightPressed = false;
  bool jumpTriggered = false;

  // Flag to prevent multiple dialogs
  bool isDialogShowing = false;

  // Flag to track how dialog was dismissed
  bool dialogDismissedByAnswer = false;

  // Audio settings
  double bgmVolume = 0.3;

  // Tweak: how many pixels above bottom to consider ground
  static const double _groundOffset = 50.0;

  @override
  void initState() {
    super.initState();
    // Observe app lifecycle to reapply orientation on resume
    WidgetsBinding.instance.addObserver(this);

    // store starting level
    currentLevel = widget.levelNumber;

    // Force landscape mode while on gameplay screen so maps always show in landscape.
    debugPrint('[GamePlayScreen] Setting orientation to landscape mode');
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]).then((_) {
      debugPrint('[GamePlayScreen] Orientation set to landscape successfully');
    }).catchError((error) {
      debugPrint('[GamePlayScreen] Failed to set landscape orientation: $error');
    });

    levelManager = LevelManager();
    bgmVolume = AudioService.instance.bgmVolume;

    // We'll load the level after we know camera dimensions (after first frame)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final size = MediaQuery.of(context).size;

      // Use entire available area for camera
      levelManager.cameraWidth = size.width;
      // Use full height for gameplay since AppBar is removed
      levelManager.cameraHeight = size.height.clamp(100.0, double.infinity);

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
    try {
      ServicesBinding.instance.keyboard.addHandler(_handleKeyEvent);
    } catch (_) {
      // ignore when unavailable
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    debugPrint('[GamePlayScreen] App lifecycle state changed to: $state');
    if (!mounted) return;
    if (state == AppLifecycleState.resumed) {
      debugPrint('[GamePlayScreen] App resumed - re-applying landscape orientation');
      // Re-apply landscape orientation in case the system or another route changed it
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]).then((_) {
        debugPrint('[GamePlayScreen] Landscape orientation re-applied on resume');
      }).catchError((error) {
        debugPrint('[GamePlayScreen] Failed to re-apply landscape orientation on resume: $error');
      });

      // Recompute camera sizes and reposition sprites to ensure they remain on-screen
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final mq = MediaQuery.of(context);
        levelManager.cameraWidth = mq.size.width;
        levelManager.cameraHeight =
            mq.size.height.clamp(100.0, double.infinity);

        if (player != null) {
          player!.y = (levelManager.cameraHeight - player!.height - _groundOffset)
              .clamp(0.0, double.infinity);
        }
        for (final e in enemies) {
          e.y = (levelManager.cameraHeight - e.height - _groundOffset)
              .clamp(0.0, double.infinity);
        }

        // Make sure the UI reflects the changes
        if (mounted) setState(() {});
      });
    }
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
        levelManager.cameraHeight = mq.size.height
            .clamp(100.0, double.infinity);
      }

      // Reset enemy index and flags
      currentEnemyIndex = 0;
      inBattle = false;
      quizShown = false;
      levelComplete = false;
      wrongAnswerCount = 0;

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
        // Position all enemies slightly left of the very right end of the screen
        e.x = (levelManager.cameraWidth - e.width - 40).clamp(0.8, double.infinity);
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
        player!.x += moveDir * player!.speed * 0.016;
      }
      player!.velocityX = moveDir * player!.speed;

      // Update facing direction based on movement
      if (moveDir > 0) {
        player!.isFacingRight = true;
      } else if (moveDir < 0) {
        player!.isFacingRight = false;
      }

      // Set moving state so player plays run animation while moving
      player!.isMoving = moveDir != 0;
      if (player!.isMoving) {
        player!.currentAnimationState = 'run';
        debugPrint('[GamePlayScreen] Player moving, set animation to RUN');
      } else {
        // Idle state: reset animation
        player!.currentAnimationState = 'idle';
        debugPrint('[GamePlayScreen] Player idle, set animation to IDLE');
      }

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
    if (activeEnemy == null || activeEnemy!.quizzes.isEmpty || isDialogShowing) {
      debugPrint('[Dialog] Cannot show quiz battle: enemy=$activeEnemy, quizzes=${activeEnemy?.quizzes.length}, isDialogShowing=$isDialogShowing');
      return;
    }

    debugPrint('[Dialog] Showing quiz battle for enemy ${activeEnemy!.id}');

    // Get the enemy-managed current quiz so we advance through all its questions
    currentQuiz = activeEnemy!.getCurrentQuiz();
    quizShown = true;

    // Pause game loop while dialog is shown
    if (gameLoopController.isAnimating) {
      gameLoopController.stop();
    }

    isDialogShowing = true;
    dialogDismissedByAnswer = false;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final mq = MediaQuery.of(dialogContext).size;
        final dialogWidth = mq.width * 0.60;
        // final dialogHeight = mq.height * 0.9;

        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: dialogWidth,
              // height: dialogHeight,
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
      debugPrint('[Dialog] Dialog dismissed, resuming game loop');
      // Resume loop if not already resumed by handlers
      if (mounted && !gameLoopController.isAnimating && !levelComplete) {
        gameLoopController.repeat();
      }

      // Ensure battle flags don't remain stuck if dialog dismissed
      quizShown = false;
      inBattle = false;
      isDialogShowing = false;

      // Move player away from enemy only if dialog was dismissed by tapping outside (not by answering)
      if (!dialogDismissedByAnswer && player != null) {
        player!.x = (player!.x - 80).clamp(0.0, levelManager.cameraWidth - player!.width);
      }
    });
  }

  // Handles both correct and incorrect answers.
  void _handleQuizAnswer(bool isCorrect) {
    dialogDismissedByAnswer = true;
    // The dialog that triggered this handler closes itself (the dialog uses
    // its own context to pop). Do NOT pop using the root navigator here —
    // that can accidentally pop the gameplay route and return to the menu.
    // Just stop the game loop briefly while processing the answer.
    if (gameLoopController.isAnimating) {
      gameLoopController.stop();
    }

    if (activeEnemy != null) {
      debugPrint('[Quiz] Answer received for quiz "${currentQuiz?.id}" - correct: $isCorrect');

      if (isCorrect) {
        // Delegate to enemy to advance its internal quiz index
        activeEnemy!.handleQuizAnswer(true);
        player?.currentAnimationState = 'attack';

        // If enemy still has more quizzes, show next quiz for the same enemy
        if (activeEnemy!.currentQuizIndex < activeEnemy!.quizzes.length) {
          debugPrint('[Quiz] Enemy ${activeEnemy!.id} has more quizzes. Showing next quiz (${activeEnemy!.currentQuizIndex}/${activeEnemy!.quizzes.length}).');
          // small delay then show next quiz dialog
          Future.delayed(const Duration(milliseconds: 1000), () {
            if (mounted) {
              _showQuizBattle();
            }
          });
        } else {
          // Enemy finished all quizzes -> mark defeated and proceed to next enemy
          activeEnemy!.isDefeated = true;
          quizShown = false;
          inBattle = false;
          currentEnemyIndex++;
          debugPrint('[Quiz] Enemy ${activeEnemy!.id} defeated by quizzes. Moving to enemy index $currentEnemyIndex');

          if (currentEnemyIndex < enemies.length) {
            activeEnemy = enemies[currentEnemyIndex];
            Future.delayed(const Duration(milliseconds: 150), () {
              _showNextEnemyPopup();
            });
          } else {
            levelComplete = true;
            Future.delayed(const Duration(milliseconds: 150), () {
              _showLevelCompletePopup();
            });
          }
        }
      } else {
        // Wrong answer: subtract fixed 4 HP from player (enemy damage)
        player?.currentAnimationState = 'hurt';
        if (player != null) {
          const double damagePerWrong = 4.0;
          player!.health -= damagePerWrong;
          wrongAnswerCount++;
          debugPrint('[Quiz] Wrong answer: player took $damagePerWrong damage, HP=${player!.health}/${player!.maxHealth}, wrong answers: $wrongAnswerCount');

          if (player!.health <= 0 || wrongAnswerCount >= 4) {
            player!.health = 0;
            AudioService.instance.playGameOver();
            Future.delayed(const Duration(milliseconds: 150), () {
              _showGameOverPopup();
            });
            // no further action
          } else {
            // Resume game; allow player to continue
            inBattle = false;
            quizShown = false;
            // small pushback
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
          // No player; just resume
          inBattle = false;
          quizShown = false;
          if (!gameLoopController.isAnimating) gameLoopController.repeat();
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
                  const Text('tama imong tubag!',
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
                          // Close popup only - don't navigate anywhere
                          Navigator.pop(dialogContext);

                          if (!mounted) return;

                          // Reset battle flags
                          inBattle = false;
                          quizShown = false;

                          // Position next enemy if available
                          if (currentEnemyIndex < enemies.length) {
                            activeEnemy = enemies[currentEnemyIndex];
                            // ensure enemy sits on ground
                            activeEnemy!.y = (levelManager.cameraHeight - activeEnemy!.height - _groundOffset)
                                .clamp(0.0, double.infinity);
                          }

                          // Resume game loop
                          if (!gameLoopController.isAnimating) {
                            gameLoopController.repeat();
                          }
                          setState(() {});
                        },
                        child: const Text('padayun'),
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
      // Make sure loop is running after dialog closes
      if (mounted && !gameLoopController.isAnimating && !levelComplete) {
        gameLoopController.repeat();
      }
    });
  }

  void _showLevelCompletePopup() {
    // Play level completed sound
    AudioService.instance.playLevelCompleted();

    // pause
    if (gameLoopController.isAnimating) gameLoopController.stop();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final mq = MediaQuery.of(dialogContext).size;
        return Dialog(
          insetPadding: EdgeInsets.symmetric(
              horizontal: mq.width * 0.08, vertical: mq.height * 0.06),
          child: SizedBox(
            width: mq.width * 0.8,
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('daog ka sa lebel!',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('tama imong tubag!'),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          // Close dialog and load next level internally
                          Navigator.pop(dialogContext);

                          if (currentLevel < 5) {
                            // Load next level without leaving the screen
                            _loadLevel(currentLevel + 1);
                            currentLevel = currentLevel + 1;
                          } else {
                            // Level 5 complete - show game completion message
                            _showGameCompletionPopup();
                          }
                        },
                        style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green),
                        child: const Text('sunod lebel'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          // Stay on same screen but restart same level
                          Navigator.pop(dialogContext);
                          if (mounted) {
                            _loadLevel(currentLevel);
                          }
                        },
                        style:
                            ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                        child: const Text('utro'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          if (mounted) {
                            // Reset orientation to portrait before leaving
                            SystemChrome.setPreferredOrientations([
                              DeviceOrientation.portraitUp,
                              DeviceOrientation.portraitDown,
                            ]);
                            Future.delayed(const Duration(milliseconds: 100), () {
                              if (mounted) {
                                Navigator.pop(context); // Return to GameScreen
                              }
                            });
                          }
                        },
                        style:
                            ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text('undang duwa'),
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
      if (mounted && !gameLoopController.isAnimating && !levelComplete) {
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
                  const Text('human ang duwa',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('na pildi ka.'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext); // Close popup
                          Navigator.of(dialogContext).popUntil((route) => route.isFirst); // Return to GameScreen
                        },
                        style:
                            ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        child: const Text('balik sa menu'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(dialogContext);
                          // restart current level
                          if (mounted) {
                            _loadLevel(currentLevel);
                          }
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

  void _showGameCompletionPopup() {
    // Play level completed sound for game completion
    AudioService.instance.playLevelCompleted();

    // Game completed - all 5 levels done!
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
                  const Text('🎉 Game Complete! 🎉',
                      style:
                          TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  const Text('You have completed all levels!',
                      style: TextStyle(fontSize: 16)),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      if (mounted) {
                        // Reset orientation to portrait before leaving
                        SystemChrome.setPreferredOrientations([
                          DeviceOrientation.portraitUp,
                          DeviceOrientation.portraitDown,
                        ]);
                        Future.delayed(const Duration(milliseconds: 100), () {
                          if (mounted) {
                            Navigator.pop(context); // Return to GameScreen
                          }
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green),
                    child: const Text('Back to Menu'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Build map image with enhanced error handling and caching for all levels
  Widget _buildMapImage(String imagePath) {
    return Image.asset(
      imagePath,
      fit: BoxFit.fill,
      width: double.infinity,
      height: double.infinity,
      alignment: Alignment.bottomCenter,
      cacheHeight: 1000,
      cacheWidth: 1600,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Error loading map image: $imagePath - $error');
        debugPrintStack(stackTrace: stackTrace);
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
                  'Error loading: $imagePath',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    // Clear image cache and reload
                    imageCache.clear();
                    imageCache.clearLiveImages();
                    setState(() {});
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    debugPrint('[GamePlayScreen] Disposing gameplay screen - keeping landscape orientation');
    gameLoopController.dispose();
    try {
      ServicesBinding.instance.keyboard.removeHandler(_handleKeyEvent);
    } catch (_) {}
    WidgetsBinding.instance.removeObserver(this);

    // Keep landscape orientation permanently for the entire app
    // Do NOT reset to portrait mode - this was causing the alignment issues
    debugPrint('[GamePlayScreen] Keeping landscape orientation for consistent gameplay experience');
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // AppBar removed to maximize game area
    return Scaffold(
      body: Stack(
        children: [
          // Map Background - ensure bottom is visible by aligning to bottom center
          Positioned.fill(
            child: Container(
              color: Colors.grey[800],
              child: mapImagePath != null
                  ? _buildMapImage(mapImagePath!)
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
              child: _PlayerSprite(player: player!, animationState: player!.currentAnimationState),
            ),


          // Active Enemy (only show current enemy)
          if (activeEnemy != null && !activeEnemy!.isDefeated)
            Positioned(
              left: activeEnemy!.x,
              top: activeEnemy!.y,
              child: _EnemySprite(enemy: activeEnemy!),
            ),

          // HUD - Level Title, Health, and Controls Info
          Positioned(
            top: 16,
            left: 16,
            right: 200,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Level Title and Health
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        levelTitle.isNotEmpty ? levelTitle : 'Level $currentLevel',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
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
                    width: 70,
                    height: 70,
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
                    width: 70,
                    height: 70,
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

          // Enemy Counter
          Positioned(
            top: 20,
            right: 20,
            child: Column(
              children: [
                const SizedBox(height: 3),
                // Counter container
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(221, 15, 9, 9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child:  IconButton(
                  onPressed: _showSettingsDialog,
                  icon: const Icon(Icons.settings , color: Colors.white, size: 26),
                  tooltip: 'Settings',
                ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Settings'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Music Toggle
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(70),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Background Music', 
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Switch(
                          value: AudioService.instance.bgmVolume > 0,
                          onChanged: (value) {
                            setState(() {
                              if (value) {
                                AudioService.instance.setBgmVolume(bgmVolume > 0 ? bgmVolume : 0.3);
                              } else {
                                bgmVolume = AudioService.instance.bgmVolume;
                                AudioService.instance.setBgmVolume(0.0);
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                // Volume Control
                if (AudioService.instance.bgmVolume > 0)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Music Volume',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Slider(
                            value: bgmVolume,
                            min: 0.0,
                            max: 1.0,
                            divisions: 10,
                            label: '${(bgmVolume * 100).round()}%',
                            onChanged: (value) {
                              setState(() {
                                bgmVolume = value;
                              });
                              AudioService.instance.setBgmVolume(value);
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                // Game Options
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: Column(
                      children: [
                        const Text(
                          'Game Options',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            Navigator.pop(context); // Navigate back to GameScreen
                          },
                          icon: const Icon(Icons.exit_to_app),
                          label: const Text('balik sa Menu'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            // Reset level or something
                            _resetLevel();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Restart Level'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          
        ),
      ),
    );
  }

  void _resetLevel() {
    // Reset level logic, perhaps reload the level
    setState(() {
      currentLevel = widget.levelNumber;
      _loadLevel(currentLevel);
    });
  }
}

/// Player sprite - simplified switching mechanism:
/// - When player's currentAnimationState == 'run', this widget starts an internal Timer.periodic
///   that toggles between player_idle.png and run1.png every 180ms.
/// - When the state is not 'run', the timer is stopped and the idle image is shown.
/// - It logs to terminal when the toggle timer starts/stops and if a toggle never happened after start.
class _PlayerSprite extends StatefulWidget {
  final Player player;
  final String animationState;

  const _PlayerSprite({required this.player, required this.animationState});

  @override
  State<_PlayerSprite> createState() => _PlayerSpriteState();
}

class _PlayerSpriteState extends State<_PlayerSprite> {
  bool _showRunFrame = false; // when true -> run1.png, when false -> player_idle.png
  int _lastToggleTime = 0;

  static const int _frameDurationMs = 180;

  @override
  void initState() {
    super.initState();
    _lastToggleTime = DateTime.now().millisecondsSinceEpoch;
    debugPrint('[PlayerSprite] Created with animationState: $widget.animationState');
  }

  @override
  void didUpdateWidget(_PlayerSprite oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If animation state changed (idle <-> run), start/stop toggler accordingly.
    if (oldWidget.animationState != widget.animationState) {
      debugPrint('[PlayerSprite] Animation state changed from ${oldWidget.animationState} to ${widget.animationState}');
      if (widget.animationState == 'run') {
        _lastToggleTime = DateTime.now().millisecondsSinceEpoch;
        _showRunFrame = false;
        debugPrint('[PlayerSprite] Started run animation');
      } else {
        _showRunFrame = false;
        debugPrint('[PlayerSprite] Stopped run animation');
      }
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  String _currentSpritePath() {
    // Choose path based on internal toggle when running, otherwise idle.
    if (widget.animationState == 'run') {
      return _showRunFrame
          ? 'assets/images/player/run1.png'
          : 'assets/images/player/player_idle.png';
    }
    // other states use idle as default (you can expand later)
    return 'assets/images/player/player_idle.png';
  }

  @override
  Widget build(BuildContext context) {
    // Handle animation timing for run state
    if (widget.animationState == 'run') {
      final currentTime = DateTime.now().millisecondsSinceEpoch;
      if (currentTime - _lastToggleTime >= _frameDurationMs) {
        _showRunFrame = !_showRunFrame;
        _lastToggleTime = currentTime;
        debugPrint('[PlayerSprite] Toggled frame: $_showRunFrame');
      }
    }

    final spritePath = _currentSpritePath();

    return Container(
      width: widget.player.width,
      height: widget.player.height,
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform(
            transform: Matrix4.identity()..scaleByVector3(vm.Vector3(widget.player.isFacingRight ? 1.0 : -1.0, 1.0, 1.0)),
            alignment: Alignment.center,
            child: Image.asset(
              spritePath,
              key: ValueKey('$spritePath-${_showRunFrame ? "run1" : "idle"}'),
              fit: BoxFit.contain,
              width: widget.player.width,
              height: widget.player.height,
              gaplessPlayback: true,
              errorBuilder: (context, error, stackTrace) {
                debugPrint('Error loading player sprite: $spritePath - $error');
                debugPrintStack(stackTrace: stackTrace);
                return Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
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
              child: FractionallySizedBox(
                widthFactor: (widget.player.maxHealth > 0)
                    ? (widget.player.health / widget.player.maxHealth).clamp(0.0, 1.0)
                    : 0.0,
                alignment: Alignment.centerLeft,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EnemySprite extends StatefulWidget {
  final Enemy enemy;

  const _EnemySprite({required this.enemy});

  @override
  State<_EnemySprite> createState() => _EnemySpriteState();
}

class _EnemySpriteState extends State<_EnemySprite>
    with TickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(
      begin: -5.0,
      end: 5.0,
    ).animate(CurvedAnimation(
      parent: _floatController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.enemy.isDefeated) {
      return const SizedBox.shrink();
    }

    // Use level-specific enemy sprite
    final enemySpritePath = 'assets/images/enemies/level${widget.enemy.level}-enemy.png';

    return AnimatedBuilder(
      animation: _floatAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _floatAnimation.value),
          child: Container(
            width: widget.enemy.width,
            height: widget.enemy.height,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.asset(
                  enemySpritePath,
                  fit: BoxFit.cover,
                  width: widget.enemy.width,
                  height: widget.enemy.height,
                  errorBuilder: (context, error, stackTrace) {
                    Color enemyColor;
                    switch (widget.enemy.type) {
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
                    debugPrint('Error loading enemy sprite: $enemySpritePath - $error');
                    return Container(
                      decoration: BoxDecoration(
                        color: enemyColor,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.android, color: Colors.white, size: 24),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.enemy.name,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Enemy health bar
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[700],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: widget.enemy.health / widget.enemy.maxHealth,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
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

                              // Play sound immediately
                              if (isCorrect) {
                                AudioService.instance.playCorrect();
                              } else {
                                AudioService.instance.playWrong();
                              }

                              // Give the player a short moment to see feedback, then submit result.
                              final NavigatorState navigator = Navigator.of(context);
                              Future.delayed(const Duration(milliseconds: 900), () {
                                try {
                                  widget.onAnswerSubmitted(isCorrect);
                                } catch (e) {
                                  debugPrint('Error submitting answer: $e');
                                }
                                if (!mounted) return;
                                navigator.pop();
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

      ],
    );
  }
}