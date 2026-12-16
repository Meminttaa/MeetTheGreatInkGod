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

    // --- 1. СПРАЙТ ПАНЕЛИ ---
    var _panel_spr = asset_get_index("spr_hud_panel");
    var _panel_w = 270;
    var _panel_h = 96;

    if (_panel_spr != -1) {
        _panel_w = sprite_get_width(_panel_spr);
        _panel_h = sprite_get_height(_panel_spr);
        draw_sprite_ext(_panel_spr, 0, _x, _y, 1, 1, 0, c_white, 1);
    } else {
        draw_set_color(make_color_rgb(45, 26, 15));
        draw_rectangle(_x, _y, _x + _panel_w, _y + _panel_h, false);
        draw_set_color(make_color_rgb(168, 115, 68));
        draw_rectangle(_x, _y, _x + _panel_w, _y + _panel_h, true);
    }

    // --- 2. ПОРТРЕТ ---
    var _port_cx = _x + 58;
    var _port_cy = _y + 33;

    var _spr = spr_gawain_idle;
    var _frames = max(1, sprite_get_number(_spr));
    var _frame = floor(current_time / 220) mod _frames;

    var _bob = sin(current_time * 0.004) * 1.2;
    var _cycle = current_time mod 4500;
    var _nod = 0;
    if (_cycle > 4100) {
        _nod = -sin((_cycle - 4100) / 400 * pi) * 2.5;
    }

    var _dir = (facing >= 0) ? 1 : -1;
    var _sc = 3.5;

