scr_music_step();
// ============================================================================
// obj_main_menu :: Step
// ============================================================================
alpha = lerp(alpha, 1, 0.08);
if (alpha > 0.99) alpha = 1;

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _cx = _gw * 0.5;
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);

// Общие размеры кнопок (согласованы с Draw GUI)
var _btn_w = 360;
var _btn_h = 52;
var _gap   = 12;

// ============================================================================
// РЕЖИМ ГЛАВНОГО МЕНЮ
// ============================================================================
if (menu_state == "main") {
    var _start_y = _gh * 0.5 - 10;

    // Клавиатура
    if (keyboard_check_pressed(vk_up))   selected = max(0, selected - 1);
    if (keyboard_check_pressed(vk_down)) selected = min(array_length(main_items) - 1, selected + 1);

    // Мышь
    for (var i = 0; i < array_length(main_items); i++) {
        var _by = _start_y + i * (_btn_h + _gap);
        if (point_in_rectangle(_mx, _my, _cx - _btn_w * 0.5, _by, _cx + _btn_w * 0.5, _by + _btn_h)) {
            selected = i;
        }
    }

    // Подтверждение
    var _confirm = keyboard_check_pressed(vk_enter);
    if (mouse_check_button_pressed(mb_left)) {
        var _by = _start_y + selected * (_btn_h + _gap);
        if (point_in_rectangle(_mx, _my, _cx - _btn_w * 0.5, _by, _cx + _btn_w * 0.5, _by + _btn_h)) {
            _confirm = true;
        }
    }

    if (_confirm) {
        switch (selected) {
            case 0: // Новая игра
                global.player_name = "";
                if (variable_global_exists("tutorial"))     global.tutorial     = undefined;
                if (variable_global_exists("buffs"))        global.buffs        = [];
                if (variable_global_exists("death_screen")) global.death_screen.active = false;
                room_goto(rm_intro);
                break;
            case 1: // Продолжить (заглушка)
                // TODO: загрузка сохранения
                break;
            case 2: // Настройки
                menu_state = "settings";
                selected = 0;
                slider_drag = -1;
                break;
            case 3: // Выход
                game_end();
                break;
        }
    }
}

// ============================================================================
// РЕЖИМ НАСТРОЕК
// ============================================================================
else if (menu_state == "settings") {
    var _s = global.settings;
    var _row_w = 460;
    var _row_h = 48;
    var _row_gap = 10;
    var _rows = array_length(settings_items);
    var _total_h = _rows * _row_h + (_rows - 1) * _row_gap;
    var _start_y = _gh * 0.5 - _total_h * 0.5 + 20; // ниже заголовка

    // Клавиатура: выбор
    if (keyboard_check_pressed(vk_up))   selected = max(0, selected - 1);
    if (keyboard_check_pressed(vk_down)) selected = min(_rows - 1, selected + 1);

    // Клавиатура: изменение значения (←/→)
    var _delta = 0;
    if (keyboard_check_pressed(vk_left))  _delta = -1;
    if (keyboard_check_pressed(vk_right)) _delta = +1;

    // Мышь: наведение
    var _hover_row = -1;
    for (var i = 0; i < _rows; i++) {
        var _ry = _start_y + i * (_row_h + _row_gap);
        if (point_in_rectangle(_mx, _my, _cx - _row_w * 0.5, _ry, _cx + _row_w * 0.5, _ry + _row_h)) {
            _hover_row = i;
        }
    }
    if (_hover_row != -1) selected = _hover_row;

    // Применение изменения по клавиатуре
    if (_delta != 0) {
        scr_settings_change(selected, _delta);
    }

    // Мышь: клик по строке / ползунку
    if (mouse_check_button_pressed(mb_left)) {
        if (_hover_row != -1) {
            // Ползунок: если клик в правой части строки (шкала)
            var _ry = _start_y + _hover_row * (_row_h + _row_gap);
            var _bar_x = _cx + 20;              // начало шкалы
            var _bar_w = _row_w * 0.5 - 30;     // ширина шкалы
            if (_hover_row <= 2) {
                // ползунок (0..2)
                if (point_in_rectangle(_mx, _my, _bar_x, _ry, _bar_x + _bar_w, _ry + _row_h)) {
                    slider_drag = _hover_row;
                }
            } else if (_hover_row == 3 || _hover_row == 4) {
                // тумблеры: клик по строке переключает
                scr_settings_change(_hover_row, 1);
            } else if (_hover_row == 5) {
                // Назад
                menu_state = "main";
                selected = 2; // курсор на «Настройки»
                slider_drag = -1;
            }
        }
    }

    // Перетаскивание ползунка
    if (slider_drag != -1) {
        if (!mouse_check_button(mb_left)) {
            slider_drag = -1;
        } else {
            var _bar_x = _cx + 20;
            var _bar_w = _row_w * 0.5 - 30;
            var _val = clamp((_mx - _bar_x) / _bar_w, 0, 1);
            scr_settings_set_slider(slider_drag, _val);
        }
    }

    // Esc — назад
    if (keyboard_check_pressed(vk_escape)) {
        menu_state = "main";
        selected = 2;
        slider_drag = -1;
    }
}