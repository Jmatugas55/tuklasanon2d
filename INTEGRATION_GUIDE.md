# 🚀 Quick Integration Guide - TUKLASANON Core Components

## Files Created ✅

```
lib/
├── core/
│   ├── player.dart              (360 lines) - Player movement & combat
│   ├── enemy.dart               (420 lines) - Enemy AI & quiz battles
│   ├── level_manager.dart       (730 lines) - Level progression & state
│   └── quiz_system.dart         (620 lines) - Quizzes & lessons UI
└── models/
    └── game_models.dart         (280 lines) - Shared data structures
```

**Total: 2,410+ lines of game logic**

---

## 📋 What Each Component Does

### 1. **Player** (`player.dart`)
Controls the player character:
- Movement with WASD/Arrow keys
- Animation (idle, run, attack, hurt)
- Health and damage system
- Proximity detection for enemies
- Experience/leveling system
- Save/load functionality

### 2. **Enemy** (`enemy.dart`)
Manages enemy behavior:
- 4 enemy types (Slime, Math Fiend, Logic Golem, Loop Bug)
- AI with patrol and chase modes
- Quiz-based combat system
- Health and knockback physics
- XP/coin rewards on defeat

### 3. **Level Manager** (`level_manager.dart`)
Orchestrates entire game:
- 5 complete Java lessons (Variables → OOP)
- 20+ educational quizzes
- Camera follow system
- Enemy spawning and management
- Game state tracking
- Save/load system

### 4. **Quiz System** (`quiz_system.dart`)
Handles all learning interactions:
- Beautiful quiz popup UI
- Answer validation with explanations
- Lesson content display
- Performance tracking
- Score calculation (70% pass threshold)
- Session reports

---

## 🎮 How to Use (Step-by-Step)

### Step 1: Update pubspec.yaml
Already done ✓ Added:
- `flame: ^1.10.5`
- `flame_audio: ^2.1.1`

Run: `flutter pub get`

### Step 2: Create Main Game Class

```dart
// lib/game/tuklasanon_game.dart
import 'package:flutter/material.dart';
import '../core/player.dart';
import '../core/enemy.dart';
import '../core/level_manager.dart';
import '../core/quiz_system.dart';

class TuklasanonGame {
  late Player player;
  late List<Enemy> enemies;
  late LevelManager levelManager;
  late QuizSystem quizSystem;
  
  double gameTimer = 0;
  
  TuklasanonGame() {
    // Initialize systems
    levelManager = LevelManager();
    quizSystem = QuizSystem();
    
    // Load first level
    levelManager.loadLevel(1);
    player = levelManager.player!;
    enemies = levelManager.enemies;
  }
  
  void update(double deltaTime) {
    gameTimer += deltaTime;
    
    // Update core systems
    levelManager.update(deltaTime);
    
    // Handle player input (call this from UI key events)
    player.findNearbyEnemies();
    
    // Check if battle should start
    if (player.isInBattle && player.currentTargetEnemy != null) {
      _startBattle();
    }
  }
  
  void _startBattle() {
    // Get current enemy
    var enemyIndex = enemies.indexWhere((e) => e.enemyBounds == player.currentTargetEnemy);
    if (enemyIndex >= 0) {
      var enemy = enemies[enemyIndex];
      var currentQuiz = enemy.getCurrentQuiz();
      quizSystem.displayQuiz(currentQuiz);
    }
  }
  
  void handleAnswerSubmit(int answerIndex) {
    var quiz = quizSystem.currentQuiz;
    bool isCorrect = quiz.isAnswerCorrect(answerIndex);
    
    quizSystem.submitAnswer(answerIndex);
    
    // Get enemy reference
    var enemyIndex = enemies.indexWhere((e) => e.isInBattle);
    if (enemyIndex >= 0) {
      var enemy = enemies[enemyIndex];
      
      if (isCorrect) {
        // Player attacks
        player.attackEnemy(enemy.enemyBounds);
        enemy.takeDamage(player.attackPower);
      } else {
        // Enemy attacks back
        player.takeDamage(enemy.attackPower * 1.2);
      }
      
      // Continue battle or show next quiz
      enemy.handleQuizAnswer(isCorrect);
    }
  }
}
```

### Step 3: Create UI Layer (Flutter Widgets)

