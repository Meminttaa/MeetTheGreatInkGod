// ============================================================================
// obj_gawain :: Step
// ============================================================================
scr_music_step();

// --- Пауза ---
if (!variable_global_exists("paused")) global.paused = false;
if (global.paused) exit;

// ============================================================================
// РАННЯЯ АВТОИНИЦИАЛИЗАЦИЯ
// ============================================================================
if (!variable_instance_exists(id, "minimap_visible"))    minimap_visible    = true;
if (!variable_instance_exists(id, "inventory_open"))     inventory_open     = false;
if (!variable_instance_exists(id, "is_dead"))            is_dead            = false;
if (!variable_instance_exists(id, "ground_info_t"))      ground_info_t      = 0;
if (!variable_instance_exists(id, "ground_info_data"))   ground_info_data   = undefined;
if (!variable_instance_exists(id, "ground_info_source")) ground_info_source = noone;
if (!variable_instance_exists(id, "dev_panel_open")) {
    dev_panel_open   = false;
    dev_unlocked     = false;
    debug_god        = false;
    debug_ui_hovered = false;
    debug_spawn_hp   = 30;
}
if (!variable_instance_exists(id, "vx")) { vx = 0; vy = 0; }
if (!variable_instance_exists(id, "attack_cooldown")) attack_cooldown = 0;
if (!variable_instance_exists(id, "cam_zoom_cur")) {
    cam_zoom_cur      = 1.0;
    cam_zoom_target   = 1.0;
    cam_zoom_out_mult = 1.35;
    var _cam0 = view_camera[0];
    if (view_enabled && _cam0 != -1) {
        cam_base_w = camera_get_view_width(_cam0);
        cam_base_h = camera_get_view_height(_cam0);
    } else {
        cam_base_w = display_get_gui_width();
        cam_base_h = display_get_gui_height();
    }
}

// ============================================================================
// ВВОД ИМЕНИ ПРИ СТАРТЕ
// ============================================================================
scr_player_name_init();

if (!variable_global_exists("tutorial")
    || is_undefined(global.tutorial)
    || global.tutorial == noone
    || !is_struct(global.tutorial)
    || !variable_struct_exists(global.tutorial, "active")
    || !variable_struct_exists(global.tutorial, "step")) {
    scr_tutorial_init();
}

var _name_input_active = variable_global_exists("name_input")
    && variable_struct_exists(global.name_input, "active")
    && global.name_input.active;

if (string_length(global.player_name) == 0) {
    if (!variable_global_exists("name_input") || !global.name_input.active) {
        scr_name_input_open();
    }

    var _name_confirmed = scr_name_input_step();

    if (_name_confirmed) {
        if (global.tutorial.step == 0) {
            global.tutorial.step          = 1;
            global.tutorial.active        = true;
            global.tutorial.walk_distance = 0;
            global.tutorial.popup_alpha   = 0;
            global.tutorial.popup_text    = "W A S D - ходьба";
            global.tutorial.popup_icon    = 0;
            global.tutorial.lock_attack   = true;
            global.tutorial.lock_pickup   = true;
        }
    } else {
        vx = 0;
        vy = 0;
        is_attacking = false;
        sprite_index = spr_gawain_idle;
        image_speed = 1;
        image_xscale = facing;
        exit;
    }
}

_name_input_active = variable_global_exists("name_input")
    && variable_struct_exists(global.name_input, "active")
    && global.name_input.active;

// ============================================================================
// МЕНЮ ПОВЫШЕНИЯ УРОВНЯ
// ============================================================================
if (!variable_global_exists("level_up")) scr_level_up_init();
if (global.level_up.active) {
    scr_level_up_step();
    vx = 0;
    vy = 0;
    is_attacking = false;
    exit;
}

// ============================================================================
// ДИАЛОГ С NPC: тик пузыря + активный диалог + старт по E
// ============================================================================
scr_dialogue_bubble_step();

// Активный диалог — E продвигает реплики, но игру/движение НЕ блокируем
if (variable_global_exists("dialogue") && is_struct(global.dialogue) && global.dialogue.active) {
    var _npc = global.dialogue.active_npc;
    if (instance_exists(_npc)) {
        scr_dialogue_sequence_step();
    } else {
        scr_dialogue_sequence_close();
    }
}

