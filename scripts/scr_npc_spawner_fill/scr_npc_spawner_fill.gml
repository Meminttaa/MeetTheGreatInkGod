/// @description Заполнить карту NPC до лимита (вызывается при старте комнаты)
function scr_npc_spawner_fill() {
    var _max = 7;
    var _success = 0;
    var _attempts = 0;
    var _max_attempts = 60; // защита от бесконечного цикла
    var _used_types = [];

var _guard = 0;
while (_success < _max && _attempts < _max_attempts && _guard < 500) {
    _attempts++;
    _guard++;

    var _type = scr_npc_pick_weighted(_used_types);
    if (_type == "") {
        // Попробуем без исключений (например, остались только занятые уникальные)
        _type = scr_npc_pick_weighted();
        if (_type == "") break;
    }

    var _inst = scr_npc_spawn(_type);
    if (_inst != noone) {
        array_push(_used_types, _type);
        _success++;
    }
    // Если noone — просто продолжаем попытки, не увеличивая _success
}

    show_debug_message("[NPC Spawner] Заполнено: " + string(_success) + " / " + string(_max)
                       + " (попыток: " + string(_attempts) + ")");
}