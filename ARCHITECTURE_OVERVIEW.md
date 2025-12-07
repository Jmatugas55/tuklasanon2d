# 🎮 TUKLASANON - Game Architecture Overview

## 📊 System Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                    TUKLASANON GAME SYSTEM                   │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────┐
        │    LEVEL MANAGER (Core Controller)  │
        │  - State machine (8 states)         │
        │  - Level progression (1-5)          │
        │  - Camera system (smooth follow)    │
        │  - Progress tracking                │
        │  - Save/Load management             │
        └─────────────────────────────────────┘
                   │           │           │
                   ▼           ▼           ▼
        ┌──────────────┐ ┌──────────────┐ ┌──────────────┐
        │    PLAYER    │ │   ENEMIES    │ │  QUIZ SYSTEM │
        ├──────────────┤ ├──────────────┤ ├──────────────┤
        │Movement      │ │AI (Patrol)   │ │Questions     │
        │Animation     │ │Chase Mode    │ │Answers       │
        │Combat        │ │Detection     │ │Feedback      │
        │Health        │ │Combat        │ │Scoring       │
        │Progression   │ │Knockback     │ │Lessons       │
        │Save/Load     │ │Save/Load     │ │Reports       │
        └──────────────┘ └──────────────┘ └──────────────┘
                   │           │           │
                   └───────────┴───────────┘
                              │
                              ▼
        ┌─────────────────────────────────────┐
        │     GAME MODELS (Shared Data)       │
        │  - Quiz definition                  │
        │  - Enemy configuration              │
        │  - Level configuration              │
        │  - Player stats                     │
        │  - Battle results                   │
        └─────────────────────────────────────┘
                              │
                              ▼
        ┌─────────────────────────────────────┐
        │        FLUTTER UI LAYER             │
        │  - Main menu                        │
        │  - Game screen                      │
        │  - Quiz popups                      │
        │  - Lesson overlays                  │
        │  - HUD elements                     │
        └─────────────────────────────────────┘
```

---

## 🔄 Game Loop Flow

```
┌──────────────────────────────────────┐
│         INPUT HANDLING               │
│  - Keyboard (WASD, Space)            │
│  - Mouse (pause, menus)              │
└──────────────────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│    PLAYER UPDATE (Δt = 16ms)        │
│  - Movement calculation              │
│  - Animation frame update            │
│  - Collision checking                │
│  - Boundary clamping                 │
└──────────────────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│    ENEMY UPDATE (per enemy)          │
│  - AI behavior                       │
│  - Position update                   │
│  - Animation update                  │
│  - Knockback physics                 │
└──────────────────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│   COLLISION DETECTION                │
│  - Player vs Enemy                   │
│  - Player vs World                   │
└──────────────────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│    LEVEL STATE UPDATE                │
│  - Battle logic                      │
│  - Completion checking               │
│  - Camera update                     │
└──────────────────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│    QUIZ INTERACTION (if in battle)   │
│  - Display question                  │
│  - Validate answer                   │
│  - Apply results                     │
└──────────────────────────────────────┘
           │
           ▼
┌──────────────────────────────────────┐
│      RENDER (Draw to screen)         │
│  - Background/map                    │
│  - Enemies                           │
│  - Player                            │
│  - UI/HUD                            │
│  - Overlays                          │
└──────────────────────────────────────┘
           │
           ▼
         REPEAT
```

---

## 🎯 Component Interaction Map

```
                    ┌─────────────────┐
                    │  LEVEL MANAGER  │
                    └─────────────────┘
                          /│\
                        / │ \
                       /  │  \
                      /   │   \
                     /    │    \
                    /     │     \
                   ▼      ▼      ▼
            ┌─────────┐ ┌────────┐ ┌───────────┐
            │ PLAYER  │◄─┤ ENEMY │◄─┤ QUIZ SYS │
            └─────────┘ └────────┘ └───────────┘
                 △        △  │         △  │
                 │        │  │         │  │
                 └────────┼──┴─────────┘  │
                          │               │
                   Collision              Answer
                  Detection             Validation
                          │               │
                          └───────┬───────┘
                                  ▼
                          Game State Update
```

---

## 📊 Data Flow: Battle Sequence

```
PLAYER SPOTS ENEMY
        │
        ▼
Proximity Check (80px range)
        │
        YES
        │
        ▼
Player Press Space
        │
        ▼
