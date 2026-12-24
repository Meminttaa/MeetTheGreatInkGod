// ============================================================================
// obj_gawain :: Create
// ============================================================================

// --- Базовые характеристики ---
move_speed      = 2;
base_move_speed = 2;
experience      = 0;
level           = 1;
exp_to_next     = 100;

// Рандомизация (чтобы лут/NPC не были всегда одинаковыми)
randomize();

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

// --- Пауза ---
if (!variable_global_exists("paused")) {
    global.paused = false;
}
if (!variable_global_exists("dev_mode_enabled")) {
    global.dev_mode_enabled = false;
}

// --- База предметов ---
if (!variable_global_exists("item_db")) {
    scr_item_database_init();
}

// --- База NPC ---
if (!variable_global_exists("npc_db")) {
    scr_npc_db_init();
}
if (!variable_global_exists("npc_alive_unique")) {
    global.npc_alive_unique = {};
}

// --- Коллизии ---
collision_layers = [];

var _col_small_big = layer_tilemap_get_id("Tiles_Collision_8x8");
if (_col_small_big != -1) array_push(collision_layers, _col_small_big);

var _col_small = layer_tilemap_get_id("Tiles_collision_8x8");
if (_col_small != -1 && _col_small != _col_small_big) array_push(collision_layers, _col_small);

var _col_main = layer_tilemap_get_id("Tiles_Collision");
if (_col_main != -1) array_push(collision_layers, _col_main);

// --- Атака ---
hit_by_attack  = ds_list_create();
attack_sprites = [spr_gawain_attack_1, spr_gawain_attack_2, spr_gawain_attack_3];

// --- Звуки ---
sfx_hit  = [snd_hit1, snd_hit2, snd_hit3];
sfx_hurt = snd_hit1;

// --- Экипировка ---
equipped_weapon = noone;

// --- Перетаскивание ---
drag_active = false;
drag_index  = -1;
drag_item   = undefined;

// --- Инфо предмета ---
ground_info_t      = 0;
ground_info_data   = undefined;
ground_info_source = noone;

// --- Камера ---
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

// --- Баффы ---
scr_buffs_init();

// --- Уровни / меню повышения уровня ---
scr_level_up_init();

// --- Имя игрока ---
scr_player_name_init();

var _need_name = (string_length(global.player_name) == 0);

if (_need_name) {
    scr_name_input_open();
    vx = 0;
    vy = 0;
    is_attacking = false;
    sprite_index = spr_gawain_idle;
    image_speed = 1;
    image_xscale = facing;
}

// --- Туториал ---
if (!variable_global_exists("tutorial")
    || is_undefined(global.tutorial)
    || global.tutorial == noone
    || !is_struct(global.tutorial)
    || !variable_struct_exists(global.tutorial, "active")
    || !variable_struct_exists(global.tutorial, "step")) {
    scr_tutorial_init();
}

if (!_need_name && global.tutorial.step == 0) {
    global.tutorial.step          = 1;
    global.tutorial.active        = true;
    global.tutorial.walk_distance = 0;
    global.tutorial.popup_alpha   = 0;
    global.tutorial.popup_text    = "W A S D - ходьба";
    global.tutorial.popup_icon    = 0;
    global.tutorial.lock_attack   = true;
    global.tutorial.lock_pickup   = true;
}

// --- Точка спавна ---
is_respawning      = false;
respawn_timer      = 0;
spawn_x            = x;
spawn_y            = y;
death_screen_shown = false;
global.buffs = [];

// --- Экран смерти ---
if (!variable_global_exists("death_screen")) {
    global.death_screen = {
        active: false,
        phrase: "",
        alpha: 0,
        chosen: -1
    };
}

// --- Мини-карта ---
minimap_visible    = true;
minimap_slide      = 1.0;
minimap_fullscreen = false;
minimap_full_t     = 0.0;

// --- Dev-панель (флаг вместо зарезервированного debug_mode) ---
if (!variable_instance_exists(id, "dev_panel_open")) {
    dev_panel_open = false;
    dev_unlocked = false;
    debug_god = false;
    debug_ui_hovered = false;
    debug_spawn_hp = 30;
}