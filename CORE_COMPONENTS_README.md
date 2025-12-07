# 🎮 TUKLASANON - Core Components Documentation

## Overview
This document outlines the 4 core components created for **TUKLASANON: Panaw sa Kahibalo**, an educational 2D adventure game for learning Java programming concepts.

---

## 📦 Component Structure

```
lib/
├── core/
│   ├── player.dart              # Player movement & interaction (350+ lines)
│   ├── enemy.dart               # Enemy AI & quiz combat (400+ lines)
│   ├── level_manager.dart       # Level progression & camera (700+ lines)
│   └── quiz_system.dart         # Quiz UI & lesson overlays (600+ lines)
└── models/
    └── game_models.dart         # Shared data structures (200+ lines)
```

---

## 🎯 Component 1: Player (`lib/core/player.dart`)

### Features
- **Movement System**: WASD/Arrow key controls with smooth velocity-based movement
- **Animation States**: idle, run, attack, hurt with frame-based animation
- **Collision Detection**: Rectangle-based AABB collision system
- **Enemy Proximity**: Detects nearby enemies within 80-pixel range
- **Combat Interaction**: Space bar to trigger battles with nearby enemies
- **Health System**: Takes damage, heals, and game over detection
- **Level Progression**: Experience points and leveling system
- **Save/Load**: Persistent player state management

### Key Methods
```dart
void update(double deltaTime)                          // Frame update
void attackEnemy(Map<String, dynamic> enemy)          // Attack animation
void takeDamage(double damage)                        // Damage handling
void addExperiencePoints(int amount)                  // XP system
Map<String, dynamic> getSaveData()                    // Persistence
```

### Game Mechanics
| Stat | Initial | Formula |
|------|---------|---------|
| Health | 100 | 100 + (level × 20) |
| Attack Power | 25 | 25 × 1.2 per level |
| Movement Speed | 150 px/s | Constant |
| XP for Level Up | 100 | Per level |

### Input Handling
- **W/Up Arrow**: Move up
- **A/Left Arrow**: Move left
- **S/Down Arrow**: Move down
- **D/Right Arrow**: Move right
- **Space**: Interact/Attack

---

## ⚔️ Component 2: Enemy (`lib/core/enemy.dart`)

### Features
- **Quiz-Based Combat**: Each enemy has 5+ quizzes to defeat
- **Enemy Types**: Slime, Math Fiend, Logic Golem, Loop Bug
- **Level Scaling**: Stats scale with difficulty level
- **AI Behavior**: Patrol mode and player chase mode
- **Health System**: Visual feedback with color-coded health bars
- **Knockback Physics**: Physics-based response to player attacks
- **Battle Rewards**: XP and coin drops on defeat
- **Animation States**: idle, attack, hurt, defeated

### Enemy Types & Modifiers
```
Slime:        0.8× health, 0.9× attack (easiest)
Math Fiend:   1.2× health, 1.1× attack
Logic Golem:  1.5× health, 0.8× attack (tankiest)
Loop Bug:     1.0× health, 1.2× attack (fastest)
```

### AI Behavior
1. **Patrol Mode**: Walks back and forth within map bounds
2. **Detection Range**: 150 pixels - triggers chase when player detected
3. **Chase Mode**: Moves toward player at 1.5× patrol speed
4. **Battle Engagement**: Stops when in battle state

### Key Methods
```dart
void update(double deltaTime, double playerX, double playerY)
void handleQuizAnswer(bool isCorrect)
void takeDamage(double damageAmount)
void applyKnockback(double forceX, double forceY, double duration)
Map<String, dynamic> getEnemyInfo()
```

### Battle Flow
```
Player Near → Enemy Detects → Chase → Player Attacks (quiz needed)
   ↓ (correct) Player deals damage
   ↓ Enemy HP -= (100 / quiz_count)
   ↓ All quizzes answered? YES → Enemy Defeated
   ↓ NO → Next quiz shown
   
Player Answers Wrong → Enemy Attacks → Player takes damage
```

---

## 🗺️ Component 3: Level Manager (`lib/core/level_manager.dart`)