Level Manager: playerAttackEnemy()
        │
        ├─► Enemy.triggerBattle()
        │       ▼
        │   isInBattle = true
        │       │
        │       └─► QuizSystem.displayQuiz()
        │               ▼
        │           Show first question
        │
        └─► Quiz UI Renders
                ▼
        Player Selects Answer
                ▼
        QuizSystem.submitAnswer(index)
                ▼
            ┌───────────────────┐
            │ Correct?          │
            └─────┬──────┬──────┘
                  │      │
            YES   │      │   NO
                  ▼      ▼
            Player     Enemy
            Attacks    Attacks
                │      │
                └───┬──┘
                    ▼
            Check Battle Progress
                    ▼
            ┌───────────────────┐
            │ All Quizzes Done? │
            └─────┬──────┬──────┘
                  │      │
            YES   │      │   NO
                  ▼      ▼
            Enemy      Next
            Defeated   Question
                │
                ▼
            Reward Player
            (XP, Coins)
```

---

## 🎮 Level Structure

```
┌─ LEVEL 1 ─────────────────────────────────────┐
│ Topic: Variables & Data Types                  │
│ Enemies: 2× Slime (Level 1)                   │
│ Quizzes Per Enemy: 5                          │
│ Total Content: 2000+ words                    │
│ Topics Covered:                               │
│  - int, double, char, boolean, String         │
│  - Variable naming rules                      │
│  - Scope and initialization                   │
└────────────────────────────────────────────────┘
        │
        ▼ (On Completion)
┌─ LEVEL 2 ─────────────────────────────────────┐
│ Topic: Operators                               │
│ Enemies: 1× Math Fiend (Level 2)              │
│ Quizzes Per Enemy: 5                          │
│ Total Content: 2000+ words                    │
│ Topics Covered:                               │
│  - Arithmetic (+, -, *, /, %)                │
│  - Comparison (==, !=, <, >, etc)            │
│  - Logical (&&, ||, !)                       │
└────────────────────────────────────────────────┘
        │
        ▼ (On Completion)
┌─ LEVEL 3 ─────────────────────────────────────┐
│ Topic: Conditional Statements                  │
│ Enemies: 1× Logic Golem (Level 3)             │
│ Quizzes Per Enemy: 5                          │
│ Total Content: 2000+ words                    │
│ Topics Covered:                               │
│  - if/else statements                         │
│  - switch-case statements                     │
│  - Nested conditions                          │
└────────────────────────────────────────────────┘
        │
        ▼ (On Completion)
┌─ LEVEL 4 ─────────────────────────────────────┐
│ Topic: Loops                                    │
│ Enemies: 1× Loop Bug (Level 4)                 │
│ Quizzes Per Enemy: 5                          │
│ Total Content: 2000+ words                    │
│ Topics Covered:                               │
│  - for loops                                  │
│  - while loops                                │
│  - do-while loops                             │
│  - for-each loops                             │
│  - break & continue                           │
└────────────────────────────────────────────────┘
        │
        ▼ (On Completion)
┌─ LEVEL 5 ─────────────────────────────────────┐
│ Topic: Object-Oriented Programming             │
│ Enemies: 1× Bug Monster (Level 5)              │
│ Quizzes Per Enemy: 5                          │
│ Total Content: 2000+ words                    │
│ Topics Covered:                               │
│  - Classes                                    │
│  - Objects                                    │
│  - Methods                                    │
│  - Attributes                                 │
│  - Constructors                               │
└────────────────────────────────────────────────┘
        │
        ▼ (On Completion)
   GAME WON!
```

---

## 📈 Enemy Type Hierarchy

```
                    ENEMY (Base)
                        │
        ┌───────────────┼───────────────┬───────────┐
        │               │               │           │
        ▼               ▼               ▼           ▼
     SLIME        MATH FIEND    LOGIC GOLEM    LOOP BUG
   (0.8x)          (1.2x)          (1.5x)       (1x)
   
   Stats:          Stats:          Stats:       Stats:
   HP: Low         HP: Medium      HP: High    HP: Medium
   ATK: Low        ATK: High       ATK: Low    ATK: High
   SPD: Normal     SPD: Normal     SPD: Slow   SPD: Fast
   
   Behavior:       Behavior:       Behavior:   Behavior:
   Easy AI         Standard AI     Tank AI     Aggressive
   Slow            Moderate        Slow        Fast
```

---

## 🎓 Quiz Difficulty Progression

```
LEVEL 1: VARIABLES
  Q1: Easy    (basic type recognition)
  Q2: Easy    (simple naming rules)
  Q3: Medium  (scope understanding)
  Q4: Hard    (type range knowledge)
  Q5: Medium  (variable naming rules)

LEVEL 2: OPERATORS
  Q1: Easy    (modulus operation)
  Q2: Easy    (equality operator)
  Q3: Medium  (AND operator logic)
  Q4: Medium  (OR operator logic)
  Q5: Easy    (NOT operator)

LEVEL 3: CONDITIONALS
  Q1: Easy    (if condition)
  Q2: Easy    (loop counting)
  Q3: Medium  (if-else logic)
  Q4: Hard    (switch statement syntax)
  Q5: Medium  (break statement purpose)

