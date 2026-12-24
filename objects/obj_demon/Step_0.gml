// ============================================================================
// obj_demon :: Step
// ============================================================================
if (!variable_global_exists("paused")) global.paused = false;
if (global.paused) exit;

if (!variable_global_exists("active_sounds")) global.active_sounds = 0;

// --- HP-бар ---
if (hp_bar_timer > 0) hp_bar_timer--;
hp_display = lerp(hp_display, hp, 0.18);

var _bar_active = false;
if (!is_dying && hp > 0 && hp_bar_timer > 0 && instance_exists(obj_gawain)) {
    if (point_distance(x, y, obj_gawain.x, obj_gawain.y) <= 180) {
        _bar_active = true;
    }
}
hp_bar_alpha = lerp(hp_bar_alpha, _bar_active ? 1 : 0, 0.15);
if (hp_bar_alpha < 0.01) hp_bar_alpha = 0;
if (hp_bar_alpha > 0.99) hp_bar_alpha = 1;

// --- Автоинициализация смерти ---
if (!variable_instance_exists(id, "death_timer")) {
    death_timer    = 0;
    death_duration = 46;
    death_kx       = 0;
    death_ky       = 0;
    hit_flash      = 0;
}

if (sound_cooldown > 0) sound_cooldown--;

// === 1. НАЧАЛО СМЕРТИ ===
if (!is_dying && hp <= 0) {
    state        = STATE.DEAD;
    is_dying     = true;
    is_hurt      = false;
    is_attacking = false;
    death_timer  = 0;
    hit_flash    = 6;
    image_blend  = c_white;
    image_angle  = 0;

    if (instance_exists(obj_gawain)) {
        var _ang = point_direction(obj_gawain.x, obj_gawain.y, x, y);
        death_kx = lengthdir_x(1.8, _ang);
        death_ky = lengthdir_y(1.8, _ang) - 0.8;
    } else {
        death_kx = 0;
        death_ky = 0;
    }

    sprite_index = spr_demon_defeat;
    image_index  = 0;
    image_speed  = 0.5;
    if (audio_exists(sfx_death)) audio_play_sound(sfx_death, 1, false);

    scr_demon_death_fx(x, y);
}

// === 2. АНИМАЦИЯ СМЕРТИ ===
if (is_dying) {
    death_timer++;
    if (hit_flash > 0) hit_flash--;

    x += death_kx;
    y += death_ky;
    death_kx *= 0.86;
    death_ky *= 0.86;

    var _dir = (facing == 0) ? 1 : sign(facing);

    if (death_timer <= 6) {
        var _t = death_timer / 6;
        image_xscale = lerp(1.0, 0.82, _t) * _dir;
        image_yscale = lerp(1.0, 1.28, _t);
        image_alpha  = 1;
    } else if (death_timer <= 28) {
        var _t = (death_timer - 6) / 22;
        var _ease = 1 - power(1 - _t, 2);
        var _tilt_dir = (instance_exists(obj_gawain) && x >= obj_gawain.x) ? 22 : -22;

        image_xscale = (lerp(0.82, 1.25, sin(_t * pi)) * lerp(1.0, 0.55, _t)) * _dir;
        image_yscale = lerp(1.28, 0.18, _ease);
        image_angle  = lerp(0, _tilt_dir, _ease);
        image_blend  = merge_color(c_white, make_color_rgb(45, 20, 65), _t * 0.8);
        image_alpha  = 1;
    } else {
        var _t = min(1, (death_timer - 28) / 18);
        image_xscale = lerp(0.55, 0.25, _t) * _dir;
        image_yscale = lerp(0.18, 0.05, _t);
        image_alpha  = 1 - _t;
        image_blend  = make_color_rgb(30, 15, 45);
    }

    if (death_timer >= death_duration) {
        var _roll = irandom(99);
        if (_roll >= 26 && _roll <= 49) {
            scr_drop_item(spr_tooth, 1, x, y);
        } else if (_roll >= 50 && _roll <= 73) {
            scr_drop_item(spr_flesh, 1, x, y);
        } else if (_roll >= 74) {
            scr_drop_item(spr_tooth, 1, x, y);
            scr_drop_item(spr_flesh, 1, x + 16, y);
        }

        if (instance_exists(obj_gawain)) {
            var _g = instance_find(obj_gawain, 0);
            if (asset_get_index("scr_gain_experience") != -1) {
                script_execute(asset_get_index("scr_gain_experience"), 25);
            } else if (variable_instance_exists(_g, "experience")) {
                _g.experience += 25;
            }
        }

        instance_destroy();
    }
    exit;
}

// === 3. ПОЛУЧЕНИЕ УРОНА ===
if (is_hurt) {
    hurt_timer--;
    sprite_index = spr_demon_hurt;
    image_speed  = 1;
    if (hurt_timer <= 0) is_hurt = false;
    exit;
}

// === 4. ПОИСК ЦЕЛИ (NPC или игрок) ===
var _player = instance_find(obj_gawain, 0);
var _target = noone;
var _target_is_npc = false;
var _dist = 9999;

// Сначала ищем ближайшего NPC в радиусе обнаружения
var _best_npc = noone;
var _best_npc_dist = detection_range;
with (obj_npc_base) {
    if (!is_dead) {
        var _d = point_distance(x, y, other.x, other.y);
        if (_d < _best_npc_dist) {
            _best_npc_dist = _d;
            _best_npc = id;
        }
    }
}

