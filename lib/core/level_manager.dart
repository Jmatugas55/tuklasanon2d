import 'dart:math';
import '../models/game_models.dart';
import 'player.dart';
import 'enemy.dart';

/// Level Manager - Manages level progression, camera systems, and game state
class LevelManager {
  // Current level state
  int currentLevelNumber = 1;
  LevelConfig? currentLevelConfig;
  List<LevelConfig> allLevels = [];

  // Game entities
  Player? player;
  List<Enemy> enemies = [];

  // Camera system (for centering on player)
  double cameraX = 0;
  double cameraY = 0;
  double cameraWidth = 1200; // Landscape width
  double cameraHeight = 600;
  double cameraLerpSpeed = 0.1;

  // Level state
  GameStateEnum gameState = GameStateEnum.mainMenu;
  bool levelComplete = false;
  bool levelFailed = false;
  int enemiesDefeated = 0;
  double levelTimer = 0;

  // Music and sounds
  String currentMusicTrack = '';
  bool soundEnabled = true;

  // Player progress tracking
  int totalXpGained = 0;
  int totalCoinsGained = 0;
  Map<int, bool> levelCompletionStatus = {};

  LevelManager() {
    _initializeLevels();
  }

  /// Initialize all game levels with their configurations
  void _initializeLevels() {
    // Level 1: Variables & Data Types
    allLevels.add(
      LevelConfig(
        levelNumber: 1,
        title: 'Variables & Data Types',
        topic: 'variables_datatypes',
        description:
            'Learn about Java variables and basic data types in this introductory level.',
        mapImagePath: 'assets/images/maps/level1.jfif',
        enemies: [
          EnemyConfig(
            id: 'slime_01',
            name: 'Slime of Confusion',
            type: 'slime',
            level: 1,
            hp: 100.0,
            maxHp: 100.0,
            attackPower: 15.0,
            quizzes: _getVariablesQuizzes(),
            spritePath: 'assets/images/enemies/attack.gif',
          ),
          EnemyConfig(
            id: 'slime_02',
            name: 'armor of Confusion',
            type: 'slime',
            level: 1,
            hp: 100.0,
            maxHp: 100.0,
            attackPower: 15.0,
            quizzes: _getVariablesQuizzes(),
            spritePath: 'assets/images/player/player_idle.gif',
          ),
        ],
        lessonQuizzes: _getVariablesQuizzes(),
        lessonContent: '''
        # Variables & Data Types in Java
        
        ## What are Variables?
        Variables are containers that store data values. They have a name, type, and value.
        
        ## Basic Data Types:
        - **int**: Integer numbers (-2,147,483,648 to 2,147,483,647)
        - **double**: Decimal numbers with high precision
        - **char**: Single character ('a', 'b', 'Z')
        - **boolean**: True or False
        - **String**: Text or sequence of characters
        
        ## Example:
        ```java
        int age = 25;
        double height = 5.9;
        boolean isStudent = true;
        String name = "Laya";
        ```
        
        ## Rules for Variable Names:
        1. Must start with a letter, underscore, or dollar sign
        2. Can contain numbers but not as first character
        3. Case-sensitive (age ≠ Age)
        4. Cannot be Java reserved words
        ''',
        requiredScore: 70,
      ),
    );

    // Level 2: Operators
    allLevels.add(
      LevelConfig(
        levelNumber: 2,
        title: 'Operators',
        topic: 'operators',
        description: 'Master arithmetic, comparison, and logical operators.',
        mapImagePath: 'assets/images/maps/level2.jpg',
        enemies: [
          EnemyConfig(
            id: 'mathfiend_01',
            name: 'Math Fiend',
            type: 'math_fiend',
            level: 2,
            hp: 120.0,
            maxHp: 120.0,
            attackPower: 20.0,
            quizzes: _getOperatorsQuizzes(),
            spritePath: 'assets/images/player/attack.gif',
          ),
        ],
        lessonQuizzes: _getOperatorsQuizzes(),
        lessonContent: '''
        # Operators in Java
        
        ## Arithmetic Operators:
        - **+** : Addition (a + b)
        - **-** : Subtraction (a - b)
        - * : Multiplication (a * b)
        - **/** : Division (a / b)
        - **%** : Modulus/Remainder (a % b)
        
        ## Comparison Operators:
        - **==** : Equal to
        - **!=** : Not equal to
        - **>** : Greater than
        - **<** : Less than
        - **>=** : Greater than or equal to
        - **<=** : Less than or equal to
        
        ## Logical Operators:
        - **&&** : AND (both must be true)
        - **||** : OR (at least one must be true)
        - **!** : NOT (inverts boolean value)
        
        ## Example:
        ```java
        int x = 10, y = 5;
        int sum = x + y;          // 15
        boolean result = x > y;   // true
        boolean both = (x > y) && (y > 0);  // true
        ```
        ''',
        requiredScore: 70,
      ),
    );

    // Level 3: Conditional Statements
    allLevels.add(
      LevelConfig(
        levelNumber: 3,
        title: 'Conditional Statements',
        topic: 'conditionals',
        description: 'Navigate through branching paths using if/else and switch statements.',
        mapImagePath: 'assets/images/maps/level3.jfif',
        enemies: [
          EnemyConfig(
            id: 'golem_01',
            name: 'Logic Golem',
            type: 'logic_golem',
            level: 3,
            hp: 150.0,
            maxHp: 150.0,
            attackPower: 16.0,
            quizzes: _getConditionalsQuizzes(),
            spritePath: 'assets/images/player/hurt.gif',
          ),
        ],
        lessonQuizzes: _getConditionalsQuizzes(),
        lessonContent: '''
        # Conditional Statements in Java
        
        ## if Statement:
        Executes code if condition is true.
        ```java
        if (score > 80) {
          System.out.println("Good job!");
        }
        ```
        
        ## if-else Statement:
        Executes different code for true/false conditions.
        ```java
        if (age >= 18) {
          System.out.println("Adult");
        } else {
          System.out.println("Minor");
        }
        ```
        
        ## if-else if-else Statement:
        Tests multiple conditions.
        ```java
        if (grade == 'A') {
          System.out.println("Excellent");
        } else if (grade == 'B') {
          System.out.println("Good");
        } else {
          System.out.println("Needs improvement");
        }
        ```
        
        ## switch Statement:
        Selects one of many code blocks.
        ```java
        switch(day) {
          case 1: System.out.println("Monday"); break;
          case 2: System.out.println("Tuesday"); break;
          default: System.out.println("Other");
        }
        ```
        
        ## Nested if:
        ```java
        if (age > 18) {
          if (hasLicense) {
            System.out.println("Can drive");
          }
        }
        ```
        ''',
        requiredScore: 70,
      ),
    );

    // Level 4: Loops
    allLevels.add(
      LevelConfig(
        levelNumber: 4,
        title: 'Loops',
        topic: 'loops',
        description: 'Master loop structures to repeat code efficiently.',
        mapImagePath: 'assets/images/maps/level4.jfif',
        enemies: [
          EnemyConfig(
            id: 'loopbug_01',
            name: 'Loop Bug',
            type: 'loop_bug',
            level: 4,
            hp: 100.0,
            maxHp: 100.0,
            attackPower: 24.0,
            quizzes: _getLoopsQuizzes(),
            spritePath: 'assets/images/player/run.gif',
          ),
        ],
        lessonQuizzes: _getLoopsQuizzes(),
        lessonContent: '''
        # Loops in Java
        
        ## for Loop:
        Repeats code a specific number of times.
        ```java
        for (int i = 0; i < 5; i++) {
          System.out.println(i);  // 0, 1, 2, 3, 4
        }
        ```
        
        ## for-each Loop:
        Iterates through arrays/collections.
        ```java
        int[] numbers = {1, 2, 3, 4, 5};
        for (int num : numbers) {
          System.out.println(num);
        }
        ```
        
        ## while Loop:
        Repeats while condition is true.
        ```java
        int i = 0;
        while (i < 5) {
          System.out.println(i);
          i++;
        }
        ```
        
        ## do-while Loop:
        Executes at least once, then checks condition.
        ```java
        int i = 0;
        do {
          System.out.println(i);
          i++;
        } while (i < 5);
        ```
        
        ## Loop Control:
        - **break**: Exits the loop
        - **continue**: Skips to next iteration
        
        ## Example:
        ```java
        for (int i = 0; i < 10; i++) {
          if (i == 5) break;      // Exit when i = 5
          if (i % 2 == 0) continue; // Skip even numbers
          System.out.println(i);
        }
        ```
        ''',
        requiredScore: 70,
      ),
    );

    // Level 5: OOP Basics
    allLevels.add(
      LevelConfig(
        levelNumber: 5,
        title: 'Object-Oriented Programming',
        topic: 'oop_basics',
        description: 'Learn the fundamentals of OOP: classes, objects, and methods.',
        mapImagePath: 'assets/images/maps/level5.avif',
        enemies: [
          EnemyConfig(
            id: 'bugmonster_01',
            name: 'Bug Monster',
            type: 'loop_bug',
            level: 5,
            hp: 100.0,
            maxHp: 100.0,
            attackPower: 30.0,
            quizzes: _getOOPQuizzes(),
            spritePath: 'assets/images/player/attack.gif',
          ),
        ],
        lessonQuizzes: _getOOPQuizzes(),
        lessonContent: '''
        # Object-Oriented Programming in Java
        
        ## Classes:
        Blueprints for creating objects.
        ```java
        public class Car {
          // Attributes
          String color;
          String model;
          int year;
          
          // Constructor
          public Car(String color, String model, int year) {
            this.color = color;
            this.model = model;
            this.year = year;
          }
        }
        ```
        
        ## Objects:
        Instances of a class.
        ```java
        Car car1 = new Car("red", "Toyota", 2020);
        Car car2 = new Car("blue", "Honda", 2021);
        ```
        
        ## Methods:
        Functions that belong to a class.
        ```java
        public void drive() {
          System.out.println("Car is driving");
        }
        
        public String getInfo() {
          return color + " " + model;
        }
        ```
        
        ## Attributes (Properties):
        Variables inside a class that store data.
        
        ## Constructors:
        Special methods that create objects and initialize attributes.
        ```java
        public Car() {  // Default constructor
          this.color = "white";
        }
        ```
        
        ## Key Concepts:
        - **Encapsulation**: Hide internal details
        - **Inheritance**: Classes can inherit from other classes
        - **Polymorphism**: Objects can take multiple forms
        - **Abstraction**: Show only necessary features
        ''',
        requiredScore: 70,
      ),
    );
  }

