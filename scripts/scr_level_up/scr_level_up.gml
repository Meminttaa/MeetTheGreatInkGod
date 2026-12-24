/// @function scr_level_up_init()
/// @description Инициализация глобальной структуры меню повышения уровня.
function scr_level_up_init() {
    if (!variable_global_exists("level_up")) {
        global.level_up = {
            active: false,
            choice: 0,         // 0 = сила, 1 = здоровье, 2 = скорость
            options: [],
            opened_once: false
        };
    }
}

/// @function scr_level_up_open()
/// @description Открывает меню повышения уровня (пауза, звук).
function scr_level_up_open() {
    scr_level_up_init();
    if (global.level_up.active) return;

    global.level_up.active = true;
    global.level_up.choice = 0;

    // Безопасный поиск звука (не падает, если ресурса нет)
    var _snd = asset_get_index("snd_level_up");
    if (_snd != -1 && audio_exists(_snd)) {
        audio_play_sound(_snd, 1, false);
    }
}

/// @function scr_level_up_close()
function scr_level_up_close() {
    scr_level_up_init();
    global.level_up.active = false;
}

/// @function scr_gain_experience(amount)
/// @description Начисляет опыт, повышает уровень при достижении порога,
///              открывает меню выбора улучшения.
function scr_gain_experience(_amount) {
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);

    if (!variable_instance_exists(_g, "experience")) _g.experience = 0;
    if (!variable_instance_exists(_g, "level"))      _g.level      = 1;
    if (!variable_instance_exists(_g, "exp_to_next")) _g.exp_to_next = 100;

    _g.experience += max(0, _amount);

    // Проверка повышения уровня (может быть несколько за раз)
    while (_g.experience >= _g.exp_to_next) {
        _g.experience -= _g.exp_to_next;
        _g.level++;
        _g.exp_to_next = round(_g.exp_to_next * 1.25);
        if (_g.exp_to_next < 10) _g.exp_to_next = 10;
        scr_level_up_open();
    }
}

/// @function scr_level_up_step()
/// @description Обработка ввода в меню (стрелки/мышь, подтверждение).
///              Вызывать в Step игрока, когда меню активно.
/// @returns {bool} — true, если меню закрылось (подтверждение)
function scr_level_up_step() {
    scr_level_up_init();
    if (!global.level_up.active) return false;

    var _lu = global.level_up;
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _cx = _gw * 0.5;
    var _cy = _gh * 0.5;

    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);

    // Навигация стрелками
    if (keyboard_check_pressed(vk_left))  _lu.choice = max(0, _lu.choice - 1);
    if (keyboard_check_pressed(vk_right)) _lu.choice = min(2, _lu.choice + 1);

    // Клик по карточкам выбора
    var _card_w = 180;
    var _card_h = 220;
    var _gap = 24;
    var _total_w = _card_w * 3 + _gap * 2;
    var _start_x = _cx - _total_w * 0.5;
    var _card_y = _cy - 40;

    for (var i = 0; i < 3; i++) {
        var _cxx = _start_x + i * (_card_w + _gap);
        if (point_in_rectangle(_mx, _my, _cxx, _card_y, _cxx + _card_w, _card_y + _card_h)) {
            _lu.choice = i;
        }
    }

    // Кнопка "Подтвердить"
    var _btn_w = 240;
    var _btn_h = 48;
    var _btn_x = _cx - _btn_w * 0.5;
    var _btn_y = _cy + 200;

    var _hover_btn = point_in_rectangle(_mx, _my, _btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h);
    var _confirm = keyboard_check_pressed(vk_enter) || (mouse_check_button_pressed(mb_left) && _hover_btn);

    if (_confirm) {
        scr_level_up_apply(_lu.choice);
        scr_level_up_close();
        return true;
    }

    return false;
}

/// @function scr_level_up_apply(choice)
/// @description Применяет выбранное улучшение к игроку.
/// @param {int} _choice — 0 сила (урон), 1 здоровье, 2 скорость
function scr_level_up_apply(_choice) {
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);

    // Прирост зависит от уровня: 3 + level
    var _lvl = variable_instance_exists(_g, "level") ? _g.level : 1;

    if (_choice == 0) {
        // Сила: +урон (постоянно)
        var _gain = 3 + _lvl;
        _g.base_damage += _gain;
        _g.damage       += _gain;
    } else if (_choice == 1) {
        // Здоровье: +max_hp (постоянно), и вылечить
        var _gain = 10 + _lvl * 5;
        _g.max_hp += _gain;
        _g.hp      = min(_g.max_hp, _g.hp + _gain);
    } else if (_choice == 2) {
        // Скорость: +move_speed (постоянно)
        var _gain = 0.1 + _lvl * 0.05;
        _g.base_move_speed += _gain;
        _g.move_speed      += _gain;
    }

    if (asset_get_index("scr_buff_apply_to_player") != -1) {
        // если есть функция пересчёта — вызвать (чтобы damage/move_speed пересчитались с учётом оружия/баффов)
        // но base_damage/base_move_speed уже увеличены — пересчёт не обязателен
    }
}

