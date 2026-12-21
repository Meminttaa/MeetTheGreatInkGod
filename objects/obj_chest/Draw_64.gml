// ============================================================================
// obj_chest :: Draw GUI
// ============================================================================
if (!gui_open) exit;

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _cx = _gw * 0.5;
var _cy = _gh * 0.5;

draw_set_color(c_black);
draw_set_alpha(0.55);
draw_rectangle(0, 0, _gw, _gh, false);
draw_set_alpha(1);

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

draw_set_font(fnt_ithaca);
draw_set_halign(fa_center);
draw_set_valign(fa_middle);
draw_set_color(make_color_rgb(245, 215, 120));
draw_text(_cx, _py + 24, "Сундук");

// Один слот по центру
var _slot_size = 64;
var _sx = _cx - _slot_size * 0.5;
var _sy = _py + 60;

draw_set_color(make_color_rgb(56, 50, 38));
draw_rectangle(_sx, _sy, _sx + _slot_size, _sy + _slot_size, false);
draw_set_color(make_color_rgb(235, 205, 115));
draw_rectangle(_sx, _sy, _sx + _slot_size, _sy + _slot_size, true);

if (array_length(loot_items) > 0) {
    var _it = loot_items[0];
    if (!_it.taken && _it.sprite != -1) {
        var _sw = sprite_get_width(_it.sprite);
        var _sh = sprite_get_height(_it.sprite);
        var _sc = min(52 / max(1, _sw), 52 / max(1, _sh), 1);
        draw_sprite_ext(_it.sprite, 0, _sx + _slot_size * 0.5, _sy + _slot_size * 0.5, _sc, _sc, 0, c_white, 1);
    } else {
        draw_set_color(make_color_rgb(90, 90, 100));
        draw_text(_sx + _slot_size * 0.5, _sy + _slot_size * 0.5, "X");
    }
}

// Название предмета (если есть)
if (array_length(loot_items) > 0 && !loot_items[0].taken) {
    draw_set_font(fnt_ithaca_small);
    draw_set_color(c_white);
    draw_text(_cx, _py + 140, loot_items[0].name);
}

draw_set_font(fnt_ithaca_small);
draw_set_color(make_color_rgb(200, 200, 210));
draw_text(_cx, _py + _ph - 16, "E / ЛКМ — забрать | Esc — закрыть");

draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);