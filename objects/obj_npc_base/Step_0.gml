/// @description Конечный автомат NPC + диалог/найм/фолловер/торговля/случайные фразы
if (!variable_global_exists("paused")) global.paused = false;
if (global.paused) exit;

// Локальная проверка занятости (не блокирует себя)
var _npc_blocked = function(_nx, _ny) {
    if (array_length(collision_layers) > 0) {
        if (place_meeting(_nx, _ny, collision_layers)) return true;
    }
    if (instance_place(_nx, _ny, obj_barrel) != noone) return true;
    if (instance_place(_nx, _ny, obj_chest)  != noone) return true;
    var _other = instance_place(_nx, _ny, obj_npc_base);
    if (_other != noone && _other != id) return true;
    return false;
};

// --- Таймеры ---
if (invincible_t > 0) invincible_t--;
if (attack_cooldown > 0) attack_cooldown--;
if (hurt_timer > 0) {
    hurt_timer--;
    if (hurt_timer <= 0) {
        is_hurt = false;
        state = NPC_STATE.IDLE;
        state_timer = irandom_range(20, 60);
    }
}
if (decline_timer > 0) {
    decline_timer--;
    if (decline_timer <= 0) {
        instance_destroy();
        exit;
    }
}

// --- Смерть (растворение) ---
if (is_dead) {
    dead_timer--;
    if (sprite_index != spr_dead) sprite_index = spr_dead;
    image_speed = 0;
    if (dead_timer <= corpse_time - 60) {
        dissolve_t = clamp(1 - (dead_timer - 0) / 60, 0, 1);
        image_alpha = dissolve_t;
    }
    if (dead_timer <= 0) {
        if (npc_data.is_unique
            && variable_global_exists("npc_alive_unique")
            && variable_struct_exists(global.npc_alive_unique, npc_type)
            && global.npc_alive_unique[$ npc_type] == id) {
            variable_struct_remove(global.npc_alive_unique, npc_type);
        }
        instance_destroy();
    }
    exit;
}

// --- Подсказка [E] ---
show_prompt = false;
if (instance_exists(obj_gawain)) {
    var _d = point_distance(x, y, obj_gawain.x, obj_gawain.y);
    if (_d < 48) show_prompt = true;
}

// --- Если активен диалог с этим NPC ---
if (dialog_active && instance_exists(obj_gawain)) {
    var _g = obj_gawain;
    var _dist_g = point_distance(x, y, _g.x, _g.y);

    if (_dist_g > 96) {
        dialog_active = false;
        if (global.dialogue.active_npc == id) scr_dialogue_sequence_close();
        dialog_index = 0;
    } else {
        if (keyboard_check_pressed(ord("E"))) {
            dialog_index++;
            if (dialog_index >= array_length(dialog_lines)) {
                dialog_active = false;
                if (global.dialogue.active_npc == id) scr_dialogue_sequence_close();

                // Folk: одноразовая еда
                if (is_struct(dialog_data) && variable_struct_exists(dialog_data, "food_once") && dialog_data.food_once && !food_given) {
                    food_given = true;
                    var _food_sprs = [spr_apple, spr_bread, spr_cheese, spr_cookie];
                    var _fs = _food_sprs[irandom(array_length(_food_sprs) - 1)];
                    var _tmp = instance_create_depth(_g.x, _g.y, _g.depth, obj_item);
                    _tmp.sprite_index = _fs;
                    scr_item_init(_tmp, _fs);
                    _tmp.quantity = 1;
                    scr_inventory_add(_tmp);
                    instance_destroy(_tmp);
                }

                // Наёмник: найм (проверка золота / бесплатно)
                if (is_mercenary && !is_follower && !hire_free) {
                    if (variable_instance_exists(_g, "gold") && _g.gold >= hire_cost) {
                        _g.gold -= hire_cost;
                        is_follower = true;
                        is_mercenary = false;
                    } else {
                        // Не хватает золота / отказался — через минуту исчезнет
                        // (можно поставить decline_timer = 3600; — опционально)
                    }
                } else if (is_mercenary && hire_free && !is_follower) {
                    is_follower = true;
                    is_mercenary = false;
                }

                // Торговец: открыть окно торговли
                if (is_merchant || is_suspicious) {
                    if (!instance_exists(obj_trade_ui)) {
                        scr_trade_open(id, is_suspicious);
                        instance_create_depth(0, 0, -9999, obj_trade_ui);
                    }
                }
            } else {
                scr_dialogue_say(id, dialog_lines[dialog_index], 600);
            }
        }
    }
    image_speed = 0;
    if (spr_idle != -1) sprite_index = spr_idle;
    image_xscale = facing * 1.5;
    image_yscale = 1.5;
    exit;
}

