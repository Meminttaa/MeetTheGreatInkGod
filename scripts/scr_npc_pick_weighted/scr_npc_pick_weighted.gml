/// @description Выбор типа NPC по весам с учётом уникальности и лимитов.
/// @param {Array} [_exclude]  массив id, которые нужно исключить (например, уже мёртвые в этом цикле)
/// @returns {string} id типа или "" если нечего спавнить
function scr_npc_pick_weighted(_exclude = undefined) {
    if (!variable_global_exists("npc_db")) scr_npc_db_init();
    if (!variable_global_exists("npc_alive_unique")) {
        global.npc_alive_unique = {};
    }

    var _total = 0;
    var _candidates = [];

    var _keys = variable_struct_get_names(global.npc_db);
    for (var _i = 0; _i < array_length(_keys); _i++) {
        var _id = _keys[_i];
        var _db = global.npc_db[$ _id];

        // Исключаем наёмников на этом этапе
        if (_db.is_mercenary) continue;

        // Уникальность: если уже жив — пропускаем
        if (_db.is_unique) {
            if (variable_struct_exists(global.npc_alive_unique, _id)) {
                var _alive = global.npc_alive_unique[$ _id];
                if (_alive != undefined && instance_exists(_alive)) continue;
            }
        }

        // Исключение из списка
        if (_exclude != undefined) {
            var _found = false;
            for (var _e = 0; _e < array_length(_exclude); _e++) {
                if (_exclude[_e] == _id) { _found = true; break; }
            }
            if (_found) continue;
        }

        // Вес
        var _w = _db.spawn_weight;
        if (_w <= 0) continue;

        array_push(_candidates, { id: _id, weight: _w });
        _total += _w;
    }

    if (_total <= 0 || array_length(_candidates) == 0) return "";

    var _roll = random(_total);
    var _acc = 0;
    for (var _i = 0; _i < array_length(_candidates); _i++) {
        _acc += _candidates[_i].weight;
        if (_roll <= _acc) return _candidates[_i].id;
    }

    return _candidates[array_length(_candidates) - 1].id;
}