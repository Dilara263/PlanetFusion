# Planet Fusion

A casual physics puzzle game set in space, made with **Godot 4.5**. Drop planets into a container, merge identical planets into bigger ones, and try to create the **Sun** before the stack crosses the red line.

Team project for the *Digitale Spiele* course (Otto-von-Guericke-Universität Magdeburg / Turkish-German University).

| Main menu | Combo | Hard mode: hazard zone | Hard mode: meteor | Game over |
|:---:|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/main-menu.png" width="160"> | <img src="docs/screenshots/combo.png" width="160"> | <img src="docs/screenshots/hard-mode-hazard.png" width="160"> | <img src="docs/screenshots/hard-mode-meteor.png" width="160"> | <img src="docs/screenshots/game-over.png" width="160"> |

## How to play

- Move the mouse to position the current planet, and **left-click** to drop it.
- When two planets of the same type touch, they **fuse** into the next, bigger planet:

  **Mercury → Mars → Venus → Earth → Neptune → Jupiter → Saturn → Sun**

- Each fusion gives points. Several fusions from a single drop build a **combo** and multiply the points.
- **You win** when you create the Sun.
- **You lose** when the planets stack above the red line at the top.

The upcoming planet is shown in the *Next* preview, and the best score is saved between sessions.

## Game modes

| Mode | Description |
|---|---|
| **Easy** | No obstacles. Learn the controls and the fusion mechanic, and chase a high score. |
| **Hard** | Every 20 s a red hazard zone appears at a random position. If a falling planet hits it, a meteor obstacle spawns that blocks and deflects planets for 10 s. Unused hazard zones fade out after 10 s. |

## Implementation highlights

- **Physics-based fusion.** Planets are `RigidBody2D`s with contact monitoring. When two bodies of the same level collide, only the one with the higher instance ID handles the merge, so a collision never produces two new planets. The new planet is spawned with `call_deferred` at the midpoint, outside the physics step.
- **Size-dependent physics.** Each level has its own collision radius and mass (`1 + 0.8 × level`), plus low friction and some bounce, so big planets push small ones around. Continuous collision detection prevents fast planets from passing through others.
- **Scoring and combos.** Base points grow with the planet created (5 → 120). The combo multiplier increases with every fusion in a chain and resets on the next drop. Combos of 2+ are shown with an animated "COMBO X…" label.
- **Fair game-over check.** Only planets that are resting (low vertical velocity) count when touching the red line, so a planet that is still falling through it doesn't end the game. If a resting planet stays there for 1.5 s, the game ends, and the line flashes as a warning during this time.
- **Weighted spawning.** New planets are Mercury (45 %), Mars (45 %) or Venus (10 %), which keeps the board manageable.
- **Feedback.** Particle effects in the colour of the new planet and a merge sound on every fusion.
- **State and persistence.** A `DifficultyManager` autoload passes the selected mode from the menu to the game scene, and the high score is stored in `user://highscore.save`. Pause, restart and main-menu flows use `get_tree().paused`.

## Project structure

| File | Purpose |
|---|---|
| `main_menu.tscn` / `main_menu.gd` | Start screen, mode selection, high score |
| `GameScene.tscn` / `game_scene.gd` | Game loop: spawning, input, scoring, combos, game over / win, pause |
| `planet.tscn` / `planet.gd` | Planet body: level, size, texture, collision and fusion |
| `penalty_bubble.tscn` / `.gd` | Hard mode hazard zone |
| `meteor.tscn` | Temporary obstacle |
| `difficulty_manager.gd` | Autoload storing the selected mode |
| `fusion_particles.tscn` / `.gd` | Fusion particle effect |

## Running the game

1. Install [Godot 4.5](https://godotengine.org/download) (standard version).
2. Clone the repository:
   ```bash
   git clone https://github.com/Dilara263/planet-fusion.git
   ```
3. In Godot, choose **Import**, select `project.godot`, then press **F5** to run.

## Team

| Member | Contribution |
|---|---|
| **Dilara Dereli** | Game modes (Easy / Hard), obstacles and balancing, testing and bug fixing |
| **Mukaddes İlsu Yüksel** | Core gameplay and game logic: controls, fusion, scoring, technical implementation in Godot |
| **Suden Ocak** | UI and visual design (menus, HUD, game screen), game design document, presentation |

## Ideas for the future

More planet types, new game modes, time-based challenges and a mobile version.