// --- Запуск диалога по E ---
if (instance_exists(obj_gawain) && show_prompt && !dialog_active && keyboard_check_pressed(ord("E"))) {
    var _lines = [];
    if (is_struct(dialog_data) && variable_struct_exists(dialog_data, "lines")) {
        _lines = dialog_data.lines;
    }
    if (array_length(_lines) > 0) {
        dialog_active = true;
        dialog_index  = 0;
        dialog_lines  = _lines;
        scr_dialogue_sequence_start(id, _lines);
        exit;
    } else {
        scr_dialogue_say(id, "Приветствую, странник.", 180);
    }
}

// --- Фолловер: следовать за игроком и атаковать врагов рядом ---
if (is_follower && instance_exists(obj_gawain)) {
    var _g = obj_gawain;
    var _dist_to_player = point_distance(x, y, _g.x, _g.y);

    // Бой: ищем демона рядом
    var _enemy = instance_nearest(x, y, obj_demon);
    if (_enemy != noone && point_distance(x, y, _enemy.x, _enemy.y) < 120) {
        var _d = point_distance(x, y, _enemy.x, _enemy.y);
        if (_d <= attack_range && attack_cooldown <= 0 && !is_attacking) {
            is_attacking = true;
            attack_cooldown = 45;
            var _dmg = attack_damage;
            if (variable_instance_exists(npc_data, "attack_damage")) {
                _dmg = npc_data.attack_damage;
            }
            _enemy.hp -= _dmg;
            _enemy.hp_bar_timer = 60;
            scr_spawn_damage_number(_enemy.x, _enemy.y - 20, _dmg, false);
        } else if (_d > attack_range) {
            var _dir = point_direction(x, y, _enemy.x, _enemy.y);
            var _vx = lengthdir_x(move_speed, _dir);
            var _vy = lengthdir_y(move_speed, _dir);
            if (!_npc_blocked(x + _vx, y)) x += _vx;
            if (!_npc_blocked(x, y + _vy)) y += _vy;
            facing = (_vx >= 0) ? 1 : -1;
            image_xscale = facing * 1.5;
            image_yscale = 1.5;
            sprite_index = spr_walk;
            image_speed = 1;
        }
        exit;
    }

    // Следовать за игроком (если далеко)
    if (_dist_to_player > 80) {
        var _dir = point_direction(x, y, _g.x, _g.y);
        var _vx = lengthdir_x(move_speed, _dir);
        var _vy = lengthdir_y(move_speed, _dir);
        if (!_npc_blocked(x + _vx, y)) x += _vx;
        if (!_npc_blocked(x, y + _vy)) y += _vy;
        facing = (_vx >= 0) ? 1 : -1;
        image_xscale = facing * 1.5;
        image_yscale = 1.5;
        sprite_index = spr_walk;
        image_speed = 1;
    } else {
        sprite_index = spr_idle;
        image_speed = 0;
    }
    exit;
}

// --- Королева/принцесса: искать короля или бегать вокруг игрока ---
if (seeks_king) {
    var _king = (variable_global_exists("npc_alive_unique") && variable_struct_exists(global.npc_alive_unique, "king"))
                ? global.npc_alive_unique[$ "king"] : noone;
    if (_king != noone && instance_exists(_king)) {
        var _dist_k = point_distance(x, y, _king.x, _king.y);
        if (_dist_k > 60) {
            var _dir = point_direction(x, y, _king.x, _king.y);
            var _vx = lengthdir_x(move_speed, _dir);
            var _vy = lengthdir_y(move_speed, _dir);
            if (!_npc_blocked(x + _vx, y)) x += _vx;
            if (!_npc_blocked(x, y + _vy)) y += _vy;
            facing = (_vx >= 0) ? 1 : -1;
            image_xscale = facing * 1.5;
            image_yscale = 1.5;
            sprite_index = spr_walk;
            image_speed = 1;
        } else {
            sprite_index = spr_idle;
            image_speed = 0;
        }
        exit;
    } else if (instance_exists(obj_gawain)) {
        var _g = obj_gawain;
        var _ang = current_time * 0.001 + id;
        var _tx = _g.x + lengthdir_x(70, _ang * 60);
        var _ty = _g.y + lengthdir_y(70, _ang * 60);
        var _dir = point_direction(x, y, _tx, _ty);
        var _vx = lengthdir_x(move_speed, _dir);
        var _vy = lengthdir_y(move_speed, _dir);
        if (!_npc_blocked(x + _vx, y)) x += _vx;
        if (!_npc_blocked(x, y + _vy)) y += _vy;
        facing = (_vx >= 0) ? 1 : -1;
        image_xscale = facing * 1.5;
        image_yscale = 1.5;
        sprite_index = spr_walk;
        image_speed = 1;
        exit;
    }
}

