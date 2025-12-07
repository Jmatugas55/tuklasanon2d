# TUKLASANON Game Controls & Gameplay

## Game Controls
- **Arrow Keys** or **WASD**: Move the player character around the map
- **Mouse Click**: Interact with enemies and quizzes (when implemented)

## Screen Flow
1. **Main Menu**: Shows game title and two buttons
   - "Start Game (Level 1)" - Starts from level 1
   - "Level Select" - Choose a specific level

2. **Gameplay Screen**: Full game view with:
   - **Map Background**: Shows the level theme
   - **Player Character**: Blue sprite in the center-left area
   - **Enemies**: Red sprites scattered across the map
   - **Stats Display**: Health and XP in top-right
   - **Enemy Counter**: Shows defeated enemies progress
   - **Controls Info**: Shows available keyboard controls
   - **Back Button**: Return to menu (top-left)
   - **Next Button**: Advance to next level when complete (bottom-right)

## Level Progression
- **Level 1**: Java Variables - Learn about data types and variables
- **Level 2**: Java Operators - Master arithmetic and logical operators
- **Level 3**: Java Conditionals - Understand if/else statements
- **Level 4**: Java Loops - Learn about for and while loops
- **Level 5**: Java OOP - Explore object-oriented programming concepts

## How the Game Works

### Player Movement
- Use Arrow Keys or WASD to move your character
- The player stays within the level boundaries
- Health bar shown below player sprite

### Enemies
- Each level has multiple enemies with different colors
- Enemies patrol the map and can be defeated
- Each enemy has its own health bar
- When defeated, they disappear and give XP rewards

### Winning a Level
- Defeat all enemies in the level to complete it
- A green "Level Complete!" message will appear
- Click "Next" button to progress to the next level
- After Level 5, you return to the main menu

## Asset Support
The game currently displays:
- **Player sprite**: Uses animated GIFs from `assets/images/player/`
  - `player_idle.gif` - Standing still
  - `player_run.gif` - Moving
  - `attack.gif` - Attacking
  - `hurt.gif` - Taking damage

- **Map backgrounds**: Level-specific images from `assets/images/maps/`
  - `level1.jfif` - Variables level
  - `level2.jpg` - Operators level
  - `level3.jfif` - Conditionals level
  - `level4.jfif` - Loops level
  - `level5.avif` - OOP level

- **Enemy sprites**: Currently uses player sprites as fallback
  - When you provide actual enemy sprites, replace the paths in `gameplay_screen.dart`

## Customization Tips

### To Add Custom Enemy Sprites:
1. Add enemy sprite images to `assets/images/enemies/`
2. Update the `_EnemySprite` widget in `lib/screens/gameplay_screen.dart`
3. Replace the fallback path with your custom sprite path

### To Add Sound Effects:
1. Add audio files to `assets/audio/`
2. Import `package:flame_audio/flame_audio.dart`
3. Call `AudioPool()` to load and play sounds during battles

### To Add Particle Effects:
1. Consider using `flame_particles` package
2. Add visual feedback when enemies are defeated
3. Show damage numbers when attacking

## Troubleshooting

### Player not visible?
- Check that `assets/images/player/player_idle.gif` exists
- If not, a blue box with a person icon will display instead

### Map not showing?
- Verify the level map image path is correct in `assets/images/maps/`
- The game will show a placeholder if the file is missing

### Controls not working?
- Make sure the game window has focus (click on it)
- Try clicking the window if keyboard input isn't registering
- Keyboard input uses Flutter's raw keyboard events

## Next Steps for Development

1. **Implement Quiz Battles**: Wire the quiz system to trigger when player touches enemy
2. **Add Audio**: Implement background music and sound effects
3. **Improve Graphics**: Replace placeholder sprites with custom artwork
4. **Add Animations**: Implement sprite animations using AnimationController
5. **Save/Load Game**: Persist player progress and stats
6. **Add UI Polish**: Transitions, particle effects, and visual feedback

