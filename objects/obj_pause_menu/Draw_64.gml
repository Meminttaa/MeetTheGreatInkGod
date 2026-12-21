var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _panel_w = _gw * 0.5;
var _panel_x = lerp(_gw, _gw - _panel_w, slide_t);
var _panel_y = 0;

// Затемнение фона
draw_set_alpha(0.45 * slide_t);
draw_set_color(c_black);
draw_rectangle(0, 0, _gw, _gh, false);

// Панель
draw_set_alpha(0.96 * slide_t);
draw_set_color(make_color_rgb(28, 22, 18));
draw_rectangle(_panel_x, 0, _gw, _gh, false);

// Рамка
draw_set_alpha(1 * slide_t);
draw_set_color(make_color_rgb(170, 130, 75));
draw_rectangle(_panel_x, 0, _gw, _gh, true);
draw_rectangle(_panel_x + 6, 6, _gw - 6, _gh - 6, true);

// Заголовок
draw_set_font(fnt_ithaca);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(make_color_rgb(230, 200, 140));
draw_text(_panel_x + _panel_w * 0.5, _gh * 0.16, "ПАУЗА");

// Пункты
var _item_h = 56;
var _list_y = _gh * 0.35;

for (var i = 0; i < array_length(menu_items); i++) {
    var _iy = _list_y + i * _item_h;
    var _cx = _panel_x + _panel_w * 0.5;
    var _is_sel = (i == selected);

    if (_is_sel) {
        draw_set_color(make_color_rgb(90, 65, 40));
        draw_rectangle(_panel_x + 50, _iy - 8, _gw - 50, _iy + 40, false);
        draw_set_color(make_color_rgb(220, 180, 100));
        draw_rectangle(_panel_x + 50, _iy - 8, _gw - 50, _iy + 40, true);
    }

    draw_set_font(_is_sel ? fnt_ithaca : fnt_ithaca_small);
    draw_set_color(_is_sel ? make_color_rgb(255, 235, 180) : make_color_rgb(200, 180, 150));
    draw_text(_cx, _iy + 16, menu_items[i]);
}

if (save_msg_timer > 0) {
    draw_set_font(fnt_ithaca_small);
    draw_set_color(make_color_rgb(120, 220, 120));
    draw_text(_panel_x + _panel_w * 0.5, _gh - 70, "Игра сохранена!");
}

draw_set_font(fnt_ithaca_small);
draw_set_color(make_color_rgb(170, 150, 120));
draw_text(_panel_x + _panel_w * 0.5, _gh - 30, "W/S или мышь — выбор | Enter/ЛКМ — выбрать | Esc — продолжить");

draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);