/// @function scr_level_up_draw()
/// @description Отрисовка меню повышения уровня в Draw GUI (поверх всего).
function scr_level_up_draw() {
    scr_level_up_init();
    if (!global.level_up.active) return;

    var _lu = global.level_up;
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _cx = _gw * 0.5;
    var _cy = _gh * 0.5;

    // Затемнение
    draw_set_color(c_black);
    draw_set_alpha(0.72);
    draw_rectangle(0, 0, _gw, _gh, false);
    draw_set_alpha(1);

    // Заголовок
    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(make_color_rgb(245, 220, 150));
    draw_text_transformed(_cx, _cy - 170, "Вы чувствуете прилив сил...", 1.4, 1.4, 0);
    draw_set_color(make_color_rgb(230, 220, 190));
    draw_text_transformed(_cx, _cy - 130, "куда его направить?", 1.2, 1.2, 0);

    // Карточки
    var _card_w = 180;
    var _card_h = 220;
    var _gap = 24;
    var _total_w = _card_w * 3 + _gap * 2;
    var _start_x = _cx - _total_w * 0.5;
    var _card_y = _cy - 40;

    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);

    var _names = ["Сила", "Здоровье", "Скорость"];
    var _sprites = [
        asset_get_index("spr_strenght"),
        asset_get_index("spr_health"),
        asset_get_index("spr_speed")
    ];

    for (var i = 0; i < 3; i++) {
        var _cxx = _start_x + i * (_card_w + _gap);
        var _is_sel = (i == _lu.choice);
        var _is_hov = point_in_rectangle(_mx, _my, _cxx, _card_y, _cxx + _card_w, _card_y + _card_h);

        draw_set_color(_is_sel ? make_color_rgb(62, 55, 42) : (_is_hov ? make_color_rgb(50, 50, 64) : make_color_rgb(34, 34, 42)));
        draw_rectangle(_cxx, _card_y, _cxx + _card_w, _card_y + _card_h, false);

        draw_set_color(_is_sel ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
        draw_rectangle(_cxx, _card_y, _cxx + _card_w, _card_y + _card_h, true);

        // Иконка
        var _spr = _sprites[i];
        if (_spr != -1) {
            var _sw = sprite_get_width(_spr);
            var _sh = sprite_get_height(_spr);
            var _sc = min(96 / max(1, _sw), 96 / max(1, _sh));
            var _ox = sprite_get_xoffset(_spr) * _sc;
            var _oy = sprite_get_yoffset(_spr) * _sc;
            var _dx = _cxx + _card_w * 0.5 - (_sw * _sc * 0.5) + _ox;
            var _dy = _card_y + 80 - (_sh * _sc * 0.5) + _oy;
            draw_sprite_ext(_spr, 0, _dx, _dy, _sc, _sc, 0, c_white, 1);
        } else {
            // Fallback: примитив
            draw_set_color(make_color_rgb(200, 170, 90));
            if (i == 0) draw_circle(_cxx + _card_w * 0.5, _card_y + 80, 32, false);
            else if (i == 1) draw_circle(_cxx + _card_w * 0.5, _card_y + 80, 32, false);
            else draw_rectangle(_cxx + _card_w * 0.5 - 28, _card_y + 54, _cxx + _card_w * 0.5 + 28, _card_y + 106, false);
        }

        // Название
        draw_set_font(fnt_ithaca);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(_is_sel ? c_white : make_color_rgb(200, 200, 210));
        draw_text(_cxx + _card_w * 0.5, _card_y + _card_h - 36, _names[i]);
    }

    // Кнопка "Подтвердить"
    var _btn_w = 240;
    var _btn_h = 48;
    var _btn_x = _cx - _btn_w * 0.5;
    var _btn_y = _cy + 200;

    var _hover_btn = point_in_rectangle(_mx, _my, _btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h);

    draw_set_color(_hover_btn ? make_color_rgb(62, 55, 42) : make_color_rgb(34, 34, 42));
    draw_rectangle(_btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h, false);
    draw_set_color(_hover_btn ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
    draw_rectangle(_btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h, true);

    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    scr_draw_text_outline(_btn_x + _btn_w * 0.5, _btn_y + _btn_h * 0.5, "Подтвердить", c_white, c_black);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_alpha(1);
}