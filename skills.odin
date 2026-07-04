package rpg

import rl "vendor:raylib"
import "core:fmt"
import "core:math"
import "core:math/linalg"
import "core:log"
import "core:time"
import "core:strings"

all_skills : map[cstring]Skill

Skill :: struct{
	name: cstring,
	button: UI_Button,
	damage: f32,
	type: Attack_Type,
	is_selected: bool, 
	range: [dynamic; MAP_WIDTH * MAP_HEIGHT]rl.Vector2,
	owner: ^Entity,
	start_pos: rl.Vector2,
}


Attack_Type :: enum{
	Melee, 
	Range,
}

create_skill :: proc(name: cstring, type: Attack_Type, damage: f32, pos: rl.Vector2, on_click : ButtonClickProc) {
	skill := Skill{
		name = name,
		type = type,
		damage = damage,
		is_selected = false
	}

	skill.button = ui_make_button(
		button_texture,
		pos,
		name,
		use_skill
	)

	skill.button.on_button_click = on_click
	all_skills[name] = skill
}


 
set_entity_skill :: proc(e: ^Entity, skill_name: cstring){
	skill_to_add := all_skills[skill_name]
	skill_to_add.owner = e

	append(&e.skill_list, skill_to_add)
}

use_skill :: proc(){
	mp := rl.GetScreenToWorld2D(rl.GetMousePosition(), camera)

	if rl.IsMouseButtonPressed(.LEFT){

		for &e in entities{
			if rl.CheckCollisionPointRec(mp, entity_rect(e)){
				do_damage(turn, &e)
				log.info("use skill")
				break
			}
		}
	}
}

update_skill_list :: proc(owner: ^Entity){
	mp := rl.GetScreenToWorld2D(rl.GetMousePosition(),camera)

	for &skill in owner.skill_list{
		if rl.CheckCollisionPointRec(mp, skill.button.size_rect){
			skill.button.hovered = true 
			if rl.IsMouseButtonPressed(.LEFT){
				owner.active_skill = &skill
				owner.attack_range_tiles, owner.attack_range_rect = set_range(owner.pos, owner.active_skill.type)

			}
		}
		else{
			skill.button.hovered = false
		}
	}

	if rl.IsMouseButtonPressed(.RIGHT){
		owner.active_skill = nil
		owner.entity_state = .Moving
	}
}

set_range :: proc(e: rl.Vector2, type: Attack_Type) -> ([dynamic; MAP_WIDTH * MAP_HEIGHT]rl.Vector2, rl.Rectangle) {
	skill_range_tiles: [dynamic; MAP_WIDTH * MAP_HEIGHT]rl.Vector2
	skill_rect: rl.Rectangle

	switch type{
		case .Melee:
		 	skill_range_tiles = get_surrounding_tiles(e)
		
		case .Range:
		//get tiles in rectangle
			width := CELL_SIZE * 7
			height := CELL_SIZE * 7
			start_x := e.x - (CELL_SIZE * 3)
			start_y := e.y - (CELL_SIZE * 3)

			skill_rect := rl.Rectangle{
				start_x, start_y, f32(width), f32(height)
			}

			for tile in map_grid{
				if rl.CheckCollisionRecs(tile.rect, skill_rect){
					pos := rl.Vector2{
						tile.rect.x,
						tile.rect.y,
					}
					append(&skill_range_tiles, pos)
				}
			}

			surrounding := get_surrounding_tiles(e)
			
			for tile, i in skill_range_tiles{
				for adjacent in surrounding{
					if adjacent == tile{
						unordered_remove(&skill_range_tiles, i)
					}
				}
			}

	}
	log.info(skill_rect)
	return skill_range_tiles, skill_rect
}