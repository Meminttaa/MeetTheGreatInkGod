function scr_save_game() {
    var _p = instance_find(obj_gawain, 0);
    if (!instance_exists(_p)) return false;

    var _data = {
        player_name: global.player_name,
        x: _p.x,
        y: _p.y,
        spawn_x: _p.spawn_x,
        spawn_y: _p.spawn_y,
        hp: _p.hp,
        max_hp: _p.max_hp,
        level: _p.level,
        experience: _p.experience,
        exp_to_next: _p.exp_to_next,
        move_speed: _p.move_speed,
        base_move_speed: _p.base_move_speed,
        base_damage: _p.base_damage,
        inventory: _p.inventory,
        settings: global.settings,
        tutorial_step: variable_global_exists("tutorial") ? global.tutorial.step : 0
    };

    if (variable_instance_exists(_p, "gold")) {
        _data.gold = _p.gold;
    }
    if (variable_instance_exists(_p, "equipped_weapon")) {
        _data.equipped_weapon = _p.equipped_weapon;
    }
    if (variable_instance_exists(_p, "equipped_magic")) {
        _data.equipped_magic = _p.equipped_magic;
    }
    if (variable_instance_exists(_p, "equipped_food")) {
        _data.equipped_food = _p.equipped_food;
    }

    var _f = file_text_open_write("savegame.json");
    file_text_write_string(_f, json_stringify(_data));
    file_text_close(_f);
    return true;
}

function scr_load_game() {
    if (!file_exists("savegame.json")) return false;

    var _f = file_text_open_read("savegame.json");
    if (_f < 0) return false;

    var _str = "";
    var _guard = 0;
    try {
        while (!file_text_eof(_f) && _guard < 10000) {
            _str += file_text_read_string(_f);
            file_text_readln(_f);
            _guard++;
        }
    } catch (_e) {
        show_debug_message("[Save] Ошибка чтения savegame.json: " + string(_e));
        file_text_close(_f);
        return false;
    }
    file_text_close(_f);

    if (string_length(trim(_str)) == 0) return false;

    var _data;
    try {
        _data = json_parse(_str);
    } catch (_e) {
        show_debug_message("[Save] Ошибка парсинга savegame.json: " + string(_e));
        return false;
    }

    if (!is_struct(_data)) return false;

    // Имя
    if (variable_struct_exists(_data, "player_name")) {
        global.player_name = _data.player_name;
    }

    // Настройки — только известные поля, чтобы не затереть новые
    if (variable_struct_exists(_data, "settings") && is_struct(_data.settings)) {
        if (!variable_global_exists("settings")) global.settings = {};
        var _s = _data.settings;
        if (variable_struct_exists(_s, "music_volume"))   global.settings.music_volume   = _s.music_volume;
        if (variable_struct_exists(_s, "sfx_volume"))     global.settings.sfx_volume     = _s.sfx_volume;
        if (variable_struct_exists(_s, "master_volume"))  global.settings.master_volume  = _s.master_volume;
        if (variable_struct_exists(_s, "mute_all"))       global.settings.mute_all       = _s.mute_all;
        if (variable_struct_exists(_s, "show_minimap"))   global.settings.show_minimap   = _s.show_minimap;
    }

    // Игрок
    var _p = instance_find(obj_gawain, 0);
    if (instance_exists(_p)) {
        if (variable_struct_exists(_data, "x"))          _p.x          = _data.x;
        if (variable_struct_exists(_data, "y"))          _p.y          = _data.y;
        if (variable_struct_exists(_data, "spawn_x"))    _p.spawn_x    = _data.spawn_x;
        if (variable_struct_exists(_data, "spawn_y"))    _p.spawn_y    = _data.spawn_y;
        if (variable_struct_exists(_data, "hp"))         _p.hp         = _data.hp;
        if (variable_struct_exists(_data, "max_hp"))     _p.max_hp     = _data.max_hp;
        if (variable_struct_exists(_data, "level"))      _p.level      = _data.level;
        if (variable_struct_exists(_data, "experience")) _p.experience = _data.experience;
        if (variable_struct_exists(_data, "exp_to_next"))_p.exp_to_next= _data.exp_to_next;
        if (variable_struct_exists(_data, "move_speed")) _p.move_speed = _data.move_speed;
        if (variable_struct_exists(_data, "base_move_speed")) _p.base_move_speed = _data.base_move_speed;
        if (variable_struct_exists(_data, "base_damage"))     _p.base_damage     = _data.base_damage;
        if (variable_struct_exists(_data, "inventory") && is_array(_data.inventory)) {
            _p.inventory = _data.inventory;
        }
        if (variable_struct_exists(_data, "gold"))            _p.gold = _data.gold;
        if (variable_struct_exists(_data, "equipped_weapon")) _p.equipped_weapon = _data.equipped_weapon;
        if (variable_struct_exists(_data, "equipped_magic"))  _p.equipped_magic  = _data.equipped_magic;
        if (variable_struct_exists(_data, "equipped_food"))   _p.equipped_food   = _data.equipped_food;
    }

    if (variable_global_exists("tutorial") && variable_struct_exists(_data, "tutorial_step")) {
        global.tutorial.step = _data.tutorial_step;
    }
    return true;
}