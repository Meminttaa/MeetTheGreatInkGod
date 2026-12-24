/// @function scr_spawn_damage_number(x, y, val, is_player)
function scr_spawn_damage_number(_x, _y, _val, _is_player = false) {
    if (!variable_global_exists("dmg_numbers") || !is_array(global.dmg_numbers)) {
        global.dmg_numbers = [];
    }

    array_push(global.dmg_numbers, {
        x: _x + random_range(-6, 6),
        y: _y,
        vy: -1.35,
        vx: random_range(-0.35, 0.35),
        val: round(_val),
        is_player: _is_player,
        life: 42,
        max_life: 42
    });
}

/// @function scr_damage_numbers_update()
function scr_damage_numbers_update() {
    if (!variable_global_exists("dmg_numbers") || !is_array(global.dmg_numbers)) return;

    for (var i = array_length(global.dmg_numbers) - 1; i >= 0; i--) {
        var _d = global.dmg_numbers[i];
        _d.life--;

        if (_d.life <= 0) {
            array_delete(global.dmg_numbers, i, 1);
            continue;
        }

        _d.x += _d.vx;
        _d.y += _d.vy;
        _d.vy += 0.045;
        _d.vx *= 0.96;
    }
}

/// @function scr_damage_numbers_draw()
function scr_damage_numbers_draw() {
    if (!variable_global_exists("dmg_numbers") || !is_array(global.dmg_numbers)) return;
    if (array_length(global.dmg_numbers) == 0) return;

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    for (var i = 0; i < array_length(global.dmg_numbers); i++) {
        var _d = global.dmg_numbers[i];
        var _t = clamp(_d.life / _d.max_life, 0, 1);
        var _alpha = clamp(_t * 1.8, 0, 1);

        var _pop_offset = 0;
        if (_d.life > _d.max_life - 6) {
            _pop_offset = -3;
        }

        var _col_main = _d.is_player ? make_color_rgb(255, 85, 85) : make_color_rgb(255, 245, 190);
        var _col_outline = _d.is_player ? make_color_rgb(60, 10, 10) : make_color_rgb(30, 20, 10);

        // Используем fnt_ithaca для обоих случаев (крупнее, читаемее)
        draw_set_font(fnt_ithaca);
        draw_set_alpha(_alpha);

        var _tx = round(_d.x);
        var _ty = round(_d.y + _pop_offset);
        var _str = string(_d.val);

        // Обводка вручную (8 направлений), т.к. scr_draw_text_outline может не учитывать alpha
        draw_set_color(_col_outline);
        for (var _ox = -1; _ox <= 1; _ox++) {
            for (var _oy = -1; _oy <= 1; _oy++) {
                if (_ox == 0 && _oy == 0) continue;
                draw_text(_tx + _ox, _ty + _oy, _str);
            }
        }

        // Основной текст
        draw_set_color(_col_main);
        draw_text(_tx, _ty, _str);
    }

    draw_set_alpha(1);
    draw_set_color(c_white);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}