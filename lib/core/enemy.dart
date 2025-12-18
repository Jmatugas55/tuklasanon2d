import 'package:flutter/material.dart';
import 'dart:math';
import '../models/game_models.dart';

/// Enemy Component - Handles enemy behavior, quiz-based combat, and interactions
class Enemy {
  // Enemy identification and stats
  final String id;
  final String name;
  final String type; // 'slime', 'math_fiend', 'logic_golem', 'loop_bug'
  int level = 1;
  double health = 100;
  double maxHealth = 100;
  double attackPower = 20;

  // Position and movement
  double x = 300;
  double y = 200;
  double width = 32;
  double height = 64;
  double velocityX = 0;
  double velocityY = 0;

  // Animation
  String currentAnimationState = 'idle'; // 'idle', 'attack', 'hurt', 'defeated'
  int animationFrameIndex = 0;
  double animationTimer = 0;

  // Battle system
  bool isInBattle = false;
  List<Quiz> quizzes = [];
  int currentQuizIndex = 0;
  bool waitingForAnswer = false;
  double battleDuration = 0;
  double knockbackX = 0;
  double knockbackY = 0;
  double knockbackTimer = 0;

  // Proximity and behavior
  double detectionRange = 150;
  bool hasDetectedPlayer = false;
  double patrolTimer = 0;
  PatrolDirection patrolDirection = PatrolDirection.right;
  double patrolSpeed = 50;

  // Rewards
  int xpReward = 0;
  int coinReward = 0;
  bool isDefeated = false;
  // Flag to indicate defeated animation started; `isDefeated` will be set
  // only after the defeated animation completes to allow the sprite to remain
  // visible for the defeat animation and potential interactions.
  bool defeatedAnimationStarted = false;

  // Enemy bounds
  late Map<String, dynamic> enemyBounds;

  Enemy({
    required this.id,
    required this.name,
    required this.type,
    this.level = 1,
    this.x = 300,
    this.y = 200,
    required this.quizzes,
    this.xpReward = 50,
    this.coinReward = 10,
  }) {
    _initializeStats();
    _calculateRewards();
  }

  /// Initialize enemy stats based on level
  void _initializeStats() {
    maxHealth = 100 + (level * 20);
    health = maxHealth;
    attackPower = 15 + (level * 5);
    
    // Set size based on level - level 1 bigger than player (32x64)
    width = 32 + (level * 8);  // 40, 48, 56, 64, 72
    height = 64 + (level * 16); // 80, 96, 112, 128, 144
    
    // Type-specific modifiers
    switch (type) {
      case 'slime':
        maxHealth *= 0.8;
        attackPower *= 0.9;
        break;
      case 'math_fiend':
        maxHealth *= 1.2;
        attackPower *= 1.1;
        break;
      case 'logic_golem':
        maxHealth *= 1.5;
        attackPower *= 0.8;
        break;
      case 'loop_bug':
        maxHealth *= 1.0;
        attackPower *= 1.2;
        break;
    }
    
    health = maxHealth;
  }

  /// Calculate rewards based on level and difficulty
  void _calculateRewards() {
    xpReward = 50 + (level * 10);
    coinReward = 10 + (level * 5);
  }

  /// Update enemy behavior each frame
  void update(double deltaTime, double playerX, double playerY) {
    if (isDefeated) return;

    // Update battle state
    if (isInBattle) {
      battleDuration += deltaTime;
    }

    // Update knockback
    if (knockbackTimer > 0) {
      knockbackTimer -= deltaTime;
      x += knockbackX * deltaTime;
      y += knockbackY * deltaTime;
      knockbackX *= 0.95; // Friction
      knockbackY *= 0.95;
    } else {
      // Patrol or chase behavior
      if (!isInBattle) {
        _updateAIBehavior(deltaTime, playerX, playerY);
      }
    }

    // Update animation
    _updateAnimations(deltaTime);
    _updateBounds();

    // Clamp to map boundaries
    _clampToMapBounds();
  }