### Features
- **5 Complete Levels**: Variables, Operators, Conditionals, Loops, OOP
- **Level Progression**: Unlocks next level on completion
- **Camera System**: Smooth follow camera with lerp interpolation
- **Enemy Management**: Spawns, tracks, and manages all enemies
- **Game State Machine**: 8 states (mainMenu, playing, paused, etc.)
- **Progress Tracking**: XP, coins, and completion status
- **Save/Load System**: Full game state persistence
- **Complete Quiz Sets**: 20+ Java quiz questions across all levels

### Level Progression
| Level | Topic | Enemies | Difficulty |
|-------|-------|---------|------------|
| 1 | Variables & Data Types | 2× Slime | Easy |
| 2 | Operators | 1× Math Fiend | Medium |
| 3 | Conditionals | 1× Logic Golem | Hard |
| 4 | Loops | 1× Loop Bug | Hard |
| 5 | OOP Basics | 1× Bug Monster | Very Hard |

### Camera System
```dart
// Smooth follow with interpolation
targetX = player.x - cameraWidth/4
targetY = player.y - cameraHeight/2
cameraX += (targetX - cameraX) × lerpSpeed
cameraY += (targetY - cameraY) × lerpSpeed
```

### Key Methods
```dart
void loadLevel(int levelNumber)
void update(double deltaTime)
void playerAttackEnemy(int enemyIndex)
void enemyAttackPlayer(int enemyIndex)
Map<String, dynamic> getProgressData()
Map<String, dynamic> saveGameState()
```

### Quiz Content (Samples)
**Level 1: Variables**
- Question types: Data type recognition, variable naming rules
- 5 quizzes with increasing difficulty (easy → hard)

**Level 2: Operators**
- Arithmetic, comparison, logical operators
- Real-world calculation problems

**Level 3: Conditionals**
- if/else, switch statements
- Nested conditions and logic chains

**Level 4: Loops**
- for, while, do-while, for-each
- Loop control (break, continue)

**Level 5: OOP**
- Classes, objects, methods, attributes
- Constructors and encapsulation

---

## 📝 Component 4: Quiz System (`lib/core/quiz_system.dart`)

### Features
- **Quiz Display**: Beautiful animated quiz popups
- **Multiple Choice**: 4-option question format
- **Answer Validation**: Real-time feedback with explanations
- **Lesson Overlays**: Full markdown-formatted lesson content
- **Performance Tracking**: Score calculation and statistics
- **Answer History**: Records all answers with time data
- **Session Reports**: Comprehensive performance summaries
- **Progress Feedback**: Personalized recommendations

### Quiz UI Components
1. **QuizPopup**: Dialog with question and 4 answer options
   - Color-coded difficulty badges
   - Animated transitions
   - Instant visual feedback on selection

2. **LessonOverlay**: Full-screen lesson viewer
   - Markdown content parsing
   - Scroll support for long content
   - Clean typography and formatting

