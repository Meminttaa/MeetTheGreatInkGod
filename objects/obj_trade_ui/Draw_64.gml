// ============================================================================
// obj_trade_ui :: Draw GUI
// ============================================================================
if (!variable_global_exists("trade") || !global.trade.active) exit;
if (!instance_exists(obj_gawain)) exit;

var _g = instance_find(obj_gawain, 0);

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _cx = _gw * 0.5;
var _cy = _gh * 0.5;

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);

var _pw = 720;
var _ph = 480;
var _px = _cx - _pw * 0.5;
var _py = _cy - _ph * 0.5;

// Затемнение
draw_set_color(c_black);
draw_set_alpha(0.72);
draw_rectangle(0, 0, _gw, _gh, false);
draw_set_alpha(1);

// Панель
draw_set_color(make_color_rgb(24, 20, 16));
draw_set_alpha(0.96);
draw_rectangle(_px, _py, _px + _pw, _py + _ph, false);
draw_set_alpha(1);

draw_set_color(make_color_rgb(168, 115, 68));
draw_rectangle(_px, _py, _px + _pw, _py + _ph, true);

// Заголовок
draw_set_font(fnt_ithaca);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(make_color_rgb(245, 215, 120));
draw_text(_cx, _py + 20, global.trade.is_suspicious ? "Подозрительный торговец" : "Торговец");

// Вкладки
var _tab_w = 200;
var _tab_h = 40;
var _tab_y = _py + 40;
var _tab1_x = _cx - _tab_w - 10;
var _tab2_x = _cx + 10;