  /// Quiz definitions for Level 1: Variables & Data Types
  List<Quiz> _getVariablesQuizzes() {
    return [
      Quiz(
        id: 'q1_var',
        question: 'Which data type is used to store whole numbers?',
        options: ['double', 'int', 'boolean', 'String'],
        correctAnswerIndex: 1,
        topic: 'variables_datatypes',
        difficulty: 'easy',
        explanation:
            'The "int" data type stores whole numbers. "double" is for decimals, "boolean" for true/false, and "String" for text.',
        xpReward: 10,
      ),
      Quiz(
        id: 'q2_var',
        question: 'What is the correct way to declare a variable?',
        options: [
          'String name = "John";',
          'name String = "John";',
          '"John" String name =;',
          'String = name "John";'
        ],
        correctAnswerIndex: 0,
        topic: 'variables_datatypes',
        difficulty: 'easy',
        explanation:
            'Correct syntax: dataType variableName = value; In this case: String name = "John";',
        xpReward: 10,
      ),
      Quiz(
        id: 'q3_var',
        question: 'Which is not a primitive data type in Java?',
        options: ['int', 'double', 'boolean', 'Array'],
        correctAnswerIndex: 3,
        topic: 'variables_datatypes',
        difficulty: 'medium',
        explanation:
            'Array is a reference data type, not a primitive. Primitive types are int, double, boolean, char, byte, short, long, float.',
        xpReward: 15,
      ),
      Quiz(
        id: 'q4_var',
        question: 'What is the range of the int data type?',
        options: [
          '0 to 255',
          '-2,147,483,648 to 2,147,483,647',
          '-128 to 127',
          '0 to 65,535'
        ],
        correctAnswerIndex: 1,
        topic: 'variables_datatypes',
        difficulty: 'hard',
        explanation:
            'The int type can hold values from -2,147,483,648 to 2,147,483,647 (32-bit signed integer).',
        xpReward: 20,
      ),
      Quiz(
        id: 'q5_var',
        question: 'Which variable name is valid in Java?',
        options: ['2nd_name', '_private', 'class', 'my-variable'],
        correctAnswerIndex: 1,
        topic: 'variables_datatypes',
        difficulty: 'medium',
        explanation:
            'Valid names start with letter, underscore, or dollar sign. "_private" is valid. "2nd_name" starts with number, "class" is reserved, and hyphens are not allowed.',
        xpReward: 15,
      ),
    ];
  }