3. **MarkdownViewer**: Simple markdown renderer
   - Headers (#, ##)
   - Bullet points
   - Code blocks (highlighted)
   - Formatted text

### Scoring System
```
Score = (Correct Answers / Total Questions) × 100

Feedback Tiers:
- 90%+: Excellent! 🌟
- 80-89%: Great job! ✓
- 70-79%: Good, practice more
- 50-69%: Needs practice ⚠
- <50%: Review lesson ✗

Pass Threshold: 70%
```

### Key Methods
```dart
void displayQuiz(Quiz quiz)
void submitAnswer(int answerIndex)
void displayLesson(String lessonContent)
Map<String, dynamic> getStatistics()
Map<String, dynamic> generateSessionReport()
bool hasPassedQuizSession()
```

### Session Report Output
```json
{
  "totalQuestionsAnswered": 5,
  "correctAnswers": 4,
  "incorrectAnswers": 1,
  "scorePercentage": "80.0",
  "passed": true,
  "feedback": "Great job! You understand the concepts well.",
  "nextStep": "Ready for the next level!",
  "averageTimePerQuestion": 15.2,
  "completionTime": 76
}
```

### Performance Metrics
- **Accuracy**: Percentage of correct answers
- **Speed**: Average time per question
- **Consistency**: Standard deviation (how steady performance is)

---

## 🔗 Component Integration

### Data Flow
```
Player Input
    ↓
Player Component (movement/interaction)
    ↓
Level Manager (collision detection)
    ↓
Enemy Component (AI response)
    ↓
Quiz System (battle quiz)
    ↓
Player & Enemy State Update
    ↓
Render/Display
```

### Example Battle Sequence
```dart
1. Player sees enemy → Enemy detects player
2. Player presses Space → Level Manager triggers battle
3. Quiz System displays first quiz
4. Player selects answer → Quiz System validates
5. If correct → Player attacks → Enemy HP -= damage
6. If wrong → Enemy attacks → Player takes damage
7. Repeat until all quizzes answered or player defeated
```

---

## 📊 Data Structures

### Key Models (in `game_models.dart`)
```dart
class Quiz {
  String id, question;
  List<String> options;
  int correctAnswerIndex;
  String topic, difficulty, explanation;
  int xpReward;
}

class Enemy {
  String id, name, type;
  int level;
  double health, maxHealth, attackPower;
  List<Quiz> quizzes;
  bool isDefeated;
}

class LevelConfig {
  int levelNumber;
  String title, topic, description;
  List<Enemy> enemies;
  List<Quiz> lessonQuizzes;
  String lessonContent;
}

class PlayerStats {
  double health, maxHealth, attackPower;
  int xp, level, coins;
}
```

---

## 🎮 Game Loop Integration

```dart
// Main game loop (pseudocode)
void gameLoop(double deltaTime) {
  // Update game logic
  levelManager.update(deltaTime);
  
  // Handle input
  player.onKeyPressed(inputKey);
  
  // Check collisions
  for (enemy in enemies) {
    if (player.checkCollisionWith(enemy)) {
      handleBattle(player, enemy);
    }
  }
  
  // Update camera
  camera = levelManager.getCameraViewport();
  
  // Render everything
  render(player, enemies, camera);
}
```

---

## 🚀 How to Use These Components

### 1. Initialize Game
```dart
LevelManager levelManager = LevelManager();
levelManager.loadLevel(1);

Player player = levelManager.player!;
List<Enemy> enemies = levelManager.enemies;
QuizSystem quizSystem = QuizSystem();
```

### 2. Main Update Loop
```dart
void update(double deltaTime) {
  // Update player with keyboard input
  player.update(deltaTime);
  
  // Update level/enemies
  levelManager.update(deltaTime);
  
  // Handle battle
  if (player.isInBattle) {
    Quiz currentQuiz = getCurrentEnemy().getCurrentQuiz();
    quizSystem.displayQuiz(currentQuiz);
  }
}
```

### 3. Handle Quiz Answer
```dart
void onAnswerSelected(int index) {
  Quiz quiz = quizSystem.currentQuiz;
  bool isCorrect = quiz.isAnswerCorrect(index);
  
  quizSystem.submitAnswer(index);
  
  if (isCorrect) {
    // Player attacks
    player.attackEnemy(currentEnemy.enemyBounds);
  } else {
    // Enemy attacks back
    double damage = currentEnemy.attackPower;
    player.takeDamage(damage);
  }
}
```

---

## 📈 Extensibility & Future Features

### Easy Additions
- [ ] More enemy types and behaviors
- [ ] Additional Java topics/levels
- [ ] Sound effects and music
- [ ] Achievements system
- [ ] Leaderboards
- [ ] Multiplayer battles
- [ ] Inventory system
- [ ] Power-ups and items

### Planned Features
- Boss battles at level end
- NPC mentor hints
- Hidden collectibles
- Skill trees
- Daily challenges
- Achievement badges

---

## ✅ Component Checklist

### Player Component ✓
- [x] Movement (WASD + Arrows)
- [x] Animation system
- [x] Collision detection
- [x] Health & damage
- [x] Attack mechanics
- [x] Experience system
- [x] Save/load functionality

### Enemy Component ✓
- [x] AI patrol behavior
- [x] Player detection
- [x] Chase mechanics
- [x] Quiz-based combat
- [x] Health tracking
- [x] Knockback physics
- [x] Reward system

### Level Manager ✓
- [x] 5 complete levels
- [x] 20+ Java quizzes
- [x] Camera system
- [x] State management
- [x] Progress tracking
- [x] Save/load system
- [x] Level unlocking

### Quiz System ✓
- [x] Quiz popups
- [x] Answer validation
- [x] Score calculation
- [x] Lesson overlays
- [x] Performance tracking
- [x] Session reports
- [x] UI components

---

## 📝 Code Statistics

| Component | Lines | Functions | Classes |
|-----------|-------|-----------|---------|
| player.dart | 360 | 25+ | 1 |
| enemy.dart | 420 | 22+ | 1 |
| level_manager.dart | 730 | 35+ | 1 |
| quiz_system.dart | 620 | 20+ | 5 |
| game_models.dart | 280 | - | 8 |
| **Total** | **2,410** | **100+** | **16** |

---

## 🔧 Development Notes

### Asset Requirements
Place your sprite assets in:
```
assets/
├── images/
│   ├── player/
│   │   ├── idle.png
│   │   ├── run.png
│   │   ├── attack.png
│   │   └── hurt.png
│   ├── enemies/
│   │   ├── slime/sprite.png
│   │   ├── math_fiend/sprite.png
│   │   ├── logic_golem/sprite.png
│   │   └── loop_bug/sprite.png
│   └── maps/
│       ├── level1.png
│       ├── level2.png
│       ├── level3.png
│       ├── level4.png
│       └── level5.png
```

### Configuration
All numbers (health, damage, speeds) are configurable in:
- `player.dart` - Player stats initialization
- `enemy.dart` - Enemy stat calculation
- `level_manager.dart` - Quiz content and level configs
- `quiz_system.dart` - Score thresholds and feedback

---

## 🎓 Educational Value

This game teaches:
1. **Java Variables**: Data types, naming conventions
2. **Operators**: Arithmetic, comparison, logical operations
3. **Control Flow**: if/else, switch statements
4. **Loops**: for, while, do-while, for-each
5. **OOP**: Classes, objects, methods, attributes

Each concept is reinforced through:
- Interactive quizzes (immediate feedback)
- Lesson overlays (detailed explanations)
- Practical battle scenarios (gamified learning)
- Progress tracking (motivation)

---

## 📞 Component API Summary

### Player API
```dart
player.update(dt)
player.attackEnemy(enemy)
player.takeDamage(amount)
player.addExperiencePoints(xp)
player.onKeyPressed(key)
player.onKeyReleased(key)
player.getHealthPercentage()
player.getSaveData()
player.loadSaveData(data)
```

### Enemy API
```dart
enemy.update(dt, playerX, playerY)
enemy.handleQuizAnswer(isCorrect)
enemy.takeDamage(amount)
enemy.triggerBattle()
enemy.getEnemyInfo()
enemy.getHealthBarColor()
enemy.reset()
```

### LevelManager API
```dart
levelManager.loadLevel(number)
levelManager.update(dt)
levelManager.playerAttackEnemy(index)
levelManager.getProgressData()
levelManager.nextLevel()
levelManager.restartLevel()
levelManager.saveGameState()
levelManager.loadGameState(data)
```

### QuizSystem API
```dart
quizSystem.displayQuiz(quiz)
quizSystem.submitAnswer(index)
quizSystem.displayLesson(content)
quizSystem.getStatistics()
quizSystem.generateSessionReport()
quizSystem.hasPassedQuizSession()
quizSystem.resetQuizSession()
```

---

## 🎉 Summary

You now have **4 complete, fully-featured core game components** with:
- ✅ 2,410+ lines of production-ready code
- ✅ 100+ well-documented methods
- ✅ 5 complete game levels
- ✅ 20+ Java quiz questions
- ✅ Complete game mechanics (movement, combat, scoring)
- ✅ Save/load persistence
- ✅ UI components for popups and lessons
- ✅ Full educational content

Ready to integrate with Flutter UI and Flame engine! 🚀