// Старт диалога с ближайшим NPC по E (только если не открыт инвентарь/имя/смерть)
if (!global.dialogue.active
    && !inventory_open
    && !_name_input_active
    && !is_dead
    && keyboard_check_pressed(ord("E"))) {

    var _best = noone;
    var _best_d = 48;
    with (obj_npc_base) {
        if (!is_dead && !dialog_active) {
            var _d = point_distance(x, y, obj_gawain.x, obj_gawain.y);
            if (_d < _best_d) {
                _best_d = _d;
                _best = id;
            }
        }
    }

    if (_best != noone) {
        var _lines = [];
        if (is_struct(_best.dialog_data) && variable_struct_exists(_best.dialog_data, "lines")) {
            _lines = _best.dialog_data.lines;
        }
        if (array_length(_lines) > 0) {
            _best.dialog_active = true;
            _best.dialog_index  = 0;
            _best.dialog_lines  = _lines;
            scr_dialogue_sequence_start(_best, _lines);
        } else {
            scr_dialogue_say(_best, "Приветствую, странник.", 180);
        }
    }
}

// ============================================================================
// МИНИ-КАРТА
// ============================================================================
if (!variable_instance_exists(id, "minimap_visible"))    minimap_visible    = true;
if (!variable_instance_exists(id, "minimap_slide"))      minimap_slide      = 1;
if (!variable_instance_exists(id, "minimap_fullscreen")) minimap_fullscreen = false;
if (!variable_instance_exists(id, "minimap_full_t"))     minimap_full_t     = 0;

var _mm_active = !inventory_open && !_name_input_active && !is_dead;
var _show_map  = variable_global_exists("settings") ? global.settings.show_minimap : true;

if (_mm_active && _show_map) {
    if (keyboard_check_pressed(ord("M"))) {
        minimap_visible = !minimap_visible;
    }
    if (keyboard_check_pressed(ord("C")) && minimap_visible) {
        minimap_fullscreen = !minimap_fullscreen;
        if (audio_exists(snd_paper)) scr_play_sfx(snd_paper, 1, 1);
    }
}

if (inventory_open || _name_input_active || is_dead) {
    minimap_fullscreen = false;
}

var _mm_target = (minimap_visible && !inventory_open && !_name_input_active && !is_dead) ? 1 : 0;
minimap_slide = lerp(minimap_slide, _mm_target, 0.14);
if (minimap_slide < 0.004) minimap_slide = 0;
if (minimap_slide > 0.996) minimap_slide = 1;

var _full_target = minimap_fullscreen ? 1 : 0;
minimap_full_t = lerp(minimap_full_t, _full_target, 0.16);
if (abs(minimap_full_t - _full_target) < 0.01) minimap_full_t = _full_target;

if (attack_cooldown > 0) attack_cooldown--;

// --- Dev Mode ---
scr_debug_step();

// ============================================================================
// СМЕРТЬ
// ============================================================================
if (is_dead) {
    vx = 0;
    vy = 0;

    if (sprite_index != spr_gawain_defeat) {
        sprite_index = spr_gawain_defeat;
        image_index  = 0;
        image_speed  = 1;
    }

    if (image_index >= sprite_get_number(sprite_index) - 1) {
        image_speed = 0;
        image_index = sprite_get_number(sprite_index) - 1;

        if (!death_screen_shown) {
            death_screen_shown = true;
            scr_death_screen_open();
        }
    }

    if (variable_global_exists("death_screen") && global.death_screen.active) {
        var _choice = scr_death_screen_step();

        if (_choice == 1) {
            scr_death_screen_close();
            is_dead = false;
            death_screen_shown = false;
            x = spawn_x;
            y = spawn_y;
            vx = 0;
            vy = 0;
            hp = max_hp;
            is_respawning = true;
            respawn_timer = 0;
            image_alpha = 0;
            sprite_index = spr_gawain_idle;
            image_index = 0;
            image_speed = 1;
            facing = 1;
            exit;
        } else if (_choice == 2) {
            scr_death_screen_close();
            death_screen_shown = false;
            room_goto(rm_main_menu);
            exit;
        }
    }
    exit;
}

