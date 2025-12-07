import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/level_manager.dart';
import 'gameplay_screen.dart';
import 'about.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late LevelManager levelManager;
  bool gameStarted = false;
  int selectedLevel = 1;

  @override
  void initState() {
    super.initState();

    // Force landscape mode
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);

    levelManager = LevelManager();
  }

  @override
  void dispose() {
    // Restore all orientations when leaving screen
    SystemChrome.setPreferredOrientations(DeviceOrientation.values);
    super.dispose();
  }

  void _startGame(int level) {
    levelManager.loadLevel(level);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GamePlayScreen(levelNumber: level),
      ),
    ).then((result) {
      if (result == true) {
        if (level < 5) {
          _startGame(level + 1);
        } else {
          setState(() {
            gameStarted = false;
          });
        }
      }
    });
  }

  void _backToMenu() {
    setState(() {
      gameStarted = false;
    });
  }

  void _nextLevel() {
    if (selectedLevel < 5) {
      _startGame(selectedLevel + 1);
    } else {
      _backToMenu();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background image
        SizedBox.expand(
          child: Image.asset(
            'assets/images/maps/background.jpg',
            fit: BoxFit.cover,
          ),
        ),
        Scaffold(
          backgroundColor: Colors.transparent, // Make scaffold background transparent
          appBar: gameStarted ? _buildAppBar() : null,
          body: !gameStarted ? _buildMainMenu() : _buildGameplay(),
        ),
      ],
    );
  }

  AppBar _buildAppBar() {
    var levelDetails = levelManager.getLevelDetails();
    return AppBar(
      title: Text(levelDetails?['title'] ?? 'Level $selectedLevel'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: _backToMenu,
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.info),
          onPressed: () => _showLevelInfo(levelDetails),
        ),
      ],
    );
  }

  Widget _buildMainMenu() {
  return Center(
    child: SingleChildScrollView(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'TUKLASANON\nPanaw sa Kahibalo',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple),
          ),
          const SizedBox(height: 16),
          const Text(
            'Makabalo ka ug Java Programming bisag nag Adventure raka',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.white70),
          ),
          const SizedBox(height: 48),
          ElevatedButton.icon(
            onPressed: () => _startGame(1),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Sugdi nag Duwa'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showLevelSelect(),
            icon: const Icon(Icons.list),
            label: const Text('Pili ug Lebel'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AboutGame(),
                ),
              );
            },
            icon: const Icon(Icons.info_outline),
            label: const Text('About Game'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              backgroundColor: Colors.white,
              textStyle: const TextStyle(color: Colors.deepPurple),
            ),
          ),
        ],
      ),
    ),
  );
}


  void _showLevelSelect() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Level'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(5, (index) {
              int levelNum = index + 1;
              bool unlocked = levelManager.isLevelUnlocked(levelNum);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: ElevatedButton(
                  onPressed: unlocked
                      ? () {
                          Navigator.pop(context);
                          _startGame(levelNum);
                        }
                      : null,
                  child: Text(
                      'Level $levelNum${!unlocked ? ' (Locked)' : ''}'),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildGameplay() {
    var progress = levelManager.getProgressData();
    var levelDetails = levelManager.getLevelDetails();

    return SingleChildScrollView(
      child: Column(
        children: [
          // Level Map Display
          Container(
            color: Colors.grey[300]?.withOpacity(0.5),
            height: 300,
            width: double.infinity,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.map, size: 64, color: Colors.grey),
                const SizedBox(height: 8),
                Text(
                  'Map: ${levelDetails?['title']}',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Player Stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              color: Colors.white70,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Player Stats',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _StatRow(
                        'Health',
                        '${progress['playerHealth']?.toStringAsFixed(0) ?? 0} / ${progress['playerMaxHealth']?.toStringAsFixed(0) ?? 100}'),
                    _StatRow('Level', '${progress['playerLevel'] ?? 1}'),
                    _StatRow('XP', '${progress['playerXp'] ?? 0}'),
                    _StatRow('Coins', '${progress['playerCoins'] ?? 0}'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Enemy Progress
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card(
              color: Colors.white70,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Level Progress',
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    _StatRow(
                        'Enemies Defeated',
                        '${progress['enemiesDefeated'] ?? 0} / ${progress['totalEnemies'] ?? 0}'),
                    _StatRow(
                        'Level Complete',
                        progress['levelComplete'] == true ? 'Yes ✓' : 'No'),
                    const SizedBox(height: 16),
                    if (progress['levelComplete'] == true)
                      ElevatedButton.icon(
                        onPressed: levelManager.currentLevelNumber < 5
                            ? _nextLevel
                            : _backToMenu,
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(levelManager.currentLevelNumber < 5
                            ? 'Next Level'
                            : 'Back to Menu'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      )
                    else
                      ElevatedButton.icon(
                        onPressed: () => _simulateLevelCompletion(),
                        icon: const Icon(Icons.check),
                        label: const Text('Complete Level (Demo)'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Lesson Content
          if (levelDetails != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                color: Colors.white70,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Lesson',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text('Topic: ${levelDetails['topic']}'),
                      const SizedBox(height: 8),
                      Text('Quizzes: ${levelDetails['quizCount']}'),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showLevelInfo(Map<String, dynamic>? levelDetails) {
    if (levelDetails == null) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(levelDetails['title']),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Topic: ${levelDetails['topic']}'),
              const SizedBox(height: 8),
              Text('Enemies: ${levelDetails['enemyCount']}'),
              const SizedBox(height: 8),
              Text('Quizzes: ${levelDetails['quizCount']}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _simulateLevelCompletion() {
    if (levelManager.player != null) {
      levelManager.levelComplete = true;
      setState(() {});
    }
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;

  const _StatRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
