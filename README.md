# Olhos d'Agua: Memorias

A 2D isometric narrative adventure RPG prototype for Godot 4.6. It is an
original game concept inspired by the emotional themes of Conceicao Evaristo's
"Olhos d'agua", without reproducing the story text.

The vertical slice follows Conceição, a young Black woman returning through memories
of childhood in rural Minas Gerais. The game centers slow exploration,
dialogue, symbolic weather, hunger, fragmented memory, motherhood, racism,
poverty, spirituality, and emotional resilience.

## Run

Open the repository in Godot and run `res://scenes/main/Main.tscn`.

The main menu and pause menu both expose `Save`, `Load`, and `Reset GameState`.
Keyboard controls are added at runtime:

- Move: `WASD` or arrow keys
- Interact: on-screen `Interagir` button, with `Space` or `Enter` as keyboard fallback
- Pause: `Esc`

Mobile play uses the circular joystick at the lower-left of the screen.

## Project Shape

- `scenes/main`: game entry point
- `scenes/ui`: main menu, pause menu, dialogue, HUD, rain, transition, joystick
- `scenes/world`: reusable chapter/map, NPC, object, and memory fragment prefabs
- `scenes/characters`: player prefab
- `scripts/autoload`: persistent `GameState`
- `scripts/systems`: JSON dialogue and quest systems
- `scripts/world`: isometric tilemap renderer and environmental interactions
- `data`: chapters, maps, characters, dialogue, quests, inventory items
- `docs`: narrative and architecture notes for expanding the prototype

## Vertical Slice

The first playable chapter is `Rain in the Fragile House`. Conceição explores a poor
wooden house and its rainy yard, speaks with her mother and sisters, collects
memory fragments, and interacts with empty pans, improvised toys, clouds, and a
river transition. Later chapters are generated as data and maps, ready to be
expanded into full scenes.