// ============================================================================
// МЕРЦАЮЩЕЕ ПОЯВЛЕНИЕ ПОСЛЕ ВОЗРОЖДЕНИЯ
// ============================================================================
if (is_respawning) {
    vx = 0;
    vy = 0;
    var _respawn_duration = 90;
    respawn_timer++;
    var _t = clamp(respawn_timer / _respawn_duration, 0, 1);
    var _flicker = 0.5 + 0.5 * sin(respawn_timer * 0.9);
    image_alpha = _t * (0.4 + 0.6 * _flicker);
    sprite_index = spr_gawain_idle;
    image_speed = 1;
    image_xscale = facing;
    invincibility_timer = max(invincibility_timer, 30);
    if (respawn_timer >= _respawn_duration) {
        is_respawning = false;
        respawn_timer = 0;
        image_alpha = 1;
        invincibility_timer = 60;
    }
    exit;
}

// ============================================================================
// ПОЛУЧЕНИЕ УРОНА
// ============================================================================
if (is_hurt) {
    vx = 0;
    vy = 0;
    hurt_timer--;
    sprite_index = spr_gawain_hurt;
    image_speed = 1;
    image_xscale = facing;
    if (hurt_timer <= 0) is_hurt = false;
    exit;
}

// ============================================================================
// НЕУЯЗВИМОСТЬ
// ============================================================================
if (invincibility_timer > 0) {
    invincibility_timer--;
    image_alpha = (invincibility_timer mod 10 < 5) ? 0.5 : 1;
} else {
    image_alpha = 1;
}

// ============================================================================
// ПРОВЕРКА HP
// ============================================================================
if (hp <= 0 && !is_dead) {
    is_dead = true;
    is_attacking = false;
    vx = 0;
    vy = 0;
    sprite_index = spr_gawain_defeat;
    image_index  = 0;
    image_speed  = 1;
    exit;
}

// ============================================================================
// АТАКА (ЛКМ)
// ============================================================================
if (is_attacking
    && sprite_index != attack_sprites[0]
    && sprite_index != attack_sprites[1]
    && sprite_index != attack_sprites[2]) {
    is_attacking = false;
}

var _can_attack = !inventory_open
              && !debug_ui_hovered
              && !scr_any_ground_item_hovered()
              && !is_attacking
              && attack_cooldown <= 0
              && !global.tutorial.lock_attack;

if (_can_attack
    && mouse_check_button_pressed(mb_left)
    && !(minimap_visible && scr_minimap_point_in_panel(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0)))) {

    is_attacking = true;
    attack_cooldown = 12;

    var _atk = irandom(array_length(attack_sprites) - 1);
    sprite_index = attack_sprites[_atk];
    image_index  = 0;
    image_speed  = 0.65;
    image_xscale = facing;
    ds_list_clear(hit_by_attack);

    scr_play_sfx(sfx_hit[_atk], 1, 1);
    scr_tutorial_notify_attack();
}

