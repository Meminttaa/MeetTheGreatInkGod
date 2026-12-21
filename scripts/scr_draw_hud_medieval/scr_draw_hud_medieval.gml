/// @function scr_draw_hud_medieval()
function scr_draw_hud_medieval() {
    if (!variable_instance_exists(id, "hp_display")) {
        hp_display = hp;
        exp_display = experience;
    }
    if (!variable_instance_exists(id, "gold")) {
        gold = 0;
    }

    hp_display = lerp(hp_display, hp, 0.15);
    exp_display = lerp(exp_display, experience, 0.15);

    var _x = 16;
    var _y = 16;

    var _col_dark = make_color_rgb(40, 22, 12);
    var _col_text = make_color_rgb(252, 244, 230);
    var _col_gold = make_color_rgb(255, 230, 140);

    // ========================================================================
    // 1. HP-БАР (HealthBar + FullHealthRedLine) — без фона
    // ========================================================================
    var _hp_x = _x;
    var _hp_y = _y;
    var _hp_w = 183;
    var _hp_h = 16;

    // Сердце (20x16) — 1:1
    draw_sprite_part_ext(HealthBar, 0, 0, 0, 20, 16, _hp_x, _hp_y, 1, 1, c_white, 1);

    // Середина рамки (1px колонка растягивается)
    var _hp_mid_x = _hp_x + 20;
    var _hp_mid_w = _hp_w - 20 - 4;
    draw_sprite_part_ext(HealthBar, 0, 30, 0, 1, 16, _hp_mid_x, _hp_y, _hp_mid_w, 1, c_white, 1);

    // Правый торец (4x16) — 1:1
    draw_sprite_part_ext(HealthBar, 0, 60, 0, 4, 16, _hp_x + _hp_w - 4, _hp_y, 1, 1, c_white, 1);

    // Заполнение HP
    var _hp_bar_left = 21;
    var _hp_bar_w    = _hp_w - 21 - 5;

    var _hp_ratio_disp = clamp(hp_display / max(1, max_hp), 0, 1);
    var _hp_ratio      = clamp(hp / max(1, max_hp), 0, 1);

    var _w_hp  = round(_hp_bar_w * _hp_ratio);
    var _w_lag = round(_hp_bar_w * _hp_ratio_disp);

    // Хвост урона
    if (_w_lag > _w_hp) {
        draw_sprite_part_ext(
            FullHealthRedLine, 0,
            30, 0, 1, 16,
            _hp_x + _hp_bar_left + _w_hp, _hp_y,
            _w_lag - _w_hp, 1,
            make_color_rgb(255, 190, 150), 1
        );
    }

    // Красная полоса HP
    if (_w_hp > 0) {
        draw_sprite_part_ext(
            FullHealthRedLine, 0,
            30, 0, 1, 16,
            _hp_x + _hp_bar_left, _hp_y,
            _w_hp, 1,
            c_white, 1
        );
    }

    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _hp_text = string(max(0, round(hp))) + " / " + string(max_hp);
    scr_draw_text_outline(_hp_x + 20 + _hp_mid_w * 0.5, _hp_y + _hp_h * 0.5, _hp_text, _col_text, _col_dark);

    // ========================================================================
    // 2. EXP-БАР (ExpBar + ExpBarBlueLine) — без фона
    // ========================================================================
    var _exp_x = _x;
    var _exp_y = _hp_y + _hp_h + 6;
    var _exp_w = 183;
    var _exp_h = 16;

    // Левый орнамент (16x16) — 1:1
    draw_sprite_part_ext(ExpBar, 0, 0, 0, 16, 16, _exp_x, _exp_y, 1, 1, c_white, 1);

    // Середина (1px колонка растягивается)
    var _exp_mid_x = _exp_x + 16;
    var _exp_mid_w = _exp_w - 16 - 16;
    draw_sprite_part_ext(ExpBar, 0, 30, 0, 1, 16, _exp_mid_x, _exp_y, _exp_mid_w, 1, c_white, 1);

    // Правый орнамент (16x16) — 1:1
    draw_sprite_part_ext(ExpBar, 0, 48, 0, 16, 16, _exp_x + _exp_w - 16, _exp_y, 1, 1, c_white, 1);

    // Заполнение опыта
    var _exp_bar_left = 16;
    var _exp_bar_w    = _exp_w - 32;
    var _exp_ratio    = clamp(exp_display / max(1, exp_to_next), 0, 1);
    var _w_exp        = round(_exp_bar_w * _exp_ratio);

    if (_w_exp > 0) {
        draw_sprite_part_ext(
            ExpBarBlueLine, 0,
            30, 0, 1, 16,
            _exp_x + _exp_bar_left, _exp_y,
            _w_exp, 1,
            c_white, 1
        );
    }

    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _exp_text = "Опыт: " + string(round(experience)) + " / " + string(exp_to_next);
    scr_draw_text_outline(_exp_x + _exp_w * 0.5, _exp_y + _exp_h * 0.5, _exp_text, _col_text, _col_dark);

    // ========================================================================
    // 3. МОНЕТЫ (без фоновой рамки и без статов)
    // ========================================================================
    var _coin_cx = _x + 10;
    var _coin_cy = _exp_y + _exp_h + 14;

    draw_set_color(_col_dark);
    draw_circle(_coin_cx, _coin_cy, 5.5, false);
    draw_set_color(make_color_rgb(196, 138, 32));
    draw_circle(_coin_cx, _coin_cy, 4, false);
    draw_set_color(make_color_rgb(242, 193, 78));
    draw_circle(_coin_cx, _coin_cy, 2.8, false);
    draw_set_color(make_color_rgb(255, 232, 150));
    draw_circle(_coin_cx - 1, _coin_cy - 1, 1, false);

    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    scr_draw_text_outline(_x + 20, _coin_cy, string(gold), _col_gold, _col_dark);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}