draw_sprite_ext(
    _spr, _frame,
    _port_cx,
    _port_cy + 2 + _bob + _nod,
    _sc, _sc, 0,       // было _sc * _dir
    c_white, 1
);

    // Бейдж уровня
    var _lvl_w = 32;
    var _lvl_h = 16;
    var _lvl_x = _x + 55;
    var _lvl_y = _y + 78;

    draw_set_color(_col_dark);
    draw_rectangle(_lvl_x, _lvl_y, _lvl_x + _lvl_w, _lvl_y + _lvl_h, false);

    draw_set_font(fnt_item);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    scr_draw_text_outline(_lvl_x + _lvl_w * 0.5, _lvl_y + _lvl_h * 0.5, "Ур." + string(level), _col_text, _col_dark);

    // --- 3. ПОЛОСЫ HP И EXP ---
    var _bars_shift_x = -1;
    var _right_x = _x + _panel_w - 185 - 3 + _bars_shift_x;

    // === КРАСНАЯ ПОЛОСА HP: 183 x 19 ===
    var _hp_x = _right_x + 1;
    var _hp_y = _y + 7;
    var _hp_w = 183;
    var _hp_h = 19;

    draw_set_color(make_color_rgb(90, 37, 28));
    draw_rectangle(_hp_x, _hp_y, _hp_x + _hp_w, _hp_y + _hp_h, false);

    var _hp_ratio_disp = clamp(hp_display / max(1, max_hp), 0, 1);
    var _hp_ratio      = clamp(hp / max(1, max_hp), 0, 1);
    var _fill_disp_w   = round(_hp_w * _hp_ratio_disp);
    var _fill_hp_w     = round(_hp_w * _hp_ratio);

    if (_fill_disp_w > _fill_hp_w) {
        draw_set_color(make_color_rgb(230, 165, 120));
        draw_rectangle(_hp_x + _fill_hp_w, _hp_y, _hp_x + _fill_disp_w, _hp_y + _hp_h, false);
    }

    if (_fill_hp_w > 0) {
        draw_set_color(make_color_rgb(178, 58, 43));
        draw_rectangle(_hp_x, _hp_y, _hp_x + _fill_hp_w, _hp_y + _hp_h, false);
        draw_set_color(make_color_rgb(214, 88, 68));
        draw_rectangle(_hp_x, _hp_y, _hp_x + _fill_hp_w, _hp_y + 4, false);
        draw_set_color(make_color_rgb(138, 36, 26));
        draw_rectangle(_hp_x, _hp_y + _hp_h - 4, _hp_x + _fill_hp_w, _hp_y + _hp_h, false);
    }

    draw_set_font(fnt_item);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _hp_text = string(max(0, round(hp))) + " / " + string(max_hp);
    scr_draw_text_outline(_hp_x + _hp_w * 0.5, _hp_y + _hp_h * 0.5, _hp_text, _col_text, _col_dark);

    // === СИНЯЯ ПОЛОСА ОПЫТА: 183 x 17 (высота уменьшена на 1 px) ===
    var _exp_x = _right_x + 1;
    var _exp_y = _hp_y + _hp_h + 6;
    var _exp_w = 183;
    var _exp_h = 17;

    draw_set_color(make_color_rgb(51, 68, 74));
    draw_rectangle(_exp_x, _exp_y, _exp_x + _exp_w, _exp_y + _exp_h, false);

    var _exp_ratio = clamp(exp_display / max(1, exp_to_next), 0, 1);
    var _fill_exp_w = round(_exp_w * _exp_ratio);

    if (_fill_exp_w > 0) {
        draw_set_color(make_color_rgb(91, 147, 163));
        draw_rectangle(_exp_x, _exp_y, _exp_x + _fill_exp_w, _exp_y + _exp_h, false);
        draw_set_color(make_color_rgb(135, 190, 204));
        draw_rectangle(_exp_x, _exp_y, _exp_x + _fill_exp_w, _exp_y + 3, false);
        draw_set_color(make_color_rgb(65, 110, 124));
        draw_rectangle(_exp_x, _exp_y + _exp_h - 3, _exp_x + _fill_exp_w, _exp_y + _exp_h, false);
    }

    draw_set_font(fnt_item);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    var _exp_text = "Опыт: " + string(round(experience)) + " / " + string(exp_to_next);
    scr_draw_text_outline(_exp_x + _exp_w * 0.5, _exp_y + _exp_h * 0.5, _exp_text, _col_text, _col_dark);

    // --- 4. НИЖНИЙ БЛОК (133x33, без обводки) ---
    var _bot_x = _right_x - _bars_shift_x;
    var _bot_y = _exp_y + _exp_h + 7;
    var _bot_w = 133;
    var _bot_h = 33;

    draw_set_color(make_color_rgb(74, 46, 29));
    draw_rectangle(_bot_x, _bot_y, _bot_x + _bot_w, _bot_y + _bot_h, false);

    // --- Монета и золото (слева в блоке, как раньше) ---
    var _coin_cx = _bot_x + 14;
    var _coin_cy = _bot_y + 10;

    draw_set_color(_col_dark);
    draw_circle(_coin_cx, _coin_cy, 5.5, false);
    draw_set_color(make_color_rgb(196, 138, 32));
    draw_circle(_coin_cx, _coin_cy, 4, false);
    draw_set_color(make_color_rgb(242, 193, 78));
    draw_circle(_coin_cx, _coin_cy, 2.8, false);
    draw_set_color(make_color_rgb(255, 232, 150));
    draw_circle(_coin_cx - 1, _coin_cy - 1, 1, false);

    draw_set_font(fnt_item);
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    scr_draw_text_outline(_bot_x + 23, _coin_cy, string(gold), _col_gold, _col_dark);

    // --- Имя игрока (справа в блоке, в верхней строке) ---
    var _name = scr_player_name_get();
    draw_set_halign(fa_right);
    draw_set_valign(fa_middle);
    scr_draw_text_outline(_bot_x + _bot_w - 6, _coin_cy, _name, _col_gold, _col_dark);

    // --- Статы (внизу, как раньше) ---
    draw_set_halign(fa_left);
    draw_set_valign(fa_middle);
    var _stats_txt = "Урон:" + string(damage) + "  Ск:" + string(round(move_speed * 10) / 10);
    scr_draw_text_outline(_bot_x + 8, _bot_y + 23, _stats_txt, _col_text, _col_dark);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}