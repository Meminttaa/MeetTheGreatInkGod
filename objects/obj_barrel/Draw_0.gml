// ============================================================================
// obj_barrel :: Draw
// ============================================================================
draw_self();

if (show_hint) {
    draw_set_font(fnt_ithaca_small);
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    scr_draw_text_outline(x, y - 24, "[E] Открыть", c_white, c_black);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}