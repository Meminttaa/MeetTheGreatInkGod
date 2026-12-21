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

    var _f = file_text_open_write("savegame.json");
    file_text_write_string(_f, json_stringify(_data));
    file_text_close(_f);
    return true;
}

function scr_load_game() {
    if (!file_exists("savegame.json")) return false;

    var _f = file_text_open_read("savegame.json");
    var _str = "";
    while (!file_text_eof(_f)) {
        _str += file_text_read_string(_f);
        file_text_readln(_f);
    }
    file_text_close(_f);

    var _data = json_parse(_str);
    global.player_name = _data.player_name;
    global.settings    = _data.settings;

    var _p = instance_find(obj_gawain, 0);
    if (instance_exists(_p)) {
        _p.x = _data.x;
        _p.y = _data.y;
        _p.spawn_x = _data.spawn_x;
        _p.spawn_y = _data.spawn_y;
        _p.hp = _data.hp;
        _p.max_hp = _data.max_hp;
        _p.level = _data.level;
        _p.experience = _data.experience;
        _p.exp_to_next = _data.exp_to_next;
        _p.move_speed = _data.move_speed;
        _p.base_move_speed = _data.base_move_speed;
        _p.base_damage = _data.base_damage;
        _p.inventory = _data.inventory;

        if (struct_exists(_data, "gold")) _p.gold = _data.gold;
    }

    if (variable_global_exists("tutorial") && struct_exists(_data, "tutorial_step")) {
        global.tutorial.step = _data.tutorial_step;
    }
    return true;
}