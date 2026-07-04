package rpg

import rl "vendor:raylib"

camera: rl.Camera2D
entities: [dynamic]Entity

active_entities: [dynamic]^Entity
//turn: int
turn: ^Entity
turn_index := 0
dt: f32

PLAYER_TURN :: 0
ENEMY_TURN :: 1

MAP_WIDTH :: 10
MAP_HEIGHT :: 10
MAP_SIZE :: MAP_WIDTH * MAP_HEIGHT
CELL_SIZE :: 16
CANVAS_SIZE :: MAP_WIDTH * CELL_SIZE
MAP_OFFSET :: 20

player_texture : rl.Texture2D
enemy_texture: rl.Texture2D
hill_texture: rl.Texture2D
dead_texture : rl.Texture2D

tile_texture: rl.Texture2D
button_texture: rl.Texture2D

player: Entity

HOVERED_COLOR := rl.Color{100, 255, 255, 100}
ATTACK_RANGE_COLOR := rl.Color{100, 100, 255, 50}
SELECTED_ENTITY_COLOR := rl.Color{100, 100, 100, 50}
DEFAULT_FONT := rl.GetFontDefault()
