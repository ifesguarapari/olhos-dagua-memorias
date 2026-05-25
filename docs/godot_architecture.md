# Godot Architecture

## Scene Architecture

- `Main.tscn` owns the current chapter scene, UI layer, pause flow, and symbolic
  transitions.
- `MemoryChapter.tscn` loads JSON map files and renders the isometric tilemap,
  objects, NPCs, and memory fragments.
- `Player.tscn`, `NPC.tscn`, `Interactable.tscn`, and `MemoryFragment.tscn` are
  reusable prefabs configured from JSON.
- UI scenes are script-built for export stability and easy restyling.

## Data-Driven Systems

- `data/chapters.json`: chapter order, map file, palette, transition symbol, and
  emotional premise.
- `data/maps/*.json`: isometric tilemaps, spawn points, NPCs, objects, puzzles,
  and fragment placement.
- `data/dialogues.json`: node-based dialogue with choices and emotional effects.
- `data/quests.json`: modular quest definitions and objectives.
- `data/items.json`: inventory definitions and emotional meaning.
- `data/characters.json`: reusable NPC metadata and palette hints.

## Save Data

`GameState` saves to `user://savegame.json`:

- current chapter
- collected memory fragments
- inventory
- flags and emotional choices
- hunger, stamina, rain, and emotional state
- active and completed quest progress

## Expansion Notes

The scripted isometric tilemap renderer is intentionally simple. For production,
the JSON map format can be replaced by native Godot `TileMapLayer` resources
while keeping the same interaction, dialogue, quest, and GameState systems.

Art can move from script-drawn placeholders into imported PNG/WebP atlases
without changing the data contracts. Keep symbolic props as separate reusable
scenes so chapters can remix them in dream sequences.