LEVEL 4: LOOPS
  Q1: Easy    (for loop counting)
  Q2: Easy    (break statement)
  Q3: Easy    (continue statement)
  Q4: Medium  (best loop choice)
  Q5: Medium  (sum calculation)

LEVEL 5: OOP
  Q1: Easy    (class definition)
  Q2: Easy    (constructor purpose)
  Q3: Medium  (attributes definition)
  Q4: Medium  (methods definition)
  Q5: Hard    (object creation syntax)

Grade Curve:
 90%+ = Excellent 🌟
 80%+ = Great ✓
 70%+ = Good
 <70% = Needs Practice
```

---

## 💾 Save Game Structure

```
Game Save Data
├── Current Level: 1-5
├── Player Stats
│   ├── Health: 0-100
│   ├── Max Health: 100+
│   ├── Attack Power: 25+
│   ├── Experience: 0+
│   ├── Level: 1+
│   ├── Coins: 0+
│   └── Position (x, y)
├── Completed Levels: [1, 2, 3]
├── Total XP Gained: 0+
├── Total Coins Gained: 0+
└── Timestamp: ISO 8601
```

---

## 🎯 Component Responsibilities

```
PLAYER
├─ Know own position & velocity
├─ Update animation state
├─ Calculate collisions
├─ Track health & damage
├─ Manage experience points
├─ Handle input
└─ Provide game-readable state

ENEMY
├─ Know own position & health
├─ Execute AI behavior
├─ Manage quiz battle
├─ Calculate rewards
├─ Track animation state
├─ Handle knockback
└─ Provide game-readable state

LEVEL MANAGER
├─ Manage game state
├─ Handle level progression
├─ Update camera
├─ Track player/enemies
├─ Detect completion
├─ Save/load game
└─ Coordinate all systems

QUIZ SYSTEM
├─ Display quizzes
├─ Validate answers
├─ Track performance
├─ Show feedback
├─ Display lessons
├─ Generate reports
└─ Provide UI data

GAME MODELS
├─ Define data structures
├─ Handle serialization
├─ Provide validation
└─ Enable persistence
```

---

## 📊 Performance Profile

```
60 FPS Target (16ms per frame)

Frame Budget Allocation:
├─ Input Processing: 1ms
├─ Player Update: 2ms
├─ Enemy Updates: 3ms (1ms × 3 enemies)
├─ Collision Detection: 2ms
├─ Level Logic: 1ms
├─ Quiz System: 1ms
├─ Rendering: 5ms
└─ Reserve: 1ms

Total: ~16ms ✓
```

---

## 🚀 Scaling Potential

```
Current State:
├─ 5 Levels
├─ 8-12 Enemies
├─ 20+ Quizzes
└─ ~5000 lines total

Easily Scalable To:
├─ 20+ Levels (just add configs)
├─ 100+ Enemies (same system)
├─ 200+ Quizzes (same system)
└─ Multiple campaigns

Architecture Supports:
├─ Additional enemy types
├─ New Java topics
├─ Difficulty scaling
├─ Multiplayer battles
├─ Achievement system
└─ Leaderboards
```

---

## ✨ Key Design Patterns

```
Used Patterns:
├─ State Machine (Game state)
├─ Observer Pattern (Enemy detection)
├─ Factory Pattern (Enemy creation)
├─ Component Pattern (Game systems)
├─ Strategy Pattern (Enemy AI)
├─ Repository Pattern (Level data)
└─ Builder Pattern (Quiz creation)

Benefits:
├─ Maintainability
├─ Extensibility
├─ Testability
├─ Reusability
└─ Clean Architecture
```

---

## 📞 Quick Reference

### File Locations
```
Player:         lib/core/player.dart
Enemy:          lib/core/enemy.dart
Level Manager:  lib/core/level_manager.dart
Quiz System:    lib/core/quiz_system.dart
Models:         lib/models/game_models.dart
```

### Main Classes
```
Player              - Player character
Enemy               - Enemy entity
LevelManager        - Game orchestrator
QuizSystem          - Quiz & lesson handler
Quiz                - Question data
```

### Entry Point
```dart
LevelManager levelManager = LevelManager();
levelManager.loadLevel(1);
levelManager.update(0.016);
```

---

## 🎉 Summary

**TUKLASANON is a complete educational game system featuring:**

- ✅ 4 core game components (2,410+ lines)
- ✅ 5 complete levels teaching Java
- ✅ 20+ quizzes with feedback
- ✅ Full game mechanics (movement, combat, progression)
- ✅ Save/load persistence
- ✅ Camera system
- ✅ AI behavior
- ✅ Educational content

**Ready for Flutter + Flame integration!** 🚀