  /// Update enemy AI - patrol or chase player
  void _updateAIBehavior(double deltaTime, double playerX, double playerY) {
    double distanceToPlayer = _calculateDistance(x, y, playerX, playerY);

    if (distanceToPlayer < detectionRange) {
      // Chase player
      hasDetectedPlayer = true;
      _chasePlayer(playerX, playerY, deltaTime);
    } else {
      // Patrol area
      hasDetectedPlayer = false;
      _patrol(deltaTime);
    }
  }

  /// Patrol behavior - move back and forth
  void _patrol(double deltaTime) {
    patrolTimer += deltaTime;

    // Change direction every 3 seconds or at patrol boundaries
    if (patrolTimer >= 3.0 || x < 100 || x > 700) {
      patrolDirection = patrolDirection == PatrolDirection.left
          ? PatrolDirection.right
          : PatrolDirection.left;
      patrolTimer = 0;
    }

    // Move
    if (patrolDirection == PatrolDirection.left) {
      x -= patrolSpeed * deltaTime;
      currentAnimationState = 'idle';
    } else {
      x += patrolSpeed * deltaTime;
      currentAnimationState = 'idle';
    }
  }

  /// Chase player
  void _chasePlayer(double playerX, double playerY, double deltaTime) {
    double distance = _calculateDistance(x, y, playerX, playerY);
    
    if (distance > 0) {
      // Calculate direction vector
      double dirX = (playerX - x) / distance;
      double dirY = (playerY - y) / distance;

      // Move towards player with increased speed
      double chaseSpeed = patrolSpeed * 1.5;
      x += dirX * chaseSpeed * deltaTime;
      y += dirY * chaseSpeed * deltaTime;

      currentAnimationState = 'idle';
    }
  }

  /// Update animation frames
  void _updateAnimations(double deltaTime) {
    animationTimer += deltaTime;

    if (currentAnimationState == 'hurt' && animationTimer >= 0.3) {
      currentAnimationState = 'idle';
      animationTimer = 0;
    }

    if (currentAnimationState == 'attack' && animationTimer >= 0.2) {
      currentAnimationState = 'idle';
      animationTimer = 0;
    }

    if (currentAnimationState == 'defeated' && animationTimer >= 1.0) {
      // Enemy defeated animation complete
      isDefeated = true;
      defeatedAnimationStarted = false;
    }

    // Frame index update for animation
    if (animationTimer >= 0.1) {
      animationFrameIndex = (animationFrameIndex + 1) % 4;
      animationTimer = 0;
    }
  }

  /// Update enemy collision bounds
  void _updateBounds() {
    enemyBounds = {
      'x': x,
      'y': y,
      'width': width,
      'height': height,
    };
  }

  /// Clamp enemy to map boundaries
  void _clampToMapBounds() {
    if (x < 0) x = 0;
    if (x + width > 800) x = 800 - width;
    if (y < 0) y = 0;
    if (y + height > 600) y = 600 - height;
  }

  /// Get current quiz question for battle
  Quiz getCurrentQuiz() {
    if (quizzes.isEmpty) {
      return Quiz(
        id: 'default',
        question: 'Default Question',
        options: ['A', 'B', 'C', 'D'],
        correctAnswerIndex: 0,
        topic: 'general',
        difficulty: 'easy',
        explanation: 'No quiz available',
      );
    }
    return quizzes[currentQuizIndex % quizzes.length];
  }

  /// Handle player answer to quiz
  void handleQuizAnswer(bool isCorrect) {
    if (!isCorrect) {
      // Wrong answer - enemy attacks player
      currentAnimationState = 'attack';
      attackPower += 5; // Bonus damage for this attack
    } else {
      // Correct answer - enemy takes damage
      double damagePerCorrect = maxHealth / quizzes.length;
      takeDamage(damagePerCorrect);
      currentQuizIndex++;
      
      // If all quizzes answered and enemy not defeated, defeat anyway
      if (currentQuizIndex >= quizzes.length && !isDefeated) {
        _onDefeated();
      }
    }

    waitingForAnswer = false;
  }

