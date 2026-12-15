/// @function scr_draw_text_outline(x, y, str, col_main, col_outline)
function scr_draw_text_outline(_x, _y, _str, _col_main, _col_outline = c_black) {
    _x = round(_x);
    _y = round(_y);

    draw_set_color(_col_outline);
    draw_text(_x - 1, _y, _str);
    draw_text(_x + 1, _y, _str);
    draw_text(_x, _y - 1, _str);
    draw_text(_x, _y + 1, _str);
    draw_text(_x - 1, _y - 1, _str);
    draw_text(_x + 1, _y - 1, _str);
    draw_text(_x - 1, _y + 1, _str);
    draw_text(_x + 1, _y + 1, _str);

    draw_set_color(_col_main);
    draw_text(_x, _y, _str);
}