```dart
// lib/screens/game_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../game/tuklasanon_game.dart';
import '../core/quiz_system.dart';

class GameScreen extends StatefulWidget {
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late TuklasanonGame game;
  
  @override
  void initState() {
    super.initState();
    game = TuklasanonGame();
    _startGameLoop();
  }
  
  void _startGameLoop() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(milliseconds: 16)); // ~60 FPS
      
      setState(() {
        game.update(0.016);
      });
      
      return mounted;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Game canvas
          Container(
            color: Colors.black,
            child: Center(
              child: CustomPaint(
                painter: GameRenderer(game),
                size: Size.infinite,
              ),
            ),
          ),
          
          // HUD overlay
          _buildHUD(),
          
          // Quiz popup
          if (game.quizSystem.quizVisible)
            QuizPopup(
              quiz: game.quizSystem.currentQuiz,
              onAnswerSelected: game.handleAnswerSubmit,
              onClose: () {
                setState(() {
                  game.quizSystem.closeQuiz();
                });
              },
            ),
          
          // Lesson overlay
          if (game.quizSystem.showingLesson)
            LessonOverlay(
              lessonContent: game.quizSystem.currentLessonContent ?? '',
              onClose: () {
                setState(() {
                  game.quizSystem.closeLesson();
                });
              },
            ),
        ],
      ),
    );
  }
  
  Widget _buildHUD() {
    var progress = game.levelManager.getProgressData();
    
    return Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Player health
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Level ${progress['currentLevel']}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              LinearProgressIndicator(
                value: game.player.getHealthPercentage(),
                color: Colors.green,
                backgroundColor: Colors.red,
              ),
            ],
          ),
          
          // Stats
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'HP: ${game.player.health.toStringAsFixed(0)}/${game.player.maxHealth}',
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                'XP: ${game.player.experiencePoints} Coins: ${game.player.coins}',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  @override
  void dispose() {
    // Save game on exit
    var saveData = game.levelManager.saveGameState();
    // Save to storage...
    super.dispose();
  }
}

// Custom painter for rendering
class GameRenderer extends CustomPainter {
  final TuklasanonGame game;
  
  GameRenderer(this.game);
  
  @override
  void paint(Canvas canvas, Size size) {
    // Draw map background
    var paint = Paint()..color = Colors.green.shade700;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), paint);
    
    // Draw enemies
    for (var enemy in game.enemies) {
      _drawEnemy(canvas, enemy, size);
    }
    
    // Draw player
    _drawPlayer(canvas, game.player, size);
  }
  
  void _drawPlayer(Canvas canvas, dynamic player, Size size) {
    var paint = Paint()..color = Colors.blue;
    canvas.drawCircle(
      Offset(player.x, player.y),
      16,
      paint,
    );
    
    // Draw health bar
    var healthBarPaint = Paint()..color = Colors.red;
    canvas.drawRect(
      Rect.fromLTWH(player.x - 20, player.y - 30, 40, 5),
      healthBarPaint,
    );
    
    var healthPaint = Paint()..color = Colors.green;
    canvas.drawRect(
      Rect.fromLTWH(
        player.x - 20,
        player.y - 30,
        40 * player.getHealthPercentage(),
        5,
      ),
      healthPaint,
    );
  }
  
  void _drawEnemy(Canvas canvas, dynamic enemy, Size size) {
    var paint = Paint()..color = Colors.red;
    canvas.drawCircle(
      Offset(enemy.x, enemy.y),
      16,
      paint,
    );
    
    // Draw health bar
    var healthColor = enemy.getHealthBarColor();
    var healthPaint = Paint()..color = healthColor;
    canvas.drawRect(
      Rect.fromLTWH(
        enemy.x - 20,
        enemy.y - 30,
        40 * (enemy.health / enemy.maxHealth),
        5,
      ),
      healthPaint,
    );
  }
  
  @override
  bool shouldRepaint(GameRenderer oldDelegate) => true;
}
```

### Step 4: Handle Keyboard Input

```dart
// In your main game widget, add:
@override
Widget build(BuildContext context) {
  return RawKeyboardListener(
    focusNode: FocusNode()..requestFocus(),
    onKey: (event) {
      if (event.isKeyPressed) {
        game.player.onKeyPressed(event.logicalKey);
      } else {
        game.player.onKeyReleased(event.logicalKey);
      }
    },
    child: GameScreen(),
  );
}
```