if (is_attacking) {
    vx = lerp(vx, 0, 0.25);
    vy = lerp(vy, 0, 0.25);
    if (abs(vx) < 0.03) vx = 0;
    if (abs(vy) < 0.03) vy = 0;

    if (image_index >= 2 && image_index <= 4) {
        var _x1 = x;
        var _y1 = y - 16;
        var _x2 = x + (30 * facing);
        var _y2 = y + 16;

        var _hit_list = ds_list_create();
        collision_rectangle_list(_x1, _y1, _x2, _y2, all, false, true, _hit_list, false);

        for (var i = 0; i < ds_list_size(_hit_list); i++) {
            var _target = _hit_list[| i];
            if (_target == id) continue;

            if (_target.object_index == obj_demon
             || _target.object_index == obj_thief) {
                if (ds_list_find_index(hit_by_attack, _target) == -1) {
                    ds_list_add(hit_by_attack, _target);
                    _target.hp -= damage;
                    _target.hp_bar_timer = 60;
                    scr_spawn_damage_number(
                        _target.x,
                        _target.y - ((_target.object_index == obj_demon) ? 20 : 16),
                        damage,
                        false
                    );
                }
            }
        }
        ds_list_destroy(_hit_list);
    }

    if (image_index >= sprite_get_number(sprite_index) - 1) {
        is_attacking = false;
        if (attack_cooldown < 5) attack_cooldown = 5;
    }
}
// ============================================================================
// ПЛАВНОЕ ДВИЖЕНИЕ (WASD)
// ============================================================================
else {
    var _hor = keyboard_check(ord("D")) - keyboard_check(ord("A"));
    var _ver = keyboard_check(ord("S")) - keyboard_check(ord("W"));

    if (inventory_open) {
        _hor = 0;
        _ver = 0;
    }

    if (_hor > 0) facing = 1;
    if (_hor < 0) facing = -1;

    if (_hor != 0 && _ver != 0) {
        _hor *= 0.70710678;
        _ver *= 0.70710678;
    }

    var _target_vx = _hor * move_speed;
    var _target_vy = _ver * move_speed;

    var _accel_k = 0.24;
    var _decel_k = 0.34;

    vx = lerp(vx, _target_vx, (_hor != 0) ? _accel_k : _decel_k);
    vy = lerp(vy, _target_vy, (_ver != 0) ? _accel_k : _decel_k);

    if (abs(vx) < 0.03 && _hor == 0) vx = 0;
    if (abs(vy) < 0.03 && _ver == 0) vy = 0;

    // --- Движение по X ---
    if (vx != 0) {
        var _can_x = true;
        if (array_length(collision_layers) > 0 && place_meeting(x + vx, y, collision_layers)) _can_x = false;
        if (_can_x && instance_place(x + vx, y, obj_barrel)   != noone) _can_x = false;
        if (_can_x && instance_place(x + vx, y, obj_chest)    != noone) _can_x = false;
        if (_can_x && instance_place(x + vx, y, obj_npc_base) != noone) _can_x = false;

        if (_can_x) {
            x += vx;
        } else {
            var _in_wall = (array_length(collision_layers) > 0 && place_meeting(x, y, collision_layers));
            if (_in_wall) {
                x += vx;
            } else {
                var _guard = 0;
                while (_guard < 100) {
                    var _step_ok = true;
                    if (array_length(collision_layers) > 0 && place_meeting(x + sign(vx), y, collision_layers)) _step_ok = false;
                    if (_step_ok && instance_place(x + sign(vx), y, obj_barrel)   != noone) _step_ok = false;
                    if (_step_ok && instance_place(x + sign(vx), y, obj_chest)    != noone) _step_ok = false;
                    if (_step_ok && instance_place(x + sign(vx), y, obj_npc_base) != noone) _step_ok = false;
                    if (!_step_ok) break;

                    x += sign(vx);
                    _guard++;
                }
                vx = 0;
            }
        }
    }

    // --- Движение по Y ---
    if (vy != 0) {
        var _can_y = true;
        if (array_length(collision_layers) > 0 && place_meeting(x, y + vy, collision_layers)) _can_y = false;
        if (_can_y && instance_place(x, y + vy, obj_barrel)   != noone) _can_y = false;
        if (_can_y && instance_place(x, y + vy, obj_chest)    != noone) _can_y = false;
        if (_can_y && instance_place(x, y + vy, obj_npc_base) != noone) _can_y = false;

        if (_can_y) {
            y += vy;
        } else {
            var _in_wall_y = (array_length(collision_layers) > 0 && place_meeting(x, y, collision_layers));
            if (_in_wall_y) {
                y += vy;
            } else {
                var _guard = 0;
                while (_guard < 100) {
                    var _step_ok_y = true;
                    if (array_length(collision_layers) > 0 && place_meeting(x, y + sign(vy), collision_layers)) _step_ok_y = false;
                    if (_step_ok_y && instance_place(x, y + sign(vy), obj_barrel)   != noone) _step_ok_y = false;
                    if (_step_ok_y && instance_place(x, y + sign(vy), obj_chest)    != noone) _step_ok_y = false;
                    if (_step_ok_y && instance_place(x, y + sign(vy), obj_npc_base) != noone) _step_ok_y = false;
                    if (!_step_ok_y) break;

                    y += sign(vy);
                    _guard++;
                }
                vy = 0;
            }
        }
    }

    var _is_moving = (abs(vx) > 0.06 || abs(vy) > 0.06);

    if (_is_moving) {
        sprite_index = spr_gawain_walk;
        image_xscale = facing;
        image_speed = 1;
    } else {
        sprite_index = spr_gawain_idle;
        image_xscale = facing;
        image_speed = 1;
    }
}