  /// Quiz definitions for Level 2: Operators
  List<Quiz> _getOperatorsQuizzes() {
    return [
      Quiz(
        id: 'q1_op',
        question: 'What is the result of 10 % 3?',
        options: ['3', '3.33', '1', '0'],
        correctAnswerIndex: 2,
        topic: 'operators',
        difficulty: 'easy',
        explanation:
            'The modulus operator (%) returns the remainder. 10 divided by 3 equals 3 remainder 1.',
        xpReward: 10,
      ),
      Quiz(
        id: 'q2_op',
        question: 'What operator is used to compare if two values are equal?',
        options: ['=', '==', '!=', '<>'],
        correctAnswerIndex: 1,
        topic: 'operators',
        difficulty: 'easy',
        explanation:
            '"=" is assignment. "==" is comparison for equality. "!=" means not equal. "<>" is not used in Java.',
        xpReward: 10,
      ),
      Quiz(
        id: 'q3_op',
        question: 'What is the result of true && false?',
        options: ['true', 'false', 'null', 'Error'],
        correctAnswerIndex: 1,
        topic: 'operators',
        difficulty: 'medium',
        explanation:
            'The && (AND) operator returns true only if both operands are true. Since one is false, result is false.',
        xpReward: 15,
      ),
      Quiz(
        id: 'q4_op',
        question: 'What is the result of true || false?',
        options: ['true', 'false', 'null', 'Error'],
        correctAnswerIndex: 0,
        topic: 'operators',
        difficulty: 'medium',
        explanation:
            'The || (OR) operator returns true if at least one operand is true. Since one is true, result is true.',
        xpReward: 15,
      ),
      Quiz(
        id: 'q5_op',
        question: 'What is the result of !true?',
        options: ['1', 'false', 'null', '0'],
        correctAnswerIndex: 1,
        topic: 'operators',
        difficulty: 'easy',
        explanation:
            'The ! (NOT) operator inverts boolean values. !true becomes false and !false becomes true.',
        xpReward: 10,
      ),
    ];
  }

