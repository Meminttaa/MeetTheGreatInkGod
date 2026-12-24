/// @function scr_death_screen_open()
/// @description Открывает экран смерти. Выбирает случайную фэнтези-фразу.
function scr_death_screen_open() {
    if (variable_global_exists("death_screen") && global.death_screen.active) return;

    var _phrases = [
        "Сами небеса плачут над смертью великого воина...",
        "Ветер уносит последний вздох, а колокола замолкают в скорби...",
        "Земля приняла тебя, но память о подвигах не умрёт...",
        "Свеча твоей жизни угасла, но искра ещё тлеет во тьме...",
        "Тени сомкнулись над тобой, но рассвет ещё не наступил...",
        "Древние боги отвернулись, но судьба даёт второй шанс...",
        "Твой путь прерван, но не окончен - впереди ещё одна заря..."
    ];
    var _idx = irandom(array_length(_phrases) - 1);

    global.death_screen = {
        active: true,
        phrase: _phrases[_idx],
        alpha: 0,
        chosen: -1
    };
}

/// @function scr_death_screen_close()
function scr_death_screen_close() {
    if (!variable_global_exists("death_screen")) return;
    global.death_screen.active = false;
    global.death_screen.chosen = -1;
}

/// @function scr_death_screen_get_buttons()
/// @description Возвращает геометрию кнопок (используется и в Step, и в Draw).
function scr_death_screen_get_buttons() {
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _cx = _gw * 0.5;
    var _cy = _gh * 0.5;
    var _btn_w = 200;
    var _btn_h = 44;
    var _btn_y = _cy + 150;
    var _btn1_x = _cx - _btn_w - 20;
    var _btn2_x = _cx + 20;
    return {
        w: _btn_w, h: _btn_h, y: _btn_y,
        x1: _btn1_x, x2: _btn2_x,
        cx: _cx, cy: _cy, gw: _gw, gh: _gh
    };
}

/// @function scr_death_screen_step()
/// @returns {int} 0 = ничего, 1 = возродиться, 2 = уйти
function scr_death_screen_step() {
    if (!variable_global_exists("death_screen") || !global.death_screen.active) return 0;

    var _ds = global.death_screen;

    _ds.alpha = lerp(_ds.alpha, 1, 0.08);
    if (_ds.alpha > 0.99) _ds.alpha = 1;

    if (keyboard_check_pressed(ord("1"))) { _ds.chosen = 1; return 1; }
    if (keyboard_check_pressed(ord("2"))) { _ds.chosen = 2; return 2; }

    var _b = scr_death_screen_get_buttons();
    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);

    if (mouse_check_button_pressed(mb_left)) {
        if (point_in_rectangle(_mx, _my, _b.x1, _b.y, _b.x1 + _b.w, _b.y + _b.h)) {
            _ds.chosen = 1; return 1;
        }
        if (point_in_rectangle(_mx, _my, _b.x2, _b.y, _b.x2 + _b.w, _b.y + _b.h)) {
            _ds.chosen = 2; return 2;
        }
    }

    return 0;
}

/// @function scr_death_screen_draw()
function scr_death_screen_draw() {
    if (!variable_global_exists("death_screen") || !global.death_screen.active) return;

    var _ds = global.death_screen;
    var _a = _ds.alpha;

    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _cx = _gw * 0.5;
    var _cy = _gh * 0.5;

    // Затемнение
    draw_set_color(c_black);
    draw_set_alpha(0.78 * _a);
    draw_rectangle(0, 0, _gw, _gh, false);
    draw_set_alpha(1);

    // Панель
    var _pw = 720;
    var _ph = 340;
    var _px = _cx - _pw * 0.5;
    var _py = _cy - _ph * 0.5;

    draw_set_color(make_color_rgb(24, 20, 16));
    draw_set_alpha(0.94 * _a);
    draw_rectangle(_px, _py, _px + _pw, _py + _ph, false);
    draw_set_alpha(1);

    draw_set_color(make_color_rgb(168, 115, 68));
    draw_set_alpha(0.9 * _a);
    draw_rectangle(_px, _py, _px + _pw, _py + _ph, true);
    draw_rectangle(_px + 2, _py + 2, _px + _pw - 2, _py + _ph - 2, true);
    draw_set_alpha(1);

    // Текст
    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    var _col_text = make_color_rgb(252, 244, 230);
    var _col_gold = make_color_rgb(255, 230, 140);

    var _ty = _py + 56;

    draw_set_alpha(_a);
    draw_set_color(_col_gold);
    draw_text_ext(_cx, _ty, _ds.phrase, 20, _pw - 60);
    _ty += 64;

    draw_set_color(_col_text);
    draw_text(_cx, _ty, "Сегодня пал...");
    _ty += 34;

    // Имя и уровень — безопасно
    var _name = "";
    if (variable_global_exists("player_name")) {
        _name = string(global.player_name);
    }
    if (_name == "") _name = "Безымянный";

    var _lvl = 1;
    if (instance_exists(obj_gawain)) {
        var _g = instance_find(obj_gawain, 0);
        if (variable_instance_exists(_g, "level")) _lvl = _g.level;
    }

    draw_set_color(_col_gold);
    draw_text(_cx, _ty, "..." + _name + ": уровень " + string(_lvl));
    _ty += 44;

    draw_set_color(_col_text);
    draw_text(_cx, _ty, "Желает ли он вернуться в этот мир вновь?");
    _ty += 54;

    // Кнопки
    var _b = scr_death_screen_get_buttons();
    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);

    var _hover1 = point_in_rectangle(_mx, _my, _b.x1, _b.y, _b.x1 + _b.w, _b.y + _b.h);
    var _hover2 = point_in_rectangle(_mx, _my, _b.x2, _b.y, _b.x2 + _b.w, _b.y + _b.h);

    draw_set_alpha(_a);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    // Кнопка 1
    draw_set_color(_hover1 ? make_color_rgb(90, 70, 40) : make_color_rgb(52, 48, 38));
    draw_rectangle(_b.x1, _b.y, _b.x1 + _b.w, _b.y + _b.h, false);
    draw_set_color(_hover1 ? make_color_rgb(255, 225, 120) : make_color_rgb(168, 115, 68));
    draw_rectangle(_b.x1, _b.y, _b.x1 + _b.w, _b.y + _b.h, true);
    draw_set_color(_col_text);
    draw_text(_b.x1 + _b.w * 0.5, _b.y + _b.h * 0.5, "Возродиться");

    // Кнопка 2
    draw_set_color(_hover2 ? make_color_rgb(90, 70, 40) : make_color_rgb(52, 48, 38));
    draw_rectangle(_b.x2, _b.y, _b.x2 + _b.w, _b.y + _b.h, false);
    draw_set_color(_hover2 ? make_color_rgb(255, 225, 120) : make_color_rgb(168, 115, 68));
    draw_rectangle(_b.x2, _b.y, _b.x2 + _b.w, _b.y + _b.h, true);
    draw_set_color(_col_text);
    draw_text(_b.x2 + _b.w * 0.5, _b.y + _b.h * 0.5, "Уйти");

    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}