if (_best_npc != noone) {
    _target = _best_npc;
    _target_is_npc = true;
    _dist = _best_npc_dist;
} else if (instance_exists(_player) && !_player.is_dead) {
    _dist = point_distance(x, y, _player.x, _player.y);
    if (_dist <= detection_range) {
        _target = _player;
        _target_is_npc = false;
    } else if (_dist <= hearing_range) {
        var _player_making_noise = (_player.is_attacking ||
                                    keyboard_check(ord("W")) ||
                                    keyboard_check(ord("A")) ||
                                    keyboard_check(ord("S")) ||
                                    keyboard_check(ord("D")));
        if (_player_making_noise) {
            _target = _player;
            _target_is_npc = false;
        }
    }
}

var _target_visible = (_target != noone);

// === 5. БЛУЖДАНИЕ ===
if (!_target_visible) {
    has_seen_player = false;

    if (state != STATE.ATTACK && state != STATE.HURT && state != STATE.DEAD) {
        wander_timer--;
        if (wander_timer <= 0) {
            wander_timer = irandom_range(60, 180);
            if (irandom(1) == 0) {
                wander_dir_x = choose(-1, 0, 1);
                wander_dir_y = choose(-1, 0, 1);
            } else {
                wander_dir_x = 0;
                wander_dir_y = 0;
            }
        }

        if (point_distance(x, y, home_x, home_y) > wander_radius) {
            wander_dir_x = sign(home_x - x);
            wander_dir_y = sign(home_y - y);
        }

        if (wander_dir_x != 0 || wander_dir_y != 0) {
            state = STATE.WALK;
            if (!place_meeting(x + wander_dir_x * (move_speed * 0.5), y, obj_demon)) {
                move_and_collide(wander_dir_x * (move_speed * 0.5), 0, collision_layers);
            }
            if (!place_meeting(x, y + wander_dir_y * (move_speed * 0.5), obj_demon)) {
                move_and_collide(0, wander_dir_y * (move_speed * 0.5), collision_layers);
            }
            facing = (wander_dir_x != 0) ? sign(wander_dir_x) : facing;
        } else {
            state = STATE.IDLE;
        }

        if (state == STATE.IDLE) {
            idle_sound_timer--;
            if (idle_sound_timer <= 0) {
                if (sound_cooldown <= 0 && global.active_sounds < 2 && _dist <= 200) {
                    if (audio_exists(sfx_idle[0])) {
                        audio_play_sound(sfx_idle[irandom(array_length(sfx_idle) - 1)], 1, false);
                        sound_cooldown = 120;
                        global.active_sounds++;
                        alarm[0] = 90;
                    }
                }
                idle_sound_timer = irandom_range(120, 300);
            }
        }
    }
}

// === 6. ПРЕСЛЕДОВАНИЕ И АТАКА ===
if (_target_visible) {
    if (!has_seen_player) {
        if (sound_cooldown <= 0 && global.active_sounds < 2 && _dist <= 200) {
            if (audio_exists(sfx_growl)) {
                audio_play_sound(sfx_growl, 1, false);
                sound_cooldown = 120;
                global.active_sounds++;
                alarm[0] = 90;
            }
        }
        has_seen_player = true;
    }

    facing = sign(_target.x - x);

    if (_dist <= attack_range) {
        if (attack_timer <= 0) {
            state        = STATE.ATTACK;
            is_attacking = true;
            var _atk = irandom(array_length(sfx_attack) - 1);
            sprite_index = (_atk == 0) ? spr_demon_attack_1 : spr_demon_attack_2;
            image_index  = 0;
            image_speed  = 1;
            attack_timer = irandom_range(60, 120);

            if (sound_cooldown <= 0 && global.active_sounds < 2 && _dist <= 200) {
                if (audio_exists(sfx_attack[_atk])) {
                    audio_play_sound(sfx_attack[_atk], 1, false);
                    sound_cooldown = 60;
                    global.active_sounds++;
                    alarm[0] = 30;
                }
            }
        }
    } else if (state != STATE.ATTACK) {
        state = STATE.WALK;
        var _dir_x = sign(_target.x - x);
        var _dir_y = sign(_target.y - y);

        if (!place_meeting(x + _dir_x * move_speed, y, obj_demon)) {
            move_and_collide(_dir_x * move_speed, 0, collision_layers);
        }
        if (!place_meeting(x, y + _dir_y * move_speed, obj_demon)) {
            move_and_collide(0, _dir_y * move_speed, collision_layers);
        }
    }
}

// === 7. НАНЕСЕНИЕ УРОНА ЦЕЛИ ===
if (state == STATE.ATTACK && is_attacking) {
    if (image_index >= 2 && image_index <= 4) {
        if (_target_is_npc) {
            if (instance_exists(_target) && place_meeting(x, y, _target)) {
                scr_npc_take_damage(_target, damage);
            }
        } else {
            if (instance_exists(_player) && place_meeting(x, y, _player)) {
                if (_player.invincibility_timer <= 0 && !_player.is_dead) {
                    scr_player_take_damage(damage);
                }
            }
        }
    }
    if (image_index >= sprite_get_number(sprite_index) - 1) {
        is_attacking = false;
        state = STATE.WALK;
    }
}

if (attack_timer > 0) attack_timer--;

// === 8. АНИМАЦИИ ===
if (state == STATE.IDLE) {
    sprite_index = spr_demon_idle;
    image_speed  = 0.5;
    image_xscale = facing;
} else if (state == STATE.WALK) {
    sprite_index = spr_demon_walk;
    image_speed  = 1;
    image_xscale = facing;
} else if (state == STATE.ATTACK) {
    image_xscale = facing;
}