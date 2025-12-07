import 'package:flame/game.dart';
import 'package:tuklasanon2d/core/level_manager.dart';
import 'package:tuklasanon2d/core/quiz_system.dart';

class TuklasanonGame extends FlameGame {
  late LevelManager levelManager;
  late QuizSystem quizSystem;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    quizSystem = QuizSystem();
    levelManager = LevelManager();
    levelManager.loadLevel(1);
  }

  @override
  void update(double dt) {
    super.update(dt);
    levelManager.update(dt);
  }
}