var _tabs = ["Купить", "Продать"];
for (var t = 0; t < 2; t++) {
    var _tx = (t == 0) ? _tab1_x : _tab2_x;
    var _active = (tab == t);
    var _hov = point_in_rectangle(_mx, _my, _tx, _tab_y, _tx + _tab_w, _tab_y + _tab_h);

    draw_set_color(_active ? make_color_rgb(62, 55, 42) : (_hov ? make_color_rgb(50, 50, 64) : make_color_rgb(34, 34, 42)));
    draw_rectangle(_tx, _tab_y, _tx + _tab_w, _tab_y + _tab_h, false);
    draw_set_color(_active ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
    draw_rectangle(_tx, _tab_y, _tx + _tab_w, _tab_y + _tab_h, true);

    draw_set_color(_active ? c_white : make_color_rgb(200, 200, 210));
    draw_text(_tx + _tab_w * 0.5, _tab_y + _tab_h * 0.5, _tabs[t]);
}

// --- Список ---
var _row_h = 44;
var _list_x = _px + 40;
var _list_y = _py + 110;
var _list_w = _pw - 80;

if (tab == 0) {
    // Купить
    var _stock = global.trade.stock;
    var _n = array_length(_stock);
    if (_n == 0) {
        draw_set_color(make_color_rgb(150, 150, 160));
        draw_text(_cx, _cy, "Товаров нет");
    } else {
        for (var i = 0; i < _n; i++) {
            var _it = _stock[i];
            var _ry = _list_y + i * (_row_h + 4);
            var _is_sel = (i == selected);
            var _hov = point_in_rectangle(_mx, _my, _list_x, _ry, _list_x + _list_w, _ry + _row_h);

            draw_set_color(_is_sel ? make_color_rgb(56, 50, 38) : (_hov ? make_color_rgb(46, 44, 54) : make_color_rgb(34, 34, 42)));
            draw_rectangle(_list_x, _ry, _list_x + _list_w, _ry + _row_h, false);
            draw_set_color(_is_sel ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
            draw_rectangle(_list_x, _ry, _list_x + _list_w, _ry + _row_h, true);

            // Иконка
            if (_it.sprite != -1) {
                var _sw = sprite_get_width(_it.sprite);
                var _sh = sprite_get_height(_it.sprite);
                var _sc = min(32 / max(1, _sw), 32 / max(1, _sh));
                var _ox = sprite_get_xoffset(_it.sprite) * _sc;
                var _oy = sprite_get_yoffset(_it.sprite) * _sc;
                var _dx = _list_x + 24 - (_sw * _sc * 0.5) + _ox;
                var _dy = _ry + _row_h * 0.5 - (_sh * _sc * 0.5) + _oy;
                draw_sprite_ext(_it.sprite, 0, _dx, _dy, _sc, _sc, 0, c_white, 1);
            }

            // Название
            draw_set_font(fnt_ithaca);
            draw_set_halign(fa_left);
            draw_set_valign(fa_middle);
            draw_set_color(_is_sel ? c_white : make_color_rgb(200, 200, 210));
            draw_text(_list_x + 52, _ry + _row_h * 0.5, _it.name);

            // Цена
            draw_set_halign(fa_right);
            if (global.trade.is_suspicious) {
                draw_set_color(make_color_rgb(220, 90, 90));
                draw_text(_list_x + _list_w - 12, _ry + _row_h * 0.5, string(_it.price) + " HP");
            } else {
                draw_set_color(make_color_rgb(255, 230, 140));
                draw_text(_list_x + _list_w - 12, _ry + _row_h * 0.5, string(_it.price) + " з.");
            }
        }
    }

    // Кнопка "Купить"
    var _btn_w = 160;
    var _btn_h = 40;
    var _btn_x = _cx - _btn_w * 0.5;
    var _btn_y = _py + _ph - 60;
    var _hover_btn = point_in_rectangle(_mx, _my, _btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h);

    draw_set_color(_hover_btn ? make_color_rgb(62, 55, 42) : make_color_rgb(34, 34, 42));
    draw_rectangle(_btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h, false);
    draw_set_color(_hover_btn ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
    draw_rectangle(_btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h, true);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    scr_draw_text_outline(_btn_x + _btn_w * 0.5, _btn_y + _btn_h * 0.5, "Купить", c_white, c_black);
} else {
    // Продать
    var _inv = variable_instance_exists(_g, "inventory") ? _g.inventory : [];
    var _n = array_length(_inv);
    if (_n == 0) {
        draw_set_color(make_color_rgb(150, 150, 160));
        draw_text(_cx, _cy, "Инвентарь пуст");
    } else {
        for (var i = 0; i < _n; i++) {
            var _it = _inv[i];
            var _ry = _list_y + i * (_row_h + 4);
            var _is_sel = (i == sell_selected);
            var _hov = point_in_rectangle(_mx, _my, _list_x, _ry, _list_x + _list_w, _ry + _row_h);

            draw_set_color(_is_sel ? make_color_rgb(56, 50, 38) : (_hov ? make_color_rgb(46, 44, 54) : make_color_rgb(34, 34, 42)));
            draw_rectangle(_list_x, _ry, _list_x + _list_w, _ry + _row_h, false);
            draw_set_color(_is_sel ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
            draw_rectangle(_list_x, _ry, _list_x + _list_w, _ry + _row_h, true);

            if (_it.sprite != -1) {
                var _sw = sprite_get_width(_it.sprite);
                var _sh = sprite_get_height(_it.sprite);
                var _sc = min(32 / max(1, _sw), 32 / max(1, _sh));
                var _ox = sprite_get_xoffset(_it.sprite) * _sc;
                var _oy = sprite_get_yoffset(_it.sprite) * _sc;
                var _dx = _list_x + 24 - (_sw * _sc * 0.5) + _ox;
                var _dy = _ry + _row_h * 0.5 - (_sh * _sc * 0.5) + _oy;
                draw_sprite_ext(_it.sprite, 0, _dx, _dy, _sc, _sc, 0, c_white, 1);
            }

            draw_set_font(fnt_ithaca);
            draw_set_halign(fa_left);
            draw_set_valign(fa_middle);
            draw_set_color(_is_sel ? c_white : make_color_rgb(200, 200, 210));
            draw_text(_list_x + 52, _ry + _row_h * 0.5, _it.name + " x" + string(_it.quantity));

            var _price = variable_struct_exists(_it, "price") ? _it.price : 1;
            var _sell = max(1, floor(_price * 0.5));
            draw_set_halign(fa_right);
            draw_set_color(make_color_rgb(255, 230, 140));
            draw_text(_list_x + _list_w - 12, _ry + _row_h * 0.5, string(_sell) + " з.");
        }
    }

    // Кнопка "Продать"
    var _btn_w = 160;
    var _btn_h = 40;
    var _btn_x = _cx - _btn_w * 0.5;
    var _btn_y = _py + _ph - 60;
    var _hover_btn = point_in_rectangle(_mx, _my, _btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h);

    draw_set_color(_hover_btn ? make_color_rgb(62, 55, 42) : make_color_rgb(34, 34, 42));
    draw_rectangle(_btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h, false);
    draw_set_color(_hover_btn ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
    draw_rectangle(_btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h, true);

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(c_white);
    scr_draw_text_outline(_btn_x + _btn_w * 0.5, _btn_y + _btn_h * 0.5, "Продать", c_white, c_black);
}

// Подсказка
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
draw_set_alpha(1);