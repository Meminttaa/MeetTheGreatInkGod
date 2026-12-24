// ============================================================================
// obj_demon :: Create
// ============================================================================
move_speed      = 0.8;
max_hp          = 30;
hp              = max_hp;
damage          = 10;
attack_range    = 25;
detection_range = 90;
hearing_range   = 110;

loot_scale = 0.75;

// --- Состояния ---
facing       = 1;
state        = STATE.IDLE;
is_hurt      = false;
hurt_timer   = 0;
is_attacking = false;
is_dying     = false;

// --- Таймеры ---
attack_timer     = 0;
sound_cooldown   = 0;
idle_sound_timer = irandom_range(120, 240);

// --- Блуждание ---
home_x        = x;
home_y        = y;
wander_timer  = irandom_range(60, 180);
wander_dir_x  = 0;
wander_dir_y  = 0;
wander_radius = 50;

// --- Звуки ---
sfx_growl  = snd_demon_growl;
sfx_hurt   = snd_demon_hurt;
sfx_death  = snd_demon_death;
sfx_attack = [snd_demon_attack1, snd_demon_attack2];
sfx_idle   = [snd_demon_idle1, snd_demon_idle2];

has_seen_player = false;

// --- Коллизии ---
collision_layers = [];
var _col_collision = layer_tilemap_get_id("Tiles_Collision_8x8");
if (_col_collision == -1) _col_collision = layer_tilemap_get_id("Tiles_Collision");
if (_col_collision != -1) array_push(collision_layers, _col_collision);

alarm[0] = -1;

// --- Анимация смерти ---
death_timer    = 0;
death_duration = 46;
death_kx       = 0;
death_ky       = 0;
hit_flash      = 0;

// --- HP-бар ---
hp_display   = hp;
hp_bar_timer = 0;
hp_bar_alpha = 0;

// --- Страховка глобальных переменных ---
if (!variable_global_exists("paused")) {
    global.paused = false;
}
if (!variable_global_exists("active_sounds")) {
    global.active_sounds = 0;
}