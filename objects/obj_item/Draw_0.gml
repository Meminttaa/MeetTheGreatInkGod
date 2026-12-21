// --- 1. ТЕНЬ НА ЗЕМЛЕ ТОЛЬКО ВО ВРЕМЯ ПАДЕНИЯ ---
if (drop_z > 0) {
    draw_set_color(c_black);
    draw_set_alpha(0.20 * clamp(1 - drop_z / 18, 0.25, 1));
    draw_ellipse(x - 6, y + 2, x + 6, y + 7, false);
    draw_set_alpha(1);
}

// Цвет переливающейся подсветки
var _wave = 0.5 + 0.5 * sin(current_time * 0.006);
var _hi_col = merge_color(
    make_color_rgb(170, 145, 75),
    make_color_rgb(220, 200, 140),
    _wave
);

// --- 2. СПРАЙТ ПРЕДМЕТА ---
if (sprite_index != -1) {
    var _draw_y = y - drop_z;

    if (is_dimmed) {
        draw_sprite_ext(
            sprite_index, image_index,
            x, _draw_y, image_xscale, image_yscale, image_angle,
            c_gray, image_alpha * 0.75
        );
    } else {
        draw_sprite_ext(
            sprite_index, image_index,
            x, _draw_y, image_xscale, image_yscale, image_angle,
            image_blend, image_alpha
        );

        if (is_highlighted) {
            gpu_set_blendmode(bm_add);
            draw_sprite_ext(
                sprite_index, image_index,
                x, _draw_y, image_xscale, image_yscale, image_angle,
                _hi_col, 0.10
            );
            gpu_set_blendmode(bm_normal);
        }
    }

    // --- 3. УГОЛКИ ПОДСВЕТКИ ---
    if (is_highlighted) {
        var _pad = 4;
        var _l = bbox_left - _pad;
        var _r = bbox_right + _pad;
        var _t = bbox_top - _pad;
        var _b = bbox_bottom + _pad;
        var _len = 4;

        draw_set_color(_hi_col);
        draw_set_alpha(0.85);

        draw_line_width(_l, _t, _l + _len, _t, 1);
        draw_line_width(_l, _t, _l, _t + _len, 1);

        draw_line_width(_r, _t, _r - _len, _t, 1);
        draw_line_width(_r, _t, _r, _t + _len, 1);

        draw_line_width(_l, _b, _l + _len, _b, 1);
        draw_line_width(_l, _b, _l, _b - _len, 1);

        draw_line_width(_r, _b, _r - _len, _b, 1);
        draw_line_width(_r, _b, _r, _b - _len, 1);

        draw_set_alpha(1);
    }
}

// --- 4. МАЛЕНЬКАЯ ПОДПИСЬ С ОБВОДКОЙ ---
if (label_visible) {
    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_top);

    var _label = item_name + " x" + string(quantity);
    var _text_y = y + label_offset_y;

    var _col_main = c_white;
    var _col_outline = c_black;

    if (is_highlighted) {
        _col_main = _hi_col;
        _col_outline = make_color_rgb(35, 25, 10);
    } else if (is_dimmed) {
        _col_main = make_color_rgb(170, 170, 170);
        _col_outline = c_black;
    }

    scr_draw_text_outline(x, _text_y, _label, _col_main, _col_outline, 0.5);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}