// ============================================================================
// obj_gawain :: Create
// ============================================================================

// --- Базовые характеристики ---
move_speed      = 2;
base_move_speed = 2;
experience      = 0;
level           = 1;
exp_to_next     = 100;

// --- Состояния ---
is_attacking   = false;
facing         = 1;
inventory      = [];
inventory_open = false;
selected_slot  = 0;

// --- Здоровье и урон ---
max_hp      = 100;
hp          = max_hp;
base_damage = 10;
damage      = base_damage;

is_hurt             = false;
hurt_timer          = 0;
invincibility_timer = 0;
is_dead             = false;

// --- База предметов ---
if (!variable_global_exists("item_db")) {
    scr_item_database_init();
}

// --- Коллизии ---
var _col_walls        = layer_tilemap_get_id("Tiles_Walls");
var _col_buildings    = layer_tilemap_get_id("Tiles_Buildings");
var _col_trees_trunks = layer_tilemap_get_id("Tiles_Trees_Trunks");
collision_layers = [_col_walls, _col_trees_trunks, _col_buildings];

// --- Атака ---
hit_by_attack  = ds_list_create();
attack_sprites = [spr_gawain_attack1, spr_gawain_attack2, spr_gawain_attack3];

// --- Звуки ---
sfx_hit  = [snd_hit1, snd_hit2, snd_hit3];
sfx_hurt = snd_hit1;

// --- Экипировка ---
equipped_weapon = noone;

// --- Перетаскивание предметов мышкой ---
drag_active = false;
drag_index  = -1;
drag_item   = undefined;

// --- Окошко информации о предмете на земле ---
ground_info_t      = 0;
ground_info_data   = undefined;
ground_info_source = noone;

// --- Камера (базовые размеры; в Step есть страховка) ---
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

// --- Баффы: инициализация глобальной системы ---
scr_buffs_init();

// --- Имя игрока: инициализация и окно ввода ---
scr_player_name_init();

var _need_name = (string_length(global.player_name) == 0);

if (_need_name) {
    scr_name_input_open();

    // Пока имя не введено — герой стоит в idle, не машет
    vx = 0;
    vy = 0;
    is_attacking = false;
    sprite_index = spr_gawain_idle;
    image_speed = 1;
    image_xscale = facing;
}

// --- Туториал: инициализация ---
if (!variable_global_exists("tutorial")) {
    scr_tutorial_init();
}

// Туториал стартует ТОЛЬКО если имя уже есть и обучение ещё не начиналось.
if (!_need_name && global.tutorial.step == 0) {
    global.tutorial.step          = 1;
    global.tutorial.active        = true;
    global.tutorial.walk_distance = 0;
    global.tutorial.popup_alpha   = 0;
    global.tutorial.popup_text    = "W A S D — ходьба";
    global.tutorial.popup_icon    = 0;
    global.tutorial.lock_attack   = true;
    global.tutorial.lock_pickup   = true;
}

// --- Точка спавна и возрождение ---
is_respawning      = false;
respawn_timer      = 0;
spawn_x            = x;
spawn_y            = y;
death_screen_shown = false;

// --- Экран смерти: гарантированная инициализация глобальной структуры ---
if (!variable_global_exists("death_screen")) {
    global.death_screen = {
        active: false,
        phrase: "",
        alpha: 0,
        chosen: -1
    };
}