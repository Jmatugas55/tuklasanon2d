import 'package:flutter/services.dart';
import 'dart:math' show sqrt;

/// Responsive Player Component
class Player {
// Screen size
double screenWidth = 800;
double screenHeight = 600;

// Player stats
double health = 100;
double maxHealth = 100;
double attackPower = 25;
double speed = 250;
double knockbackForce = 100;

// Physics
double gravity = 900;
double jumpImpulse = 380;

// Player state
String currentAnimationState = 'idle';
int animationFrameIndex = 0;
double animationTimer = 0;

// Movement
double velocityX = 0;
double velocityY = 0;
bool isMoving = false;
bool isFacingRight = true;
bool isOnGround = true;

// Position & size
double x = 50;
double y = 100;
double width = 50;
double height = 80;

// Collision
Map<String, dynamic> playerBounds = {'x': 0, 'y': 0, 'width': 32, 'height': 64};
List<Map<String, dynamic>> nearbyEnemies = [];
Map<String, dynamic>? currentTargetEnemy;

// Input
Set<LogicalKeyboardKey> pressedKeys = {};
bool canAttack = true;
double attackCooldown = 0;

// Map size
double mapWidth = 1100;
double mapHeight = 600;

// Player progression
int experiencePoints = 0;
int level = 1;
int coins = 0;

// Battle state
bool isInBattle = false;
double battleCooldown = 0;

Player({
this.x = 100,
this.y = 300,
this.health = 100,
this.maxHealth = 100,
this.attackPower = 25,
this.level = 1,
});

/// Update screen size and scale player + map
void updateScreenSize(double w, double h) {
screenWidth = w;
screenHeight = h;

// Map/world scaling
mapWidth = (w * 2.0).clamp(800.0, 4000.0);
mapHeight = (h * 1.0).clamp(400.0, 3000.0);

// Player size scaling
width = (w * 0.08).clamp(24.0, 120.0);
height = (h * 0.17).clamp(32.0, 220.0);

// Physics scaling
speed = (w * 0.6).clamp(120.0, 900.0);
gravity = (h * 1.2).clamp(400.0, 2200.0);
jumpImpulse = (h * 0.45).clamp(200.0, 1200.0);
knockbackForce = (w * 0.12).clamp(50.0, 400.0);

// Spawn position: bottom-left relative to screen
x = (w * 0.08).clamp(0.0, mapWidth - width);
y = mapHeight - height - (h * 0.02);

_updatePlayerBounds();
_clampToMapBounds();

}

/// Main update per frame
void update(double deltaTime) {
_handleInput();
_applyPhysics(deltaTime);
_updateAnimations(deltaTime);
_updateCooldowns(deltaTime);
_updatePlayerBounds();
_clampToMapBounds();
}

void _handleInput() {
velocityX = 0;
velocityY = 0;
isMoving = false;

// Horizontal movement
if (pressedKeys.contains(LogicalKeyboardKey.keyA) ||
    pressedKeys.contains(LogicalKeyboardKey.arrowLeft)) {
  velocityX = -speed;
  isFacingRight = false;
  isMoving = true;
}
if (pressedKeys.contains(LogicalKeyboardKey.keyD) ||
    pressedKeys.contains(LogicalKeyboardKey.arrowRight)) {
  velocityX = speed;
  isFacingRight = true;
  isMoving = true;
}

// Vertical movement
if (pressedKeys.contains(LogicalKeyboardKey.keyW) ||
    pressedKeys.contains(LogicalKeyboardKey.arrowUp)) {
  velocityY = -speed;
  isMoving = true;
}
if (pressedKeys.contains(LogicalKeyboardKey.keyS) ||
    pressedKeys.contains(LogicalKeyboardKey.arrowDown)) {
  velocityY = speed;
  isMoving = true;
}

// Attack
if (pressedKeys.contains(LogicalKeyboardKey.space)) {
  if (currentTargetEnemy != null && canAttack) {
    _interactWithNearbyEnemy();
  }
}

}

void _applyPhysics(double deltaTime) {
x += velocityX * deltaTime;
y += velocityY * deltaTime;
velocityY += gravity * deltaTime;

// Ground collision relative to map height
double groundY = mapHeight - height - (screenHeight * 0.02);
if (y >= groundY) {
  y = groundY;
  velocityY = 0;
  isOnGround = true;
} else {
  isOnGround = false;
}

}

void _updateAnimations(double deltaTime) {
animationTimer += deltaTime;
if (isMoving) {
currentAnimationState = 'run';
if (animationTimer >= 0.1) {
animationFrameIndex = (animationFrameIndex + 1) % 4;
animationTimer = 0;
}
} else {
if (currentAnimationState != 'hurt' && currentAnimationState != 'attack') {
currentAnimationState = 'idle';
animationFrameIndex = 0;
}
}

if (currentAnimationState == 'hurt' && animationTimer >= 0.3) {
  currentAnimationState = 'idle';
  animationTimer = 0;
}
if (currentAnimationState == 'attack' && animationTimer >= 0.2) {
  currentAnimationState = 'idle';
  animationTimer = 0;
}

}

void _updateCooldowns(double deltaTime) {
if (!canAttack) {
attackCooldown -= deltaTime;
if (attackCooldown <= 0) {
canAttack = true;
attackCooldown = 0;
}
}
if (isInBattle) {
battleCooldown -= deltaTime;
if (battleCooldown <= 0) {
isInBattle = false;
}
}
}

void startJump() {
if (isOnGround) {
velocityY = -jumpImpulse;
isOnGround = false;
currentAnimationState = 'run';
}
}

void _updatePlayerBounds() {
playerBounds = {'x': x, 'y': y, 'width': width, 'height': height};
}

void _clampToMapBounds() {
if (x < 0) x = 0;
if (x + width > mapWidth) x = mapWidth - width;
if (y < 0) y = 0;
if (y + height > mapHeight) y = mapHeight - height;
}

void findNearbyEnemies() {
final double proximityRange = screenWidth * 0.1;
currentTargetEnemy = null;
for (var enemy in nearbyEnemies) {
double enemyX = enemy['x'] ?? 0;
double enemyY = enemy['y'] ?? 0;
double distance = _calculateDistance(x, y, enemyX, enemyY);
if (distance < proximityRange) {
currentTargetEnemy = enemy;
break;
}
}
}

void _interactWithNearbyEnemy() {
if (currentTargetEnemy != null) {
isInBattle = true;
battleCooldown = 0.5;
}
}

void attackEnemy(Map<String, dynamic> enemy) {
currentAnimationState = 'attack';
canAttack = false;
attackCooldown = 0.5;

double enemyX = enemy['x'] ?? 0;
double enemyY = enemy['y'] ?? 0;
double distance = _calculateDistance(x, y, enemyX, enemyY);
if (distance > 0) {
  double knockbackX = (enemyX - x) / distance * knockbackForce;
  double knockbackY = (enemyY - y) / distance * knockbackForce;
  enemy['knockbackX'] = knockbackX;
  enemy['knockbackY'] = knockbackY;
}

}

void takeDamage(double damage) {
health -= damage;
currentAnimationState = 'hurt';
animationTimer = 0;
if (health < 0) health = 0;
if (health <= 0) _onDeath();
}

void heal(double amount) {
health = (health + amount).clamp(0, maxHealth);
}

void _onDeath() {
health = 0;
}

bool checkCollisionWith(Map<String, dynamic> enemy) {
double enemyX = enemy['x'] ?? 0;
double enemyY = enemy['y'] ?? 0;
double enemyWidth = enemy['width'] ?? width * 0.8;
double enemyHeight = enemy['height'] ?? height * 0.8;
return _rectsOverlap(x, y, width, height, enemyX, enemyY, enemyWidth, enemyHeight);
}

void registerNearbyEnemy(Map<String, dynamic> enemy) {
if (!nearbyEnemies.any((e) => e['id'] == enemy['id'])) nearbyEnemies.add(enemy);
}

void removeNearbyEnemy(Map<String, dynamic> enemy) {
nearbyEnemies.removeWhere((e) => e['id'] == enemy['id']);
}

void addExperiencePoints(int amount) {
experiencePoints += amount;
while (experiencePoints >= 100) {
experiencePoints -= 100;
_levelUp();
}
}

void addCoins(int amount) => coins += amount;

void _levelUp() {
level++;
attackPower *= 1.2;
maxHealth *= 1.15;
health = maxHealth;
}

Map<String, dynamic> getSaveData() => {
'health': health,
'maxHealth': maxHealth,
'attackPower': attackPower,
'x': x,
'y': y,
'experiencePoints': experiencePoints,
'level': level,
'coins': coins,
'animationState': currentAnimationState,
};

void loadSaveData(Map<String, dynamic> data) {
health = (data['health'] as num?)?.toDouble() ?? 100;
maxHealth = (data['maxHealth'] as num?)?.toDouble() ?? 100;
attackPower = (data['attackPower'] as num?)?.toDouble() ?? 25;
x = (data['x'] as num?)?.toDouble() ?? screenWidth * 0.08;
y = (data['y'] as num?)?.toDouble() ?? screenHeight * 0.5;
experiencePoints = data['experiencePoints'] as int? ?? 0;
level = data['level'] as int? ?? 1;
coins = data['coins'] as int? ?? 0;
currentAnimationState = data['animationState'] as String? ?? 'idle';
}

void onKeyPressed(LogicalKeyboardKey key) => pressedKeys.add(key);
void onKeyReleased(LogicalKeyboardKey key) => pressedKeys.remove(key);

double getHealthPercentage() => health / maxHealth;

void resetForNewLevel() {
health = maxHealth;
velocityX = 0;
velocityY = 0;
isMoving = false;
canAttack = true;
currentAnimationState = 'idle';
nearbyEnemies.clear();
currentTargetEnemy = null;

// Reset spawn relative to screen
x = screenWidth * 0.08;
y = mapHeight - height - (screenHeight * 0.02);
_updatePlayerBounds();

}

double _calculateDistance(double x1, double y1, double x2, double y2) {
double dx = x2 - x1;
double dy = y2 - y1;
return sqrt(dx * dx + dy * dy);
}

bool _rectsOverlap(double x1, double y1, double w1, double h1,
double x2, double y2, double w2, double h2) =>
x1 < x2 + w2 && x1 + w1 > x2 && y1 < y2 + h2 && y1 + h1 > y2;
}
