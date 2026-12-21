// ============================================================================
// obj_barrel :: Draw GUI
// ============================================================================
if (!gui_open) exit;

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _cx = _gw * 0.5;
var _cy = _gh * 0.5;

// Затемнение
draw_set_color(c_black);
draw_set_alpha(0.55);
draw_rectangle(0, 0, _gw, _gh, false);
draw_set_alpha(1);

// Панель
var _pw = 360;
var _ph = 220;
var _px = _cx - _pw * 0.5;
var _py = _cy - _ph * 0.5;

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
draw_text(_cx, _py + 24, "Бочка");

// Слоты
var _n = array_length(loot_items);
var _slot_size = 52;
var _gap = 10;
var _total_w = _n * _slot_size + (_n - 1) * _gap;
var _start_x = _cx - _total_w * 0.5;
var _slot_y = _py + 60;

for (var i = 0; i < _n; i++) {
    var _it = loot_items[i];
    var _sx = _start_x + i * (_slot_size + _gap);

    draw_set_color((i == gui_item_idx) ? make_color_rgb(56, 50, 38) : make_color_rgb(34, 34, 42));
    draw_rectangle(_sx, _slot_y, _sx + _slot_size, _slot_y + _slot_size, false);

    draw_set_color((i == gui_item_idx) ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
    draw_rectangle(_sx, _slot_y, _sx + _slot_size, _slot_y + _slot_size, true);

    if (!_it.taken && _it.sprite != -1) {
        var _sw = sprite_get_width(_it.sprite);
        var _sh = sprite_get_height(_it.sprite);
        var _sc = min(40 / max(1, _sw), 40 / max(1, _sh), 1);
        draw_sprite_ext(_it.sprite, 0, _sx + _slot_size * 0.5, _slot_y + _slot_size * 0.5, _sc, _sc, 0, c_white, 1);
    } else {
        draw_set_color(make_color_rgb(90, 90, 100));
        draw_text(_sx + _slot_size * 0.5, _slot_y + _slot_size * 0.5, "X");
    }
}

// Подсказка
draw_set_font(fnt_ithaca_small);
draw_set_halign(fa_center);
draw_set_valign(fa_bottom);
draw_set_color(make_color_rgb(200, 200, 210));
draw_text(_cx, _py + _ph - 16, "ЛКМ / E — забрать | Esc — закрыть");

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);