  /// Quiz definitions for Level 3: Conditionals
  List<Quiz> _getConditionalsQuizzes() {
    return [
      Quiz(
        id: 'q1_cond',
        question: 'What is the output of this code?\nif (5 > 3) { print("A"); }',
        options: ['A', 'Error', 'Nothing', 'B'],
        correctAnswerIndex: 0,
        topic: 'conditionals',
        difficulty: 'easy',
        explanation:
            'Since 5 is greater than 3, the condition is true, so "A" will be printed.',
        xpReward: 10,
      ),
      Quiz(
        id: 'q2_cond',
        question: 'How many times does this loop run?\nfor (int i = 0; i < 3; i++)',
        options: ['2', '3', '4', '0'],
        correctAnswerIndex: 1,
        topic: 'conditionals',
        difficulty: 'easy',
        explanation:
            'The loop runs while i < 3, so for i = 0, 1, 2. That is 3 times total.',
        xpReward: 10,
      ),
      Quiz(
        id: 'q3_cond',
        question:
            'What is the output of this code?\nint x = 5;\nif (x > 5) { print("A"); }\nelse { print("B"); }',
        options: ['A', 'B', 'AB', 'Error'],
        correctAnswerIndex: 1,
        topic: 'conditionals',
        difficulty: 'medium',
        explanation:
            'Since x equals 5 (not greater than 5), the condition is false, so the else block executes and "B" is printed.',
        xpReward: 15,
      ),
      Quiz(
        id: 'q4_cond',
        question: 'Which statement correctly uses the switch statement?',
        options: [
          'switch x = 5; { case 5: print("five"); }',
          'switch (x) { case 5: print("five"); break; }',
          'switch x { case 5 print("five"); }',
          'case 5: switch (x) { print("five"); }'
        ],
        correctAnswerIndex: 1,
        topic: 'conditionals',
        difficulty: 'hard',
        explanation:
            'Correct syntax: switch (expression) { case value: statements; break; }',
        xpReward: 20,
      ),
      Quiz(
        id: 'q5_cond',
        question:
            'What is the purpose of "break" in a switch statement?',
        options: [
          'To start the program',
          'To exit the switch block',
          'To pause execution',
          'To repeat the switch'
        ],
        correctAnswerIndex: 1,
        topic: 'conditionals',
        difficulty: 'medium',
        explanation:
            'The break statement exits the switch block. Without it, execution continues to the next case (fall-through).',
        xpReward: 15,
      ),
    ];
  }