  /// Take damage from player
  void takeDamage(double damageAmount) {
    health -= damageAmount;
    debugPrint('[Enemy] $name took $damageAmount damage, HP=$health/$maxHealth');
    currentAnimationState = 'hurt';
    animationTimer = 0;

    if (health <= 0) {
      health = 0;
      debugPrint('[Enemy] $name defeated!');
      _onDefeated();
    }
  }

  /// Apply knockback to enemy
  void applyKnockback(double forceX, double forceY, double duration) {
    knockbackX = forceX;
    knockbackY = forceY;
    knockbackTimer = duration;
  }

  /// Enemy defeated - trigger rewards and animations
  void _onDefeated() {
    // Start defeated animation; only set `isDefeated` after animation finishes
    isInBattle = false;
    defeatedAnimationStarted = true;
    currentAnimationState = 'defeated';
    animationTimer = 0;
  }

  /// Trigger battle with player
  void triggerBattle() {
    isInBattle = true;
    battleDuration = 0;
    waitingForAnswer = true;
    currentQuizIndex = 0;
  }

  /// End battle (player lost)
  void endBattle() {
    isInBattle = false;
    waitingForAnswer = false;
    currentQuizIndex = 0;
  }

  /// Check collision with player
  bool checkCollisionWith(double playerX, double playerY, double playerWidth,
      double playerHeight) {
    return _rectsOverlap(
      x,
      y,
      width,
      height,
      playerX,
      playerY,
      playerWidth,
      playerHeight,
    );
  }

  /// Get enemy info for UI display
  Map<String, dynamic> getEnemyInfo() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'level': level,
      'health': health,
      'maxHealth': maxHealth,
      'healthPercentage': health / maxHealth,
      'quizzesRemaining': (quizzes.length - currentQuizIndex).clamp(0, quizzes.length),
      'isDefeated': isDefeated,
      'xpReward': xpReward,
      'coinReward': coinReward,
    };
  }

  /// Get save data for persistence
  Map<String, dynamic> getSaveData() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'level': level,
      'health': health,
      'maxHealth': maxHealth,
      'x': x,
      'y': y,
      'isDefeated': isDefeated,
      'currentQuizIndex': currentQuizIndex,
    };
  }

  /// Load from save data
  void loadSaveData(Map<String, dynamic> data) {
    health = (data['health'] as num?)?.toDouble() ?? maxHealth;
    x = (data['x'] as num?)?.toDouble() ?? 300;
    y = (data['y'] as num?)?.toDouble() ?? 200;
    isDefeated = data['isDefeated'] as bool? ?? false;
    currentQuizIndex = data['currentQuizIndex'] as int? ?? 0;
  }

  /// Reset enemy for level replay
  void reset() {
    health = maxHealth;
    isInBattle = false;
    isDefeated = false;
    currentQuizIndex = 0;
    waitingForAnswer = false;
    hasDetectedPlayer = false;
    currentAnimationState = 'idle';
    knockbackTimer = 0;
  }

  // Utility functions

  /// Calculate distance between two points
  double _calculateDistance(double x1, double y1, double x2, double y2) {
    double dx = x2 - x1;
    double dy = y2 - y1;
    return sqrt(dx * dx + dy * dy);
  }

  /// Check if two rectangles overlap
  bool _rectsOverlap(double x1, double y1, double w1, double h1, double x2,
      double y2, double w2, double h2) {
    return x1 < x2 + w2 && x1 + w1 > x2 && y1 < y2 + h2 && y1 + h1 > y2;
  }

  /// Get enemy type display name
  String getTypeDisplayName() {
    switch (type) {
      case 'slime':
        return 'Slime of Confusion';
      case 'math_fiend':
        return 'Math Fiend';
      case 'logic_golem':
        return 'Logic Golem';
      case 'loop_bug':
        return 'Loop Bug';
      default:
        return 'Unknown Enemy';
    }
  }

  /// Get health bar color based on remaining health
  Color getHealthBarColor() {
    double percentage = health / maxHealth;
    if (percentage > 0.5) {
      return Colors.green;
    } else if (percentage > 0.25) {
      return Colors.yellow;
    } else {
      return Colors.red;
    }
  }
}

/// Patrol direction enum
enum PatrolDirection {
  left,
  right,
}
