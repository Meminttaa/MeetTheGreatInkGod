// ============================================================================
// obj_intro :: Draw GUI
// ============================================================================
var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _cx = _gw * 0.5;
var _cy = _gh * 0.5;

// Чёрный фон
draw_set_color(c_black);
draw_set_alpha(0.98);
draw_rectangle(0, 0, _gw, _gh, false);

// Текущая строка (по буквам)
if (current < array_length(texts) && outro_phase != 2) {
    var _line = texts[current];
    var _visible = string_copy(_line, 1, chars_shown);

    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    // Альфа текста: fade_in * (1 - растворение)
    var _txt_alpha = fade_in * (1 - outro_dissolve);
    draw_set_alpha(_txt_alpha);

    scr_draw_text_outline(_cx, _cy, _visible,
        make_color_rgb(240, 235, 220),
        make_color_rgb(10, 10, 10));

    draw_set_alpha(1);
}

// Подсказка внизу по центру (исчезает через пару секунд)
if (hint_alpha > 0.01 && outro_phase == 0) {
    draw_set_font(fnt_ithaca_small);
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);
    draw_set_color(make_color_rgb(140, 140, 150));
    draw_set_alpha(hint_alpha);
    draw_text(_cx, _gh - 28, "Удерживайте Пробел - пропустить  |  ЛКМ - далее");
    draw_set_alpha(1);
}

// Белая вспышка
if (flash_alpha > 0.01) {
    draw_set_color(c_white);
    draw_set_alpha(flash_alpha);
    draw_rectangle(0, 0, _gw, _gh, false);
    draw_set_alpha(1);
}

// Сброс
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
draw_set_alpha(1);