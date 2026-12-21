/// @function scr_death_screen_open()
/// @description Открывает экран смерти. Выбирает случайную фэнтези-фразу.
///              Вызывать один раз в момент смерти игрока (is_dead && !death_screen_shown).
function scr_death_screen_open() {
    if (variable_global_exists("death_screen") && global.death_screen.active) return;

    // Случайная фэнтези-фраза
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
        alpha: 0,          // плавное появление затемнения
        chosen: -1         // -1 = ещё не выбрано, 1 = возродиться, 2 = уйти
    };
}

/// @function scr_death_screen_close()
/// @description Закрывает экран смерти.
function scr_death_screen_close() {
    if (!variable_global_exists("death_screen")) return;
    global.death_screen.active = false;
    global.death_screen.chosen = -1;
}

/// @function scr_death_screen_step()
/// @description Обработка ввода на экране смерти.
///              Вызывать в Step obj_gawain, когда экран активен.
///              Возвращает: 0 = ничего, 1 = возродиться, 2 = уйти.
/// @returns {int}
function scr_death_screen_step() {
    if (!variable_global_exists("death_screen") || !global.death_screen.active) return 0;

    var _ds = global.death_screen;

    // Плавное появление
    _ds.alpha = lerp(_ds.alpha, 1, 0.08);
    if (_ds.alpha > 0.99) _ds.alpha = 1;

    // Клавиши 1 / 2
    if (keyboard_check_pressed(ord("1"))) {
        _ds.chosen = 1;
        return 1;
    }
    if (keyboard_check_pressed(ord("2"))) {
        _ds.chosen = 2;
        return 2;
    }

    // Мышь: две кнопки внизу экрана
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);

    var _btn_w = 200;
    var _btn_h = 44;
    var _btn_y = _gh * 0.5 + 150;

    var _btn1_x = _gw * 0.5 - _btn_w - 20;
    var _btn2_x = _gw * 0.5 + 20;

    if (mouse_check_button_pressed(mb_left)) {
        if (_mx >= _btn1_x && _mx <= _btn1_x + _btn_w && _my >= _btn_y && _my <= _btn_y + _btn_h) {
            _ds.chosen = 1;
            return 1;
        }
        if (_mx >= _btn2_x && _mx <= _btn2_x + _btn_w && _my >= _btn_y && _my <= _btn_y + _btn_h) {
            _ds.chosen = 2;
            return 2;
        }
    }

    return 0;
}

/// @function scr_death_screen_draw()
/// @description Отрисовка экрана смерти. Вызывать в Draw GUI obj_gawain
///              ПОСЛЕ всего (включая Dev-панель) - это самый верхний слой.
function scr_death_screen_draw() {
    if (!variable_global_exists("death_screen") || !global.death_screen.active) return;

    var _ds = global.death_screen;
    var _a = _ds.alpha;

    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _cx = _gw * 0.5;
    var _cy = _gh * 0.5;

    // --- Затемнение фона ---
    draw_set_color(c_black);
    draw_set_alpha(0.78 * _a);
    draw_rectangle(0, 0, _gw, _gh, false);
    draw_set_alpha(1);

    // --- Панель по центру ---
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

    // --- Текст ---
    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    var _col_text = make_color_rgb(252, 244, 230);
    var _col_gold = make_color_rgb(255, 230, 140);
    var _col_dark = make_color_rgb(40, 22, 12);

    var _ty = _py + 56;

    // Рандомная фраза
    draw_set_alpha(_a);
    draw_set_color(_col_gold);
    draw_text_ext(_cx, _ty, _ds.phrase, 20, _pw - 60);
    _ty += 64;

    // «Сегодня пал...»
    draw_set_color(_col_text);
    draw_text(_cx, _ty, "Сегодня пал...");
    _ty += 34;

    // «...ИМЯ: уровень N»
    var _name = scr_player_name_get();
    var _lvl  = variable_instance_exists(obj_gawain, "level") ? obj_gawain.level : 1;
    draw_set_color(_col_gold);
    draw_text(_cx, _ty, "..." + _name + ": уровень " + string(_lvl));
    _ty += 44;

    // Вопрос
    draw_set_color(_col_text);
    draw_text(_cx, _ty, "Желает ли он вернуться в этот мир вновь?");
    _ty += 54;

    // --- Кнопки ---
    var _btn_w = 200;
    var _btn_h = 44;
    var _btn_y = _cy + 150;
    var _btn1_x = _cx - _btn_w - 20;
    var _btn2_x = _cx + 20;

    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);

    var _hover1 = (_mx >= _btn1_x && _mx <= _btn1_x + _btn_w && _my >= _btn_y && _my <= _btn_y + _btn_h);
    var _hover2 = (_mx >= _btn2_x && _mx <= _btn2_x + _btn_w && _my >= _btn_y && _my <= _btn_y + _btn_h);

    draw_set_alpha(_a);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    // Кнопка 1
    draw_set_color(_hover1 ? make_color_rgb(90, 70, 40) : make_color_rgb(52, 48, 38));
    draw_rectangle(_btn1_x, _btn_y, _btn1_x + _btn_w, _btn_y + _btn_h, false);
    draw_set_color(_hover1 ? make_color_rgb(255, 225, 120) : make_color_rgb(168, 115, 68));
    draw_rectangle(_btn1_x, _btn_y, _btn1_x + _btn_w, _btn_y + _btn_h, true);
    scr_draw_text_outline(_btn1_x + _btn_w * 0.5, _btn_y + _btn_h * 0.5, "Возродиться", _col_text, _col_dark);

    // Кнопка 2
    draw_set_color(_hover2 ? make_color_rgb(90, 70, 40) : make_color_rgb(52, 48, 38));
    draw_rectangle(_btn2_x, _btn_y, _btn2_x + _btn_w, _btn_y + _btn_h, false);
    draw_set_color(_hover2 ? make_color_rgb(255, 225, 120) : make_color_rgb(168, 115, 68));
    draw_rectangle(_btn2_x, _btn_y, _btn2_x + _btn_w, _btn_y + _btn_h, true);
    scr_draw_text_outline(_btn2_x + _btn_w * 0.5, _btn_y + _btn_h * 0.5, "Уйти", _col_text, _col_dark);

    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}