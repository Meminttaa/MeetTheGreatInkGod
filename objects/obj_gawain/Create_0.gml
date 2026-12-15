move_speed = 2;
experience = 0;
level = 1;
exp_to_next = 100;
is_attacking = false;
facing = 1;
inventory = []; // массив структур
inventory_open = false; // для TAB
selected_slot = 0;
// --- Здоровье ---
max_hp = 100;
hp = max_hp;
base_damage = 10;
damage = base_damage; // текущий урон (меняется от оружия/еды)

// --- Состояния ---
is_hurt = false;
hurt_timer = 0;
invincibility_timer = 0;
is_dead = false;

if (!variable_global_exists("item_db")) {
    scr_item_database_init();
}

// --- Коллизии ---
var _col_walls = layer_tilemap_get_id("Tiles_Walls");
var _col_buildings = layer_tilemap_get_id("Tiles_Buildings");
var _col_trees_trunks = layer_tilemap_get_id("Tiles_Trees_Trunks");
collision_layers = [_col_walls, _col_trees_trunks, _col_buildings];

// --- Атака ---
hit_by_attack = ds_list_create();
attack_sprites = [spr_gawain_attack1, spr_gawain_attack2, spr_gawain_attack3];

// --- Звуки ---
sfx_hit = [snd_hit1, snd_hit2, snd_hit3]; // три звука удара
sfx_hurt = snd_hit1;                      // звук получения урона

// --- Экипировка / еда ---
equipped_weapon = noone; // ссылка на объект оружия или -1
// Пример: equipped_weapon = obj_sword; если оружие — это объект

// --- Перетаскивание предметов мышкой ---
drag_active = false;
drag_index = -1;
drag_item = undefined;

// --- Выезжающее окошко информации о предмете на земле ---
ground_info_t = 0;
ground_info_data = undefined;