  /// Quiz definitions for Level 4: Loops
  List<Quiz> _getLoopsQuizzes() {
    return [
      Quiz(
        id: 'q1_loop',
        question: 'How many times does this loop run?\nfor (int i = 0; i <= 5; i++)',
        options: ['5', '6', '4', 'Infinite'],
        correctAnswerIndex: 1,
        topic: 'loops',
        difficulty: 'easy',
        explanation:
            'The loop runs while i <= 5, so for i = 0, 1, 2, 3, 4, 5. That is 6 times.',
        xpReward: 10,
      ),
      Quiz(
        id: 'q2_loop',
        question: 'What does "break" do in a loop?',
        options: [
          'Pauses the loop',
          'Exits the loop immediately',
          'Skips to next iteration',
          'Restarts the loop'
        ],
        correctAnswerIndex: 1,
        topic: 'loops',
        difficulty: 'easy',
        explanation:
            'The "break" statement immediately exits/terminates the loop, regardless of the condition.',
        xpReward: 10,
      ),
      Quiz(
        id: 'q3_loop',
        question: 'What does "continue" do in a loop?',
        options: [
          'Exits the loop',
          'Pauses execution',
          'Skips to the next iteration',
          'Repeats current iteration'
        ],
        correctAnswerIndex: 2,
        topic: 'loops',
        difficulty: 'easy',
        explanation:
            'The "continue" statement skips the rest of the current iteration and jumps to the next iteration.',
        xpReward: 10,
      ),
      Quiz(
        id: 'q4_loop',
        question: 'Which loop is best for iterating through an array?',
        options: ['while', 'do-while', 'for or for-each', 'infinite loop'],
        correctAnswerIndex: 2,
        topic: 'loops',
        difficulty: 'medium',
        explanation:
            'Both for and for-each loops are ideal for arrays. for-each is more convenient: for (int num : array)',
        xpReward: 15,
      ),
      Quiz(
        id: 'q5_loop',
        question:
            'What is the output of this code?\nint sum = 0;\nfor (int i = 1; i <= 3; i++) { sum += i; }\nprint(sum);',
        options: ['6', '5', '3', '0'],
        correctAnswerIndex: 0,
        topic: 'loops',
        difficulty: 'medium',
        explanation:
            'The loop adds: 1 + 2 + 3 = 6. sum += i means sum = sum + i.',
        xpReward: 15,
      ),
    ];
  }

