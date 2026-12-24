// ============================================================================
// obj_barrel :: Draw
// ============================================================================
draw_self();

if (show_hint) {
    draw_set_font(fnt_ithaca_small);
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    var _sc = 0.7;
    draw_set_color(c_black);
    draw_text_transformed(x + 1, y - 24 + 1, "[E] Открыть", _sc, _sc, 0);
    draw_set_color(c_white);
    draw_text_transformed(x, y - 24, "[E] Открыть", _sc, _sc, 0);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
}