// ============================================================================
// ИНВЕНТАРЬ
// ============================================================================
if (!variable_instance_exists(id, "inv_tab")) inv_tab = 0;

if (!variable_instance_exists(id, "equipped_weapon") || equipped_weapon == noone) equipped_weapon = undefined;
if (!variable_instance_exists(id, "equipped_magic")  || equipped_magic  == noone) equipped_magic  = undefined;
if (!variable_instance_exists(id, "equipped_food")   || equipped_food   == noone) equipped_food   = undefined;
if (!variable_instance_exists(id, "drag_item")       || drag_item       == noone) drag_item       = undefined;

if (!variable_instance_exists(id, "magic_cooldown")) magic_cooldown = 0;
if (!variable_instance_exists(id, "drag_source"))    drag_source = "";
if (!variable_instance_exists(id, "drag_inv_index")) drag_inv_index = -1;

scr_inv_portrait_step();

if (keyboard_check_pressed(ord("I"))) {
    inventory_open = !inventory_open;
    if (!inventory_open) {
        drag_active = false;
        drag_source = "";
        drag_inv_index = -1;
        drag_item = undefined;
    } else {
        scr_tutorial_notify_inventory_opened();
    }
}

var _esc_handled = false;

if (inventory_open && keyboard_check_pressed(vk_escape)) {
    inventory_open = false;
    drag_active = false;
    drag_source = "";
    drag_inv_index = -1;
    drag_item = undefined;
    _esc_handled = true;
}

if (inventory_open) {
    scr_inv_handle_step();
} else {
    scr_inv_gameplay_step();
}

// ============================================================================
// МЕНЮ ПАУЗЫ ПО ESC
// ============================================================================
var _pause_asset = asset_get_index("obj_pause_menu");

if (keyboard_check_pressed(vk_escape)
    && !_esc_handled
    && !inventory_open
    && !is_dead
    && !_name_input_active
    && _pause_asset != -1
    && !instance_exists(_pause_asset)) {

    var _loot_open = false;
    with (obj_barrel) {
        if (variable_instance_exists(id, "gui_open") && gui_open) _loot_open = true;
    }
    with (obj_chest) {
        if (variable_instance_exists(id, "gui_open") && gui_open) _loot_open = true;
    }

    if (_loot_open) {
        with (obj_barrel) { if (variable_instance_exists(id, "gui_open")) gui_open = false; }
        with (obj_chest)  { if (variable_instance_exists(id, "gui_open")) gui_open = false; }
    } else {
        instance_create_depth(0, 0, -9999, _pause_asset);
    }
}

scr_buff_step();
scr_buff_apply_to_player();

// ============================================================================
// ЭФФЕКТЫ И ЦИФРЫ УРОНА
// ============================================================================
scr_ink_fx_update();
scr_damage_numbers_update();

// ============================================================================
// ПОДСКАЗКА ПРЕДМЕТА НА ЗЕМЛЕ
// ============================================================================
var _hi = noone;
with (obj_item) {
    if (hovered && drop_landed) {
        _hi = id;
    }
}

if (_hi != noone) {
    if (ground_info_source != _hi) {
        ground_info_source = _hi;
        ground_info_data = {
            name:     _hi.item_name,
            desc:     _hi.item_description,
            effect:   _hi.effect_text,
            stats:    {
                hp:     _hi.stats.hp,
                damage: _hi.stats.damage,
                speed:  _hi.stats.speed
            },
            price:    _hi.price,
            edible:   _hi.edible,
            quantity: _hi.quantity
        };
    }
} else {
    ground_info_source = noone;
}

if (!inventory_open && _hi != noone) {
    ground_info_t = lerp(ground_info_t, 1, 0.16);
} else {
    ground_info_t = lerp(ground_info_t, 0, 0.18);
    if (ground_info_t < 0.01) ground_info_t = 0;
}

// ============================================================================
// ТУТОРИАЛ
// ============================================================================
if (variable_global_exists("tutorial")
    && !is_undefined(global.tutorial)
    && global.tutorial != noone
    && is_struct(global.tutorial)) {
    scr_tutorial_step(id);
}