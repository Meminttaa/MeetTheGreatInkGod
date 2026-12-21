/// @function scr_name_input_open()
/// @description Открывает окно ввода имени, если имя ещё не задано.
///              Вызывать один раз при старте игры (Create комнаты или obj_gawain).
function scr_name_input_open() {
    if (variable_global_exists("name_input") && global.name_input.active) return;

    global.name_input = {
        active: true,
        text: "",          // текущий введённый текст (до 2 символов)
        error: "",         // сообщение об ошибке (например, "Только буквы и дефис")
        error_timer: 0,    // сколько кадров показывать ошибку
        alpha: 0           // плавное появление
    };
}

/// @function scr_name_input_close()
/// @description Закрывает окно ввода имени.
function scr_name_input_close() {
    if (!variable_global_exists("name_input")) return;
    global.name_input.active = false;
}

/// @function scr_name_input_step()
/// @description Обработка ввода в окне имени. Вызывать в Step obj_gawain,
///              когда окно активно. Возвращает true, если имя подтверждено.
/// @returns {bool}
function scr_name_input_step() {
    if (!variable_global_exists("name_input") || !global.name_input.active) return false;

    var _ni = global.name_input;

    // Плавное появление
    _ni.alpha = lerp(_ni.alpha, 1, 0.1);
    if (_ni.alpha > 0.99) _ni.alpha = 1;

    // Таймер ошибки
    if (_ni.error_timer > 0) {
        _ni.error_timer--;
        if (_ni.error_timer <= 0) _ni.error = "";
    }

    // --- Ввод с клавиатуры ---
    // Собираем все только что нажатые печатные символы
    var _typed = keyboard_string;
    if (string_length(_typed) > 0) {
        // Обрабатываем по одному символу
        for (var i = 1; i <= string_length(_typed); i++) {
            var _ch = string_char_at(_typed, i);

            // Backspace не приходит через keyboard_string - обрабатываем отдельно ниже
            if (scr_player_name_is_valid_char(_ch)) {
                if (string_length(_ni.text) < 20) {
                    _ni.text += _ch;
                }
            } else {
                _ni.error = "Только буквы и дефис";
                _ni.error_timer = 90;
            }
        }
        keyboard_string = ""; // очищаем буфер
    }

    // Backspace - удалить последний символ
    if (keyboard_check_pressed(vk_backspace)) {
        if (string_length(_ni.text) > 0) {
            _ni.text = string_copy(_ni.text, 1, string_length(_ni.text) - 1);
        }
    }

    // Enter - подтвердить
    if (keyboard_check_pressed(vk_enter)) {
        if (scr_player_name_set(_ni.text)) {
            scr_name_input_close();
            return true;
        } else {
            _ni.error = "Как вас зовут, о, герой?";
            _ni.error_timer = 90;
        }
    }

    // --- Кнопка «Подтвердить» мышью ---
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _cx = _gw * 0.5;
    var _cy = _gh * 0.5;

    var _btn_w = 200;
    var _btn_h = 44;
    var _btn_x = _cx - _btn_w * 0.5;
    var _btn_y = _cy + 80;

    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);

    if (mouse_check_button_pressed(mb_left)) {
        if (_mx >= _btn_x && _mx <= _btn_x + _btn_w && _my >= _btn_y && _my <= _btn_y + _btn_h) {
            if (scr_player_name_set(_ni.text)) {
                scr_name_input_close();
                return true;
            } else {
                _ni.error = "Как вас зовут, о, герой?";
                _ni.error_timer = 90;
            }
        }
    }

    return false;
}

/// @function scr_name_input_draw()
/// @description Отрисовка окна ввода имени. Вызывать в Draw GUI obj_gawain
///              в самом конце (поверх всего, включая туториал).
function scr_name_input_draw() {
    if (!variable_global_exists("name_input") || !global.name_input.active) return;

    var _ni = global.name_input;
    var _a = _ni.alpha;

    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _cx = _gw * 0.5;
    var _cy = _gh * 0.5;

    // --- Затемнение фона ---
    draw_set_color(c_black);
    draw_set_alpha(0.78 * _a);
    draw_rectangle(0, 0, _gw, _gh, false);
    draw_set_alpha(1);

    // --- Панель ---
    var _pw = 520;
    var _ph = 260;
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

    draw_set_alpha(_a);
    draw_set_color(_col_gold);
    draw_text(_cx, _py + 40, "Как тебя зовут, странник?");

    draw_set_color(_col_text);
    draw_text(_cx, _py + 72, "Введи имя (до 20 символов)");

    // --- Поле ввода ---
    var _field_w = 200;
    var _field_h = 48;
    var _field_x = _cx - _field_w * 0.5;
    var _field_y = _py + 110;

    draw_set_color(make_color_rgb(40, 36, 30));
    draw_rectangle(_field_x, _field_y, _field_x + _field_w, _field_y + _field_h, false);
    draw_set_color(make_color_rgb(200, 170, 90));
    draw_rectangle(_field_x, _field_y, _field_x + _field_w, _field_y + _field_h, true);

    // Текст в поле + курсор (мигающий)
    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);

    var _cursor_visible = (current_time mod 1000 < 500);
    var _display_text = _ni.text + (_cursor_visible ? "_" : "");

    if (string_length(_ni.text) == 0 && !_cursor_visible) {
        draw_set_color(make_color_rgb(120, 120, 130));
        draw_text(_field_x + 12, _field_y + _field_h * 0.5, "_");
    } else {
        draw_set_color(_col_text);
        draw_text(_field_x + 12, _field_y + _field_h * 0.5, _display_text);
    }

    // --- Ошибка ---
    if (_ni.error != "" && _ni.error_timer > 0) {
        draw_set_halign(fa_center);
        draw_set_color(make_color_rgb(230, 90, 90));
        draw_text(_cx, _field_y + _field_h + 22, _ni.error);
    }

    // --- Кнопка «Подтвердить» ---
    var _btn_w = 200;
    var _btn_h = 44;
    var _btn_x = _cx - _btn_w * 0.5;
    var _btn_y = _cy + 80;

    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);
    var _hover = (_mx >= _btn_x && _mx <= _btn_x + _btn_w && _my >= _btn_y && _my <= _btn_y + _btn_h);

    draw_set_color(_hover ? make_color_rgb(90, 70, 40) : make_color_rgb(52, 48, 38));
    draw_rectangle(_btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h, false);
    draw_set_color(_hover ? make_color_rgb(255, 225, 120) : make_color_rgb(168, 115, 68));
    draw_rectangle(_btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h, true);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    scr_draw_text_outline(_btn_x + _btn_w * 0.5, _btn_y + _btn_h * 0.5, "Подтвердить (Enter)", _col_text, _col_dark);

    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}