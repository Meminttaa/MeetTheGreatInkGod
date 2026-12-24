/// @description Спавн одного NPC по типу в валидной точке.
/// @param {string} _npc_type  id из global.npc_db
/// @param {real}   [_x]       координата X (опционально)
/// @param {real}   [_y]       координата Y (опционально)
/// @returns {id}   id созданного экземпляра или noone
function scr_npc_spawn(_npc_type, _x = undefined, _y = undefined) {
    if (!variable_global_exists("npc_db")) scr_npc_db_init();
    if (!variable_struct_exists(global.npc_db, _npc_type)) {
        show_debug_message("[NPC Spawn] Неизвестный тип: " + string(_npc_type));
        return noone;
    }

    var _db = global.npc_db[$ _npc_type];

    // Уникальность: если уже жив — не спавним
    if (_db.is_unique) {
        if (!variable_global_exists("npc_alive_unique")) {
            global.npc_alive_unique = {};
        }
        if (variable_struct_exists(global.npc_alive_unique, _npc_type)) {
            var _alive = global.npc_alive_unique[$ _npc_type];
            if (_alive != undefined && instance_exists(_alive)) {
                return noone;
            } else {
                // запись устарела — чистим
                variable_struct_remove(global.npc_alive_unique, _npc_type);
            }
        }
    }

    // Поиск валидной точки
    var _px = _x;
    var _py = _y;
    if (_px == undefined || _py == undefined) {
        var _pt = scr_npc_find_spawn_point();
        if (!is_struct(_pt)) return noone;
        _px = _pt.x;
        _py = _pt.y;
    }

    // Спавн через «почтовый ящик»: тип задаётся до Create
    global.pending_npc_type = _npc_type;

    var _layer_id = layer_get_id("Instances");
    var _inst;
    if (_layer_id != -1) {
        _inst = instance_create_layer(_px, _py, "Instances", obj_npc_base);
    } else {
        // fallback: если слоя нет — создаём по глубине
        show_debug_message("[NPC Spawn] Слой 'Instances' не найден — используется instance_create_depth");
        _inst = instance_create_depth(_px, _py, 0, obj_npc_base);
    }

    global.pending_npc_type = undefined;

    if (!instance_exists(_inst)) return noone;

    return _inst;
}