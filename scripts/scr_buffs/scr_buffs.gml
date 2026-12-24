/// @function scr_buffs_init()
/// @description Инициализирует глобальную систему баффов.
///              Безопасно вызывать повторно (не сбрасывает активные баффы).
function scr_buffs_init() {
    if (!variable_global_exists("buffs")) {
        global.buffs = [];
    }
}

/// @function scr_buff_add(stat, amount, duration)
/// @description Добавляет временный бафф к характеристике.
///              Если такой же бафф уже активен - продлевает/усиливает.
/// @param {string} _stat - "damage" | "speed" | "hp"
/// @param {Real} _amount - величина бонуса
/// @param {Real} _duration - длительность в кадрах (60 = 1 сек при 60 FPS)
function scr_buff_add(_stat, _amount, _duration) {
    scr_buffs_init();
    if (_amount == 0 || _duration <= 0) return;

    // Ищем существующий бафф того же типа и той же величины
    var _found = false;
    for (var i = 0; i < array_length(global.buffs); i++) {
        var _b = global.buffs[i];
        if (_b.stat == _stat && _b.amount == _amount) {
            // Продлеваем, но не более максимума из двух длительностей
            _b.timer = max(_b.timer, _duration);
            _found = true;
            break;
        }
    }

    if (!_found) {
        array_push(global.buffs, {
            stat: _stat,
            amount: _amount,
            timer: _duration,
            duration: _duration
        });
    }
}

/// @function scr_buff_step()
/// @description Тикает таймеры баффов, удаляет истёкшие.
function scr_buff_step() {
    scr_buffs_init();

    for (var i = array_length(global.buffs) - 1; i >= 0; i--) {
        var _b = global.buffs[i];
        _b.timer--;
        if (_b.timer <= 0) {
            array_delete(global.buffs, i, 1);
        }
    }
}

/// @function scr_buff_apply_to_player()
/// @description Пересчитывает damage/move_speed от базы + экипировки + активных баффов.
function scr_buff_apply_to_player() {
    if (!instance_exists(obj_gawain)) return;
    scr_buffs_init();

    var _g = instance_find(obj_gawain, 0);

    if (!variable_instance_exists(_g, "base_move_speed")) {
        _g.base_move_speed = _g.move_speed;
    }
    if (!variable_instance_exists(_g, "base_damage")) {
        _g.base_damage = _g.damage;
    }

    var _dmg = _g.base_damage;
    var _spd = _g.base_move_speed;

    // Бонус экипированного оружия (безопасно: проверяем наличие stats и damage)
    if (_g.equipped_weapon != undefined && _g.equipped_weapon != noone && is_struct(_g.equipped_weapon)) {
        if (variable_struct_exists(_g.equipped_weapon, "stats")
            && is_struct(_g.equipped_weapon.stats)
            && variable_struct_exists(_g.equipped_weapon.stats, "damage")) {
            _dmg += _g.equipped_weapon.stats.damage;
        }
    }

    // Активные баффы
    for (var i = 0; i < array_length(global.buffs); i++) {
        var _b = global.buffs[i];
        if (_b.stat == "damage")      _dmg += _b.amount;
        else if (_b.stat == "speed")  _spd += _b.amount;
    }

    _g.damage     = _dmg;
    _g.move_speed = _spd;
}

/// @function scr_buff_draw()
/// @description Рисует индикатор активных баффов на HUD.
function scr_buff_draw() {
    scr_buffs_init();
    if (array_length(global.buffs) == 0) return;
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);
    if (variable_instance_exists(_g, "inventory_open") && _g.inventory_open) return;

    var _x = 16;
    var _y = 120;
    var _w = 190;
    var _h = 22;

    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);

    for (var i = 0; i < array_length(global.buffs); i++) {
        var _b = global.buffs[i];

        // Подложка
        draw_set_color(make_color_rgb(24, 20, 16));
        draw_set_alpha(0.85);
        draw_rectangle(_x, _y, _x + _w, _y + _h, false);
        draw_set_alpha(1);

        // Рамка
        var _col = make_color_rgb(168, 115, 68);
        if (_b.stat == "damage")      _col = make_color_rgb(200, 80, 60);
        else if (_b.stat == "speed")  _col = make_color_rgb(80, 160, 200);
        else if (_b.stat == "hp")     _col = make_color_rgb(100, 190, 100);

        draw_set_color(_col);
        draw_rectangle(_x, _y, _x + _w, _y + _h, true);

        // Подпись
        var _label = "";
        if (_b.stat == "damage")      _label = "Урон +" + string(_b.amount);
        else if (_b.stat == "speed")  _label = "Скорость +" + string(_b.amount);
        else if (_b.stat == "hp")     _label = "HP +" + string(_b.amount);

        var _sec = _b.timer / 60;
        _label += "  (" + string_format(_sec, 1, 1) + "с)";

        draw_set_color(c_white);
        draw_text(_x + 8, _y + _h * 0.5, _label);

        // Полоска оставшегося времени
        var _ratio = clamp(_b.timer / max(1, _b.duration), 0, 1);
        draw_set_color(_col);
        draw_rectangle(_x, _y + _h - 3, _x + _w * _ratio, _y + _h, false);

        _y += _h + 4;
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}