  /// Quiz definitions for Level 5: OOP Basics
  List<Quiz> _getOOPQuizzes() {
    return [
      Quiz(
        id: 'q1_oop',
        question: 'What is a class in Java?',
        options: [
          'An instance of an object',
          'A blueprint for creating objects',
          'A method in a program',
          'A type of variable'
        ],
        correctAnswerIndex: 1,
        topic: 'oop_basics',
        difficulty: 'easy',
        explanation:
            'A class is a template/blueprint that defines the structure and behavior of objects. Objects are instances of classes.',
        xpReward: 10,
      ),
      Quiz(
        id: 'q2_oop',
        question: 'What is the purpose of a constructor?',
        options: [
          'To define methods',
          'To create and initialize objects',
          'To delete objects',
          'To import classes'
        ],
        correctAnswerIndex: 1,
        topic: 'oop_basics',
        difficulty: 'easy',
        explanation:
            'A constructor is a special method called when an object is created. It initializes the object\'s attributes.',
        xpReward: 10,
      ),
      Quiz(
        id: 'q3_oop',
        question: 'What are attributes in a class?',
        options: [
          'Methods that perform actions',
          'Variables that store data for objects',
          'Comments in the code',
          'Access modifiers'
        ],
        correctAnswerIndex: 1,
        topic: 'oop_basics',
        difficulty: 'medium',
        explanation:
            'Attributes are variables inside a class that store data/state for each object. Also called properties or fields.',
        xpReward: 15,
      ),
      Quiz(
        id: 'q4_oop',
        question: 'What are methods in a class?',
        options: [
          'Variables that store numbers',
          'Functions that define behavior and actions',
          'Data types in Java',
          'Import statements'
        ],
        correctAnswerIndex: 1,
        topic: 'oop_basics',
        difficulty: 'medium',
        explanation:
            'Methods are functions inside a class that define what objects can do. They perform actions and operations.',
        xpReward: 15,
      ),
      Quiz(
        id: 'q5_oop',
        question:
            'How do you create an object from a class?\nExample: class Student { }',
        options: [
          'Student s;',
          'Student s = new Student();',
          's = Student();',
          'new Student() s;'
        ],
        correctAnswerIndex: 1,
        topic: 'oop_basics',
        difficulty: 'hard',
        explanation:
            'Correct syntax: ClassName objectName = new ClassName(); The "new" keyword creates a new instance of the class.',
        xpReward: 20,
      ),
    ];
  }

  /// Load a specific level
  void loadLevel(int levelNumber) {
    if (levelNumber < 1 || levelNumber > allLevels.length) {
      return;
    }

    currentLevelNumber = levelNumber;
    currentLevelConfig = allLevels[levelNumber - 1];
    gameState = GameStateEnum.playing;

    // Initialize level entities
    _initializeLevelEntities();
  }