// --- Король: защищать семью ---
if (protect_king == false && can_fight && instance_exists(obj_gawain)) {
    var _enemy = instance_nearest(x, y, obj_demon);
    if (_enemy != noone && point_distance(x, y, _enemy.x, _enemy.y) < 160) {
        var _d = point_distance(x, y, _enemy.x, _enemy.y);
        if (_d <= attack_range && attack_cooldown <= 0) {
            attack_cooldown = 50;
            _enemy.hp -= attack_damage;
            _enemy.hp_bar_timer = 60;
            scr_spawn_damage_number(_enemy.x, _enemy.y - 20, attack_damage, false);
        } else if (_d > attack_range) {
            var _dir = point_direction(x, y, _enemy.x, _enemy.y);
            var _vx = lengthdir_x(move_speed, _dir);
            var _vy = lengthdir_y(move_speed, _dir);
            if (!_npc_blocked(x + _vx, y)) x += _vx;
            if (!_npc_blocked(x, y + _vy)) y += _vy;
            facing = (_vx >= 0) ? 1 : -1;
            image_xscale = facing * 1.5;
            image_yscale = 1.5;
            sprite_index = spr_walk;
            image_speed = 1;
        }
        exit;
    }
}

// --- Случайные фразы ---
if (random_phrase_cd > 0) random_phrase_cd--;
if (random_phrase_cd <= 0 && state == NPC_STATE.IDLE) {
    scr_dialogue_random_idle(id);
    random_phrase_cd = irandom_range(240, 600);
}

// --- Проверка опасности: демон рядом → FLEE (если не can_fight и can_flee) ---
if (!is_dead && can_flee && !can_fight && !is_follower) {
    var _near_demon = instance_nearest(x, y, obj_demon);
    if (_near_demon != noone && point_distance(x, y, _near_demon.x, _near_demon.y) < 140) {
        state = NPC_STATE.FLEE;
    }
}

// --- Автомат состояний (IDLE/WANDER/HURT/DEAD) ---
switch (state) {
    case NPC_STATE.IDLE:
        image_speed = 0;
        if (spr_idle != -1) sprite_index = spr_idle;
        image_xscale = facing * 1.5;
        image_yscale = 1.5;
        state_timer--;
        if (state_timer <= 0) {
            var _ang = random(360);
            var _rad = random(wander_radius);
            wander_tx = home_x + lengthdir_x(_rad, _ang);
            wander_ty = home_y + lengthdir_y(_rad, _ang);
            state = NPC_STATE.WANDER;
        }
        break;

    case NPC_STATE.WANDER:
        image_speed = 1;
        if (spr_walk != -1 && sprite_index != spr_walk) sprite_index = spr_walk;
        var _dist = point_distance(x, y, wander_tx, wander_ty);
        if (_dist < 4) {
            state = NPC_STATE.IDLE;
            state_timer = irandom_range(40, 120);
            image_speed = 0;
            break;
        }
        var _dir = point_direction(x, y, wander_tx, wander_ty);
        var _vx = lengthdir_x(move_speed, _dir);
        var _vy = lengthdir_y(move_speed, _dir);
        facing = (_vx >= 0) ? 1 : -1;
        image_xscale = facing * 1.5;
        image_yscale = 1.5;

        if (!_npc_blocked(x + _vx, y)) x += _vx;
        else { state = NPC_STATE.IDLE; state_timer = irandom_range(30, 90); }
        if (!_npc_blocked(x, y + _vy)) y += _vy;
        else { state = NPC_STATE.IDLE; state_timer = irandom_range(30, 90); }
        break;

    case NPC_STATE.FLEE:
        // Убегаем от ближайшего демона
        var _demon = instance_nearest(x, y, obj_demon);
        if (_demon != noone) {
            var _d = point_distance(x, y, _demon.x, _demon.y);
            if (_d < 160) {
                var _dir = point_direction(_demon.x, _demon.y, x, y); // от демона
                var _vx = lengthdir_x(move_speed * 1.2, _dir);
                var _vy = lengthdir_y(move_speed * 1.2, _dir);
                facing = (_vx >= 0) ? 1 : -1;
                image_xscale = facing * 1.5;
                image_yscale = 1.5;

                if (!_npc_blocked(x + _vx, y)) x += _vx;
                if (!_npc_blocked(x, y + _vy)) y += _vy;

                sprite_index = spr_walk;
                image_speed = 1;

                // Иногда выкрикиваем «Помогите!» (раз в ~2–3 сек)
                if (random_phrase_cd > 0) random_phrase_cd--;
                if (random_phrase_cd <= 0) {
                    scr_dialogue_random_chase(id);
                    random_phrase_cd = irandom_range(120, 240);
                }
            } else {
                state = NPC_STATE.IDLE;
                state_timer = irandom_range(30, 90);
            }
        } else {
            state = NPC_STATE.IDLE;
            state_timer = irandom_range(30, 90);
        }
        break;

    case NPC_STATE.HURT:
        image_speed = 0;
        if (sprite_index != spr_hurt) sprite_index = spr_hurt;
        image_xscale = facing * 1.5;
        image_yscale = 1.5;
        break;

    case NPC_STATE.DEAD:
        break;
}