---

## 🎯 Key Integration Points

### 1. Game Update Loop
```dart
// Called ~60 times per second
game.update(0.016); // 16ms delta time
```

### 2. Keyboard Input
```dart
// Forward to player
player.onKeyPressed(LogicalKeyboardKey.keyW);
player.onKeyReleased(LogicalKeyboardKey.keyW);
```

### 3. Battle Trigger
```dart
// Automatic when player near enemy and presses Space
if (player.isInBattle) {
  showQuiz();
}
```

### 4. Quiz Answer
```dart
// Called when player selects an answer
game.handleAnswerSubmit(selectedAnswerIndex);
```

### 5. State Persistence
```dart
// Save on exit
var saveData = game.levelManager.saveGameState();

// Load on start
game.levelManager.loadGameState(savedData);
```

---

## 📊 Data Flow Example

```
Keyboard Input (W key)
    ↓
player.onKeyPressed(LogicalKeyboardKey.keyW)
    ↓
player.velocityY -= 150
    ↓
game.update(0.016)
    ↓
player.update(0.016)
    ↓
player.y += velocityY * 0.016
    ↓
levelManager.update(0.016)
    ↓
Camera updates to follow player
    ↓
UI redraws with new player position
```

---

## 🔧 Customization

### Change Player Stats
```dart
// In player.dart, modify __init__:
Player({
  this.x = 50,
  this.y = 300,
  this.health = 150,      // Increase HP
  this.maxHealth = 150,
  this.attackPower = 35,  // More damage
  this.level = 1,
});
```

### Add More Levels
```dart
// In level_manager.dart, add to _initializeLevels():
allLevels.add(
  LevelConfig(
    levelNumber: 6,
    title: 'Advanced OOP',
    topic: 'advanced_oop',
    // ... rest of config
  ),
);
```

### Modify Quiz
```dart
// Quizzes are defined in level_manager.dart
// Example: _getVariablesQuizzes()
// Add/modify Quiz objects to change questions
```

---

## ✅ Testing Checklist

- [ ] Run `flutter pub get`
- [ ] Check no compile errors
- [ ] Player moves with WASD
- [ ] Player animated smoothly
- [ ] Enemies patrol and chase
- [ ] Space triggers battle
- [ ] Quiz popup appears
- [ ] Answers validated correctly
- [ ] Health decreases on wrong answer
- [ ] Enemy defeated after all quizzes
- [ ] Level completion detected
- [ ] Score calculated correctly
- [ ] Save/load works

---

## 🎓 Next Steps

1. **Create Main Menu** - Level select and start game
2. **Add Sound Effects** - Use flame_audio
3. **Implement Rendering** - Use Flame or CustomPaint
4. **Add Animations** - Sprite sheets for player/enemies
5. **Polish UI** - Better styling and transitions
6. **Add Settings Screen** - Audio, difficulty, controls
7. **Implement Achievements** - Track player progress
8. **Deploy** - Build APK/iOS app

---

## 📞 Component Methods Reference

### Quick Lookup

**Player:**
- Move: `player.update(dt)`
- Attack: `player.attackEnemy(enemy)`
- Damage: `player.takeDamage(amount)`

**Enemy:**
- AI: `enemy.update(dt, playerX, playerY)`
- Battle: `enemy.handleQuizAnswer(isCorrect)`
- Defeat: `enemy.takeDamage(amount)`

**Level:**
- Progress: `levelManager.update(dt)`
- Battle: `levelManager.playerAttackEnemy(index)`
- Save: `levelManager.saveGameState()`

**Quiz:**
- Show: `quizSystem.displayQuiz(quiz)`
- Answer: `quizSystem.submitAnswer(index)`
- Score: `quizSystem.getStatistics()`

---

## 🎉 You're Ready!

All core game logic is complete and ready to integrate!

- ✅ Player movement system
- ✅ Enemy AI and combat
- ✅ Quiz battle mechanics
- ✅ 5 complete levels with 20+ quizzes
- ✅ Camera and state management
- ✅ Save/load system

**Start building the UI layer and you'll have a full game!** 🚀