  /// Initialize player and enemies for the current level
  void _initializeLevelEntities() {
    if (currentLevelConfig == null) return;

    // Create player if not exists
    if (player == null) {
      player = Player();
    } else {
      player?.resetForNewLevel();
    }

    // Place player on the ground with small offset to ensure visibility on mobile landscape
    double groundY = cameraHeight - (player?.height ?? 64) - 8;
    player?.y = groundY;
    player?.mapHeight = cameraHeight;

    // Initialize enemies from EnemyConfig
    enemies.clear();
    for (var enemyConfig in currentLevelConfig!.enemies) {
      var enemy = Enemy(
        id: enemyConfig.id,
        name: enemyConfig.name,
        type: enemyConfig.type,
        level: enemyConfig.level,
        x: cameraWidth - 32 - 16, // place at the very right edge (will adjust width)
        y: groundY,
        quizzes: enemyConfig.quizzes,
        xpReward: (25 + (enemyConfig.level * 10)).toInt(),
        coinReward: (5 + (enemyConfig.level * 2)).toInt(),
      );
      // Make enemies stationary for one-on-one encounters
      enemy.patrolSpeed = 0;
      enemy.detectionRange = 0;
      enemy.patrolTimer = 0;
      // adjust x using enemy width if available
      enemy.x = cameraWidth - enemy.width - 16;
      enemies.add(enemy);
    }

    levelComplete = false;
    levelFailed = false;
    enemiesDefeated = 0;
    levelTimer = 0;
  }

  /// Update level and game state each frame
  void update(double deltaTime) {
    if (gameState != GameStateEnum.playing) return;

    levelTimer += deltaTime;

    // Update player
    if (player != null) {
      player!.update(deltaTime);
      _updateCamera(deltaTime);
      player!.findNearbyEnemies();
    }

    // Update enemies
    for (var enemy in enemies) {
      if (!enemy.isDefeated) {
        enemy.update(deltaTime, player?.x ?? 0, player?.y ?? 0);
      }
    }

    // Check level completion
    _checkLevelCompletion();

    // Check level failure
    if (player != null && player!.health <= 0) {
      levelFailed = true;
      gameState = GameStateEnum.gameOver;
    }
  }

  /// Update camera to follow player (smooth lerp)
  void _updateCamera(double deltaTime) {
    if (player == null) return;

    double targetCameraX = player!.x - cameraWidth / 4;
    double targetCameraY = player!.y - cameraHeight / 2;

    // Smooth camera follow with lerp
    cameraX += (targetCameraX - cameraX) * cameraLerpSpeed;
    cameraY += (targetCameraY - cameraY) * cameraLerpSpeed;

    // Ensure camera does not go negative; avoid hardcoded map sizes so it's responsive
    if (cameraX.isNaN || cameraX.isInfinite) cameraX = 0;
    if (cameraY.isNaN || cameraY.isInfinite) cameraY = 0;
    if (cameraX < 0) cameraX = 0;
    if (cameraY < 0) cameraY = 0;
  }

  /// Check if level is complete (all enemies defeated)
  void _checkLevelCompletion() {
    if (enemies.isEmpty) return;

    int defeatedCount = enemies.where((e) => e.isDefeated).length;
    enemiesDefeated = defeatedCount;

    if (defeatedCount == enemies.length) {
      levelComplete = true;
      gameState = GameStateEnum.levelComplete;
      _onLevelComplete();
    }
  }

  /// Handle level completion
  void _onLevelComplete() {
    if (player == null || currentLevelConfig == null) return;

    // Calculate rewards
    int totalXp =
        enemies.fold(0, (sum, enemy) => sum + enemy.xpReward);
    int totalCoins =
        enemies.fold(0, (sum, enemy) => sum + enemy.coinReward);

    player!.addExperiencePoints(totalXp);
    player!.addCoins(totalCoins);

    totalXpGained += totalXp;
    totalCoinsGained += totalCoins;

    // Mark level as completed
    levelCompletionStatus[currentLevelNumber] = true;
  }

  /// Get camera viewport (for rendering)
  Map<String, double> getCameraViewport() {
    return {
      'x': cameraX,
      'y': cameraY,
      'width': cameraWidth,
      'height': cameraHeight,
    };
  }

