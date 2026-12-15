// --- Характеристики ---
move_speed = 0.8;
max_hp = 30;
hp = max_hp;
damage = 10;
attack_range = 25;
detection_range = 90;
hearing_range = 110;

loot_scale = 0.75;

// --- Состояния ---
facing = 1;
state = STATE.IDLE;

// --- Таймеры ---
attack_timer = 0;
is_hurt = false;
hurt_timer = 0;
is_attacking = false;
is_dying = false;

// --- Звуковые таймеры ---
sound_cooldown = 0; 
idle_sound_timer = irandom_range(120, 240); 

// --- Блуждание ---
home_x = x;
home_y = y;
wander_timer = irandom_range(60, 180);
wander_dir_x = 0;
wander_dir_y = 0;
wander_radius = 50;

// --- Звуки ---
sfx_growl = snd_demon_growl;
sfx_hurt = snd_demon_hurt;
sfx_death = snd_demon_death;
sfx_attack = [snd_demon_attack2, snd_demon_attack1];
sfx_idle = [snd_demon_idle1, snd_demon_idle2];

has_seen_player = false;

// --- Коллизии ---
var _col_walls = layer_tilemap_get_id("Tiles_Walls");
var _col_buildings = layer_tilemap_get_id("Tiles_Buildings");
var _col_trees_trunks = layer_tilemap_get_id("Tiles_Trees_Trunks");
collision_layers = [_col_walls, _col_trees_trunks, _col_buildings];

alarm[0] = -1; 

// --- Анимация смерти ---
death_timer = 0;
death_duration = 46;
death_kx = 0;
death_ky = 0;
hit_flash = 0;
// --- Инициализация полосы здоровья ---
if (!variable_instance_exists(id, "max_hp")) max_hp = max(1, hp);
if (!variable_instance_exists(id, "hp_display")) hp_display = hp;
// --- Инициализация полосы здоровья ---
if (!variable_instance_exists(id, "max_hp")) {
    max_hp = max(1, hp);
}
if (!variable_instance_exists(id, "hp_display")) {
    hp_display = hp;
}
hp_bar_timer = 0;
hp_bar_alpha = 0;