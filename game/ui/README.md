# game/ui/

Written by the UI maker.

## Reference

- `hud.tscn` (`Scenes.HUD`): a `CanvasLayer` with script `hud.gd` (`class_name Hud`). Draws the tide bar (top, `shallow_water`), pellet dots (bottom left), species row (top right) and the results overlay. Every Control ignores the mouse.
- On entering the tree it loads each `.tres` in `Scenes.CREATURE_DIR` and `Scenes.RULES`; an empty folder or missing rules means no species row and `PoolRules.new()`, no error.
- `set_species(list: Array[CreatureData], rules: PoolRules) -> void`: sets species and rules by hand (tests, preview); counts reset to each `start_count`.
- `is_flashing(species: StringName) -> bool`, `overlay_visible()`, `overlay_title()`, `overlay_survivors()`, `overlay_again()`: read-only state for tests.
- `hud_view.gd` (`HudView`): the Control child that draws the bar, dots and species row.
- Events read: `run_started` (hides overlay, resets), `food_ready_changed`, `hunger_changed` (below `low_hunger_fraction` flashes the species icon), `creature_starved` (drops the creature from the flash set), `species_count_changed`, `tide_changed`, `run_ended` (overlay: "The tide returns" / "The pool went quiet", survivors, "Click to play again").
- `preview.tscn` and `preview_lost.tscn`: HUD over sample species, tide half full; the second shows the lost overlay.
