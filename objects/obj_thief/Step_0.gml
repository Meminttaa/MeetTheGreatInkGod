// ============================================================================
// obj_thief :: Step
// ============================================================================
if (!variable_global_exists("paused")) global.paused = false;
if (global.paused) exit;
if (!instance_exists(obj_gawain)) exit;

var _g = instance_find(obj_gawain, 0);

// --- Таймеры ---
if (hp_bar_timer > 0) hp_bar_timer--;
if (hp_bar_alpha < 1 && hp_bar_timer > 0) hp_bar_alpha = min(1, hp_bar_alpha + 0.15);
if (hp_bar_timer <= 0 && hp_bar_alpha > 0) hp_bar_alpha = max(0, hp_bar_alpha - 0.08);
if (attack_cooldown > 0) attack_cooldown--;
if (aggro_timer > 0) aggro_timer--;
if (sound_cooldown > 0) sound_cooldown--;

hp_display = lerp(hp_display, hp, 0.15);
if (abs(hp_display - hp) < 0.5) hp_display = hp;

// --- Смерть ---
if (is_dying) {
    dying_timer--;
    image_speed = 1;
    if (dying_timer <= 0) {
        if (stolen_total > 0) {
            var _refund = stolen_total * 2;
            if (variable_instance_exists(_g, "gold")) _g.gold += _refund;
            else _g.gold = _refund;
            scr_spawn_damage_number(_g.x, _g.y - 30, _refund, false);
        }

        if (asset_get_index("scr_gain_experience") != -1) {
            script_execute(asset_get_index("scr_gain_experience"), xp_reward);
        } else if (variable_instance_exists(_g, "experience")) {
            _g.experience += xp_reward;
        }

        scr_demon_death_fx(x, y);
        instance_destroy();
    }
    exit;
}

// --- Проверка hp ---
if (hp <= 0) {
    hp = 0;
    is_dying = true;
    dying_timer = 24;
    sprite_index = spr_thief_dead;
    image_speed = 1;
    image_index = 0;
    exit;
}

// --- Агр ---
var _dist_to_player = point_distance(x, y, _g.x, _g.y);
if (_dist_to_player < 220) {
    aggro = true;
    aggro_timer = 120;
}
if (aggro_timer > 0) aggro = true;
if (_dist_to_player > 380 && aggro_timer <= 0) aggro = false;

// --- Анимация атаки: доиграла — возврат в state 0 ---
if (state == 2) {
    if (sprite_index == spr_thief_attack && image_index >= sprite_get_number(spr_thief_attack) - 1) {
        image_speed = 0;
        image_index = sprite_get_number(spr_thief_attack) - 1;
        state = 0;
    }
}

// --- Атака / преследование / блуждание ---
if (state != 2) {
    if (aggro && _dist_to_player <= attack_range && attack_cooldown <= 0) {
        state = 2;
        attack_cooldown = 45;
        attack_timer = 0;

        var _inv = variable_instance_exists(_g, "invincibility_timer") ? _g.invincibility_timer : 0;
        var _dead = variable_instance_exists(_g, "is_dead") ? _g.is_dead : false;
        if (_inv <= 0 && !_dead) {
            var _steal = steal_base + (variable_instance_exists(_g, "level") ? _g.level * 2 : 0);
            var _gold = variable_instance_exists(_g, "gold") ? _g.gold : 0;
            var _actually_stolen = min(_gold, _steal);
            if (_actually_stolen > 0) {
                _g.gold -= _actually_stolen;
                stolen_total += _actually_stolen;
                scr_spawn_damage_number(_g.x, _g.y - 26, _actually_stolen, true);
            }
            if (_actually_stolen < _steal) {
                var _dmg_left = _steal - _actually_stolen;
                scr_player_take_damage(_dmg_left);
            }
        }

        sprite_index = spr_thief_attack;
        image_speed = 1;
        image_index = 0;
        image_xscale = facing * scale;
        image_yscale = scale;
    } else if (aggro) {
        state = 1;
        var _dir = point_direction(x, y, _g.x, _g.y);
        var _vx = lengthdir_x(move_speed, _dir);
        var _vy = lengthdir_y(move_speed, _dir);
        facing = (_vx >= 0) ? 1 : -1;
        image_xscale = facing * scale;
        image_yscale = scale;

        // --- X ---
        var _blocked_x = false;
        if (array_length(collision_layers) > 0 && place_meeting(x + _vx, y, collision_layers)) _blocked_x = true;
        if (instance_place(x + _vx, y, obj_barrel)   != noone) _blocked_x = true;
        if (instance_place(x + _vx, y, obj_chest)    != noone) _blocked_x = true;
        if (instance_place(x + _vx, y, obj_npc_base) != noone) _blocked_x = true;
        if (!_blocked_x) x += _vx;

        // --- Y ---
        var _blocked_y = false;
        if (array_length(collision_layers) > 0 && place_meeting(x, y + _vy, collision_layers)) _blocked_y = true;
        if (instance_place(x, y + _vy, obj_barrel)   != noone) _blocked_y = true;
        if (instance_place(x, y + _vy, obj_chest)    != noone) _blocked_y = true;
        if (instance_place(x, y + _vy, obj_npc_base) != noone) _blocked_y = true;
        if (!_blocked_y) y += _vy;

        sprite_index = spr_thief_walk;
        image_speed = 1;
    } else {
        state = 0;
        if (wander_wait > 0) {
            wander_wait--;
            sprite_index = spr_thief_idle;
            image_speed = 0.5;
            image_xscale = facing * scale;
            image_yscale = scale;
        } else {
            if (point_distance(x, y, wander_tx, wander_ty) < 6) {
                var _ang = random(360);
                var _rad = random(wander_radius);
                wander_tx = wander_home_x + lengthdir_x(_rad, _ang);
                wander_ty = wander_home_y + lengthdir_y(_rad, _ang);
                wander_wait = irandom_range(40, 160);
            } else {
                var _dir = point_direction(x, y, wander_tx, wander_ty);
                var _vx = lengthdir_x(move_speed * 0.7, _dir);
                var _vy = lengthdir_y(move_speed * 0.7, _dir);
                facing = (_vx >= 0) ? 1 : -1;
                image_xscale = facing * scale;
                image_yscale = scale;

                var _blocked_x = false;
                if (array_length(collision_layers) > 0 && place_meeting(x + _vx, y, collision_layers)) _blocked_x = true;
                if (instance_place(x + _vx, y, obj_barrel)   != noone) _blocked_x = true;
                if (instance_place(x + _vx, y, obj_chest)    != noone) _blocked_x = true;
                if (instance_place(x + _vx, y, obj_npc_base) != noone) _blocked_x = true;
                if (!_blocked_x) x += _vx;

                var _blocked_y = false;
                if (array_length(collision_layers) > 0 && place_meeting(x, y + _vy, collision_layers)) _blocked_y = true;
                if (instance_place(x, y + _vy, obj_barrel)   != noone) _blocked_y = true;
                if (instance_place(x, y + _vy, obj_chest)    != noone) _blocked_y = true;
                if (instance_place(x, y + _vy, obj_npc_base) != noone) _blocked_y = true;
                if (!_blocked_y) y += _vy;

                sprite_index = spr_thief_walk;
                image_speed = 1;
            }
        }
    }
}

depth = -bbox_bottom;