  /// Handle player attacking enemy
  void playerAttackEnemy(int enemyIndex) {
    if (enemyIndex < 0 || enemyIndex >= enemies.length) return;
    if (player == null) return;

    var enemy = enemies[enemyIndex];
    if (!enemy.isDefeated) {
      player!.attackEnemy(enemy.enemyBounds);
    }
  }

  /// Handle enemy attacking player
  void enemyAttackPlayer(int enemyIndex) {
    if (enemyIndex < 0 || enemyIndex >= enemies.length) return;
    if (player == null) return;

    var enemy = enemies[enemyIndex];
    double damage = enemy.attackPower * (0.8 + Random().nextDouble() * 0.4);
    player!.takeDamage(damage);
  }

  /// Get game progress data
  Map<String, dynamic> getProgressData() {
    return {
      'currentLevel': currentLevelNumber,
      'levelTitle': currentLevelConfig?.title ?? 'Unknown',
      'playerHealth': player?.health ?? 0,
      'playerMaxHealth': player?.maxHealth ?? 100,
      'playerXp': player?.experiencePoints ?? 0,
      'playerLevel': player?.level ?? 1,
      'playerCoins': player?.coins ?? 0,
      'enemiesDefeated': enemiesDefeated,
      'totalEnemies': enemies.length,
      'levelComplete': levelComplete,
      'levelTimer': levelTimer,
      'cameraViewport': getCameraViewport(),
    };
  }

  /// Get level details
  Map<String, dynamic>? getLevelDetails() {
    if (currentLevelConfig == null) return null;

    return {
      'levelNumber': currentLevelConfig!.levelNumber,
      'title': currentLevelConfig!.title,
      'topic': currentLevelConfig!.topic,
      'description': currentLevelConfig!.description,
      'lessonContent': currentLevelConfig!.lessonContent,
      'enemyCount': currentLevelConfig!.enemies.length,
      'quizCount': currentLevelConfig!.lessonQuizzes.length,
    };
  }

  /// Save game state
  Map<String, dynamic> saveGameState() {
    return {
      'currentLevel': currentLevelNumber,
      'playerData': player?.getSaveData() ?? {},
      'completedLevels': levelCompletionStatus,
      'totalXpGained': totalXpGained,
      'totalCoinsGained': totalCoinsGained,
    };
  }

  /// Load game state
  void loadGameState(Map<String, dynamic> saveData) {
    currentLevelNumber = saveData['currentLevel'] ?? 1;

    if (saveData['playerData'] != null) {
      player ??= Player();
      player!.loadSaveData(saveData['playerData']);
    }

    levelCompletionStatus =
        Map<int, bool>.from(saveData['completedLevels'] ?? {});
    totalXpGained = saveData['totalXpGained'] ?? 0;
    totalCoinsGained = saveData['totalCoinsGained'] ?? 0;
  }

  /// Restart current level
  void restartLevel() {
    if (currentLevelConfig != null) {
      loadLevel(currentLevelNumber);
    }
  }

  /// Go to next level
  void nextLevel() {
    if (currentLevelNumber < allLevels.length) {
      loadLevel(currentLevelNumber + 1);
    } else {
      gameState = GameStateEnum.mainMenu;
    }
  }

  /// Check if level is unlocked
  bool isLevelUnlocked(int levelNumber) {
    if (levelNumber == 1) return true;
    return levelCompletionStatus[levelNumber - 1] ?? false;
  }

  /// Get all level summaries
  List<Map<String, dynamic>> getAllLevelSummaries() {
    return allLevels
        .map((level) => {
              'levelNumber': level.levelNumber,
              'title': level.title,
              'topic': level.topic,
              'unlocked': isLevelUnlocked(level.levelNumber),
              'completed': levelCompletionStatus[level.levelNumber] ?? false,
            })
        .toList();
  }
}
