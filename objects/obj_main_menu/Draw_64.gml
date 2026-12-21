// ============================================================================
// obj_main_menu :: Draw GUI
// ============================================================================
var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _cx = _gw * 0.5;
var _a  = alpha;
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);

// Фон: тёмный полупрозрачный (бэкграунд комнаты просвечивает)
draw_set_color(make_color_rgb(18, 16, 14));
draw_set_alpha(0.55);
draw_rectangle(0, 0, _gw, _gh, false);
draw_set_alpha(1);

// Декоративная рамка по краям
draw_set_color(make_color_rgb(95, 88, 72));
draw_rectangle(12, 12, _gw - 12, _gh - 12, true);

// Общие размеры
var _btn_w = 360;
var _btn_h = 52;
var _gap   = 12;

// ============================================================================
// ГЛАВНОЕ МЕНЮ
// ============================================================================
if (menu_state == "main") {
    // Заголовок
    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    draw_set_color(make_color_rgb(245, 215, 120));
    draw_set_alpha(_a);
    draw_text_transformed(_cx, _gh * 0.24, "MEET THE GREAT INK GOD", 2.2, 2.2, 0);

    draw_set_color(make_color_rgb(190, 180, 160));
    draw_text_transformed(_cx, _gh * 0.24 + 52, ". . .", 1.2, 1.2, 0);

    // Кнопки
    var _start_y = _gh * 0.5 - 10;
    for (var i = 0; i < array_length(main_items); i++) {
        var _bx = _cx - _btn_w * 0.5;
        var _by = _start_y + i * (_btn_h + _gap);
        var _is_sel = (i == selected);
        var _is_hov = point_in_rectangle(_mx, _my, _bx, _by, _bx + _btn_w, _by + _btn_h);

        draw_set_color((_is_sel || _is_hov) ? make_color_rgb(62, 55, 42) : make_color_rgb(34, 34, 42));
        draw_rectangle(_bx, _by, _bx + _btn_w, _by + _btn_h, false);

        draw_set_color((_is_sel || _is_hov) ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
        draw_rectangle(_bx, _by, _bx + _btn_w, _by + _btn_h, true);

        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        scr_draw_text_outline(_cx, _by + _btn_h * 0.5, main_items[i],
            (_is_sel || _is_hov) ? c_white : make_color_rgb(200, 200, 210),
            make_color_rgb(20, 16, 12));
    }

    // Подсказка
    draw_set_font(fnt_ithaca_small);
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    draw_set_color(make_color_rgb(150, 150, 160));
    draw_set_alpha(_a * 0.8);
    draw_text(_cx, _gh - 28, "Стрелки / мышь — выбор, Enter / ЛКМ — подтвердить");
    draw_set_alpha(1);
}

// ============================================================================
// НАСТРОЙКИ
// ============================================================================
else if (menu_state == "settings") {
    var _s = global.settings;

    // Заголовок
    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(make_color_rgb(245, 215, 120));
    draw_set_alpha(_a);
    draw_text_transformed(_cx, _gh * 0.14, "НАСТРОЙКИ", 1.8, 1.8, 0);
    draw_set_alpha(1);

    // Строки
    var _row_w = 460;
    var _row_h = 48;
    var _row_gap = 10;
    var _rows = array_length(settings_items);
    var _total_h = _rows * _row_h + (_rows - 1) * _row_gap;
    var _start_y = _gh * 0.5 - _total_h * 0.5 + 20;

    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);

    for (var i = 0; i < _rows; i++) {
        var _rx = _cx - _row_w * 0.5;
        var _ry = _start_y + i * (_row_h + _row_gap);
        var _is_sel = (i == selected);
        var _is_hov = point_in_rectangle(_mx, _my, _rx, _ry, _rx + _row_w, _ry + _row_h);

        // Фон строки
        draw_set_color((_is_sel || _is_hov) ? make_color_rgb(52, 48, 38) : make_color_rgb(30, 30, 38));
        draw_rectangle(_rx, _ry, _rx + _row_w, _ry + _row_h, false);

        // Рамка
        draw_set_color((_is_sel || _is_hov) ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
        draw_rectangle(_rx, _ry, _rx + _row_w, _ry + _row_h, true);

        // Название пункта
        draw_set_halign(fa_left);
        draw_set_valign(fa_middle);
        draw_set_color((_is_sel || _is_hov) ? c_white : make_color_rgb(200, 200, 210));
        draw_text(_rx + 16, _ry + _row_h * 0.5, settings_items[i]);

        // Значение справа
        if (i <= 2) {
            // Ползунок (0..2)
            var _val = (i == 0) ? _s.master_volume : ((i == 1) ? _s.sfx_volume : _s.music_volume);
            var _bar_x = _cx + 20;
            var _bar_w = _row_w * 0.5 - 30;
            var _bar_y = _ry + _row_h * 0.5;
            var _bar_h = 10;

            // Фон шкалы
            draw_set_color(make_color_rgb(20, 20, 28));
            draw_rectangle(_bar_x, _bar_y - _bar_h * 0.5, _bar_x + _bar_w, _bar_y + _bar_h * 0.5, false);

            // Заполнение
            draw_set_color(make_color_rgb(200, 170, 90));
            draw_rectangle(_bar_x, _bar_y - _bar_h * 0.5, _bar_x + _bar_w * _val, _bar_y + _bar_h * 0.5, false);

            // Бегунок
            var _knob_x = _bar_x + _bar_w * _val;
            draw_set_color(c_white);
            draw_rectangle(_knob_x - 4, _bar_y - _bar_h, _knob_x + 4, _bar_y + _bar_h, false);

            // Процент
            draw_set_halign(fa_right);
            draw_set_color(c_white);
            draw_text(_bar_x + _bar_w + 44, _bar_y, string(round(_val * 100)) + "%");
            draw_set_halign(fa_left);
        }
        else if (i == 3) {
            // Тумблер звука
            var _on = !_s.mute_all;
            var _bx = _cx + _row_w * 0.5 - 100;
            var _by = _ry + _row_h * 0.5 - 12;
            var _bw = 80;
            var _bh = 24;

            draw_set_color(_on ? make_color_rgb(60, 120, 60) : make_color_rgb(80, 40, 40));
            draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, false);
            draw_set_color(_on ? make_color_rgb(120, 200, 120) : make_color_rgb(160, 80, 80));
            draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, true);

            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);
            draw_set_color(c_white);
            draw_text(_bx + _bw * 0.5, _by + _bh * 0.5, _on ? "ВКЛ" : "ВЫКЛ");
            draw_set_halign(fa_left);
        }
        else if (i == 4) {
            // Тумблер мини-карты
            var _on = _s.show_minimap;
            var _bx = _cx + _row_w * 0.5 - 100;
            var _by = _ry + _row_h * 0.5 - 12;
            var _bw = 80;
            var _bh = 24;

            draw_set_color(_on ? make_color_rgb(60, 120, 60) : make_color_rgb(80, 40, 40));
            draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, false);
            draw_set_color(_on ? make_color_rgb(120, 200, 120) : make_color_rgb(160, 80, 80));
            draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, true);

            draw_set_halign(fa_center);
            draw_set_valign(fa_middle);
            draw_set_color(c_white);
            draw_text(_bx + _bw * 0.5, _by + _bh * 0.5, _on ? "ВКЛ" : "ВЫКЛ");
            draw_set_halign(fa_left);
        }
    }

    // Подсказка
    draw_set_font(fnt_ithaca_small);
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    draw_set_color(make_color_rgb(150, 150, 160));
    draw_set_alpha(_a * 0.8);
    draw_text(_cx, _gh - 28, "Стрелки — выбор/изменение, ЛКМ — перетащить/переключить, Esc — назад");
    draw_set_alpha(1);
}

// Сброс
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);