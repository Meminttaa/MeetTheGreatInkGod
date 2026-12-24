/// @function scr_demon_death_fx(x, y)
function scr_demon_death_fx(_x, _y) {
    if (!variable_global_exists("ink_fx") || !is_array(global.ink_fx)) {
        global.ink_fx = [];
    }

    // 1. Расходящееся кольцо по земле
    array_push(global.ink_fx, {
        type: "ring",
        x: _x, y: _y + 8,
        r: 4, r_spd: 0.9,
        col: make_color_rgb(45, 25, 65),
        life: 24, max_life: 24
    });

    // 2. Чернильные брызги
    for (var i = 0; i < 12; i++) {
        var _ang = random_range(25, 155);
        var _spd = random_range(1.2, 3.2);
        var _life = irandom_range(20, 38);
        array_push(global.ink_fx, {
            type: "dot",
            x: _x + random_range(-4, 4),
            y: _y + random_range(-4, 4),
            vx: lengthdir_x(_spd, _ang),
            vy: lengthdir_y(_spd, _ang),
            g: 0.14,
            size: irandom_range(1, 2),
            col: choose(make_color_rgb(40, 20, 60), make_color_rgb(85, 20, 40)),
            alpha: 0.95,
            life: _life,
            max_life: _life
        });
    }

    // 3. Тёмная дымка
    for (var i = 0; i < 8; i++) {
        var _life = irandom_range(28, 48);
        array_push(global.ink_fx, {
            type: "smoke",
            x: _x + random_range(-6, 6),
            y: _y - random_range(0, 10),
            vx: random_range(-0.25, 0.25),
            vy: -random_range(0.35, 0.85),
            size: irandom_range(3, 5),
            col: make_color_rgb(28, 18, 42),
            life: _life,
            max_life: _life
        });
    }

    // 4. Багровые искры
    for (var i = 0; i < 8; i++) {
        var _ang = random(360);
        var _spd = random_range(1.4, 3.6);
        var _life = irandom_range(14, 24);
        array_push(global.ink_fx, {
            type: "spark",
            x: _x + random_range(-5, 5),
            y: _y + random_range(-8, 4),
            vx: lengthdir_x(_spd, _ang),
            vy: lengthdir_y(_spd, _ang) - 0.5,
            g: 0.05,
            col: choose(make_color_rgb(255, 110, 80), make_color_rgb(210, 60, 90)),
            alpha: 1,
            life: _life,
            max_life: _life
        });
    }
}

/// @function scr_ink_fx_update()
function scr_ink_fx_update() {
    if (!variable_global_exists("ink_fx") || !is_array(global.ink_fx)) return;

    for (var i = array_length(global.ink_fx) - 1; i >= 0; i--) {
        var _p = global.ink_fx[i];
        _p.life--;

        if (_p.life <= 0) {
            array_delete(global.ink_fx, i, 1);
            continue;
        }

        if (_p.type == "ring") {
            _p.r += _p.r_spd;
            _p.r_spd *= 0.92;
        } else if (_p.type == "smoke") {
            _p.x += _p.vx;
            _p.y += _p.vy;
            _p.size += 0.04;
        } else {
            _p.x += _p.vx;
            _p.y += _p.vy;
            _p.vy += _p.g;
            _p.vx *= 0.97;
        }
    }
}

/// @function scr_ink_fx_draw()
function scr_ink_fx_draw() {
    if (!variable_global_exists("ink_fx") || !is_array(global.ink_fx)) return;

    var _n = array_length(global.ink_fx);
    if (_n == 0) return;

    var _old_alpha = draw_get_alpha();

    for (var i = 0; i < _n; i++) {
        var _p = global.ink_fx[i];
        var _t = clamp(_p.life / _p.max_life, 0, 1);

        if (_p.type == "ring") {
            draw_set_color(_p.col);
            draw_set_alpha(0.55 * _t);
            var _pts = 12;
            for (var a = 0; a < _pts; a++) {
                var _ang = (a / _pts) * 360;
                var _rx = _p.x + lengthdir_x(_p.r, _ang);
                var _ry = _p.y + lengthdir_y(_p.r * 0.55, _ang);
                draw_rectangle(_rx - 1, _ry - 1, _rx + 1, _ry + 1, false);
            }
        } else if (_p.type == "smoke") {
            draw_set_color(_p.col);
            draw_set_alpha(0.32 * _t);
            var _s = _p.size;
            draw_rectangle(_p.x - _s, _p.y - _s, _p.x + _s, _p.y + _s, false);
        } else if (_p.type == "dot") {
            draw_set_color(_p.col);
            draw_set_alpha(min(1, _p.alpha * _t * 1.3));
            var _s = max(1, round(_p.size * (0.5 + 0.5 * _t)));
            draw_rectangle(_p.x - _s, _p.y - _s, _p.x + _s, _p.y + _s, false);
        } else if (_p.type == "spark") {
            draw_set_color(_p.col);
            draw_set_alpha(min(1, _p.alpha * _t));
            draw_rectangle(_p.x - 1, _p.y - 1, _p.x + 1, _p.y + 1, false);
        }
    }

    draw_set_alpha(_old_alpha);
    draw_set_color(c_white);
}