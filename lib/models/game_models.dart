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
