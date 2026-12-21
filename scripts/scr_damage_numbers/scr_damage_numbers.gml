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
        _d.vy += 0.045; // плавное замедление и лёгкое опускание
        _d.vx *= 0.96;
    }
}

/// @function scr_damage_numbers_draw()
function scr_damage_numbers_draw() {
    if (!variable_global_exists("dmg_numbers") || !is_array(global.dmg_numbers)) return;

    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    for (var i = 0; i < array_length(global.dmg_numbers); i++) {
        var _d = global.dmg_numbers[i];
        var _t = _d.life / _d.max_life;

        // Небольшой «подскок» в первые кадры
        var _pop_offset = 0;
        if (_d.life > _d.max_life - 6) {
            _pop_offset = -3;
        }

        var _col_main = _d.is_player ? make_color_rgb(255, 85, 85) : make_color_rgb(255, 245, 190);
        var _col_outline = _d.is_player ? make_color_rgb(60, 10, 10) : make_color_rgb(30, 20, 10);

        // Сначала рисуем цифру с обычной прозрачностью
        var _old_alpha = draw_get_alpha();
        draw_set_alpha(clamp(_t * 1.8, 0, 1));

        draw_set_font(_d.is_player ? fnt_ithaca : fnt_ithaca_small);
        scr_draw_text_outline(
            round(_d.x),
            round(_d.y + _pop_offset),
            string(_d.val),
            _col_main,
            _col_outline
        );

        draw_set_alpha(_old_alpha);
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}