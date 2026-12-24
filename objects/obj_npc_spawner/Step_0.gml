/// @description Следим за популяцией и респавном
if (global.paused) exit;

// На первом кадре — заполняем популяцию (камера/игрок уже созданы)
if (!_initialized) {
    _initialized = true;
    scr_npc_spawner_fill();
    exit;
}

var _alive_count = instance_number(obj_npc_base);

// Если кого-то не хватает и таймер не запущен — запускаем
if (_alive_count < max_npcs && respawn_timer <= 0) {
    respawn_timer = respawn_delay;
}

// Тикаем таймер
if (respawn_timer > 0) {
    respawn_timer--;
    if (respawn_timer <= 0) {
        if (instance_number(obj_npc_base) < max_npcs) {
            // Собираем типы, которые уже есть на карте
            var _exclude = [];
            var _cnt = instance_number(obj_npc_base);
            for (var _i = 0; _i < _cnt; _i++) {
                var _inst = instance_find(obj_npc_base, _i);
                if (instance_exists(_inst) && variable_instance_exists(_inst, "npc_type")) {
                    array_push(_exclude, _inst.npc_type);
                }
            }
            var _type = scr_npc_pick_weighted(_exclude);
            if (_type == "") _type = scr_npc_pick_weighted();
            if (_type != "") {
                scr_npc_spawn(_type);
            }
        }
        // Если ещё не добрали — доспавниваем по одному раз в секунду
        if (instance_number(obj_npc_base) < max_npcs) {
            respawn_timer = 60;
        }
    }
}