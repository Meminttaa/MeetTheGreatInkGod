/// @description Базовый NPC: инициализация из global.npc_db + поля диалога/найма/поведения

if (!variable_global_exists("npc_db")) scr_npc_db_init();
if (!variable_global_exists("npc_alive_unique")) global.npc_alive_unique = {};
if (!variable_global_exists("dialogue_db")) scr_dialogue_db_init();
scr_trade_init();

npc_type = (variable_global_exists("pending_npc_type") && global.pending_npc_type != undefined)
           ? global.pending_npc_type
           : "peasant";
global.pending_npc_type = undefined;

var _db = global.npc_db[$ npc_type];
if (!is_struct(_db)) {
    show_debug_message("[NPC] Неизвестный npc_type: " + string(npc_type));
    instance_destroy();
    exit;
}

npc_data      = _db;
display_name  = _db.display_name;
max_hp        = _db.max_hp;
hp            = max_hp;
move_speed    = _db.move_speed;
wander_radius = _db.wander_radius;
can_flee      = _db.can_flee;
corpse_time   = _db.corpse_time;
dialog_id     = _db.dialog_id;

// --- Диалог / найм / еда / торговля ---
dialog_data     = scr_dialogue_get(dialog_id);
dialog_active   = false;
dialog_index    = 0;
dialog_lines    = [];
food_given      = false;
is_follower     = false;
hire_declined   = false;
decline_timer   = 0;

is_merchant     = (is_struct(dialog_data) && variable_struct_exists(dialog_data, "special") && dialog_data.special == "merchant");
is_suspicious   = (is_struct(dialog_data) && variable_struct_exists(dialog_data, "special") && dialog_data.special == "suspicious_merchant");

is_mercenary    = _db.is_mercenary;
hire_cost       = variable_struct_exists(_db, "hire_cost") ? _db.hire_cost : 0;
hire_free       = (is_struct(dialog_data) && variable_struct_exists(dialog_data, "hire_free") && dialog_data.hire_free);

attack_damage   = variable_struct_exists(_db, "attack_damage") ? _db.attack_damage : 10;
attack_range    = 32;
attack_cooldown = 0;
is_attacking    = false;
attack_timer    = 0;

// --- Поведение короля/семьи ---
protect_king = variable_struct_exists(_db, "protect_king") ? _db.protect_king : false;
seeks_king   = variable_struct_exists(_db, "seeks_king") ? _db.seeks_king : false;
can_fight    = variable_struct_exists(_db, "can_fight") ? _db.can_fight : false;

// --- Позиция / блуждание ---
home_x = x;
home_y = y;

state        = NPC_STATE.IDLE;
state_timer  = irandom_range(30, 90);
wander_tx    = x;
wander_ty    = y;
facing       = 1;

// --- Урон / смерть ---
is_hurt        = false;
hurt_timer     = 0;
invincible_t   = 0;
dead_timer     = 0;
is_dead        = false;
dissolve_t     = 0;

// --- Случайные фразы ---
random_phrase_cd = irandom_range(180, 480);
chase_phrase_cd  = 0;

// --- Спрайты из базы ---
spr_idle = asset_get_index(_db.spr_idle);
spr_walk = asset_get_index(_db.spr_walk);
spr_hurt = asset_get_index(_db.spr_hurt);
spr_dead = asset_get_index(_db.spr_dead);

// Атака: пробуем "<...>_attack" от idle-спрайта; если нет — idle
var _atk_name = string_replace(_db.spr_idle, "_idle", "_attack");
spr_attack = asset_get_index(_atk_name);
if (spr_attack == -1) spr_attack = spr_idle;

if (spr_idle == -1) {
    show_debug_message("[NPC] Нет idle-спрайта: " + string(_db.spr_idle));
    spr_idle = asset_get_index("spr_gawain_idle");
}
if (spr_walk == -1) spr_walk = spr_idle;
if (spr_hurt == -1) spr_hurt = spr_idle;
if (spr_dead == -1) spr_dead = spr_idle;

sprite_index = spr_idle;
image_speed  = 0;
image_alpha  = 1;
visible      = true;

// Масштаб 1.5
image_xscale = 1.5;
image_yscale = 1.5;

// Коллизии
collision_layers = [];
var _l1 = layer_tilemap_get_id("Tiles_Collision");
var _l2 = layer_tilemap_get_id("Tiles_Collision_8x8");
if (_l1 != -1) array_push(collision_layers, _l1);
if (_l2 != -1) array_push(collision_layers, _l2);

// Уникальность
if (_db.is_unique) {
    global.npc_alive_unique[$ npc_type] = id;
}

// Подсказка взаимодействия
show_prompt = false;

// Если заспавнились в препятствии — сместиться
if (array_length(collision_layers) > 0 && place_meeting(x, y, collision_layers)) {
    for (var _t = 0; _t < 10; _t++) {
        var _nx = x + irandom_range(-64, 64);
        var _ny = y + irandom_range(-64, 64);
        if (!place_meeting(_nx, _ny, collision_layers)
            && instance_place(_nx, _ny, obj_barrel) == noone
            && instance_place(_nx, _ny, obj_chest)  == noone) {
            x = _nx;
            y = _ny;
            home_x = x;
            home_y = y;
            break;
        }
    }
}