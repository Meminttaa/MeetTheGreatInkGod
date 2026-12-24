/// @function scr_tutorial_draw()
function scr_tutorial_draw() {
    if (!variable_global_exists("tutorial")) return;
    var _t = global.tutorial;

    if (is_undefined(_t) || _t == noone || !is_struct(_t)) return;
    if (!variable_struct_exists(_t, "active") || !variable_struct_exists(_t, "step")) return;
    if (!variable_struct_exists(_t, "popup_alpha")) return;

    if (!_t.active || _t.step <= 0 || _t.step >= 5) return;
    if (_t.popup_alpha <= 0.01) return;

    // Не мешаем, если открыт инвентарь или Dev-панель
    if (instance_exists(obj_gawain)) {
        var _g = instance_find(obj_gawain, 0);
        if (variable_instance_exists(_g, "inventory_open") && _g.inventory_open) return;
        if (variable_instance_exists(_g, "dev_panel_open") && _g.dev_panel_open) return;
    }

    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _cx = _gw * 0.5;
    var _top_y = 120;

    var _a = _t.popup_alpha;
    var _pulse = 0.5 + 0.5 * sin(current_time * 0.005);

    // ШАГ 1: W A S D
    if (_t.step == 1) {
        var _key_size = 44;
        var _gap = 8;
        var _total_w = _key_size * 4 + _gap * 3;
        var _x0 = _cx - _total_w * 0.5;
        var _y0 = _top_y;
        var _y1 = _top_y + _key_size + _gap;

        var _keys = [
            { ch: "W", x: _x0 + (_key_size + _gap) * 1, y: _y0 },
            { ch: "A", x: _x0 + (_key_size + _gap) * 0, y: _y1 },
            { ch: "S", x: _x0 + (_key_size + _gap) * 1, y: _y1 },
            { ch: "D", x: _x0 + (_key_size + _gap) * 2, y: _y1 }
        ];

        draw_set_alpha(_a);
        draw_set_font(fnt_ithaca);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);

        for (var i = 0; i < array_length(_keys); i++) {
            var _k = _keys[i];
            draw_set_color(c_black);
            draw_rectangle(_k.x + 2, _k.y + 2, _k.x + _key_size + 2, _k.y + _key_size + 2, false);
            draw_set_color(make_color_rgb(40, 36, 30));
            draw_rectangle(_k.x, _k.y, _k.x + _key_size, _k.y + _key_size, false);
            draw_set_color(make_color_rgb(200, 170, 90));
            draw_rectangle(_k.x, _k.y, _k.x + _key_size, _k.y + _key_size, true);
            draw_set_color(c_white);
            draw_text(_k.x + _key_size * 0.5, _k.y + _key_size * 0.5, _k.ch);
        }

        draw_set_color(c_white);
        draw_set_alpha(_a * 0.9);
        draw_text(_cx, _y1 + _key_size + 24, "Ходьба");
        draw_set_alpha(1);
    }

    // ШАГ 2: мышь + ЛКМ
    else if (_t.step == 2) {
        var _mw = 44;
        var _mh = 64;
        var _mx0 = _cx - _mw * 0.5;
        var _my0 = _top_y;

        draw_set_alpha(_a);

        draw_set_color(make_color_rgb(40, 36, 30));
        draw_roundrect(_mx0, _my0, _mx0 + _mw, _my0 + _mh, false);
        draw_set_color(make_color_rgb(200, 170, 90));
        draw_roundrect(_mx0, _my0, _mx0 + _mw, _my0 + _mh, true);

        draw_set_color(make_color_rgb(200, 170, 90));
        draw_line(_mx0, _my0 + _mh * 0.35, _mx0 + _mw, _my0 + _mh * 0.35);
        draw_line(_mx0 + _mw * 0.5, _my0, _mx0 + _mw * 0.5, _my0 + _mh * 0.35);

        draw_set_color(merge_color(make_color_rgb(90, 70, 40), make_color_rgb(240, 200, 90), _pulse));
        draw_rectangle(_mx0 + 1, _my0 + 1, _mx0 + _mw * 0.5 - 1, _my0 + _mh * 0.35 - 1, false);

        draw_set_color(make_color_rgb(200, 170, 90));
        draw_rectangle(_mx0 + _mw * 0.5 - 3, _my0 + _mh * 0.35 + 4, _mx0 + _mw * 0.5 + 3, _my0 + _mh * 0.35 + 14, false);

        draw_set_font(fnt_ithaca);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(c_white);
        draw_set_alpha(_a);
        draw_text(_cx, _my0 + _mh + 24, "ЛКМ - ударить");

        draw_set_alpha(1);
    }

    // ШАГ 3: подбор
    else if (_t.step == 3) {
        draw_set_alpha(_a);
        draw_set_font(fnt_ithaca);
        draw_set_halign(fa_center);
        draw_set_valign(fa_top);
        draw_set_color(c_white);

        var _wrap_w = 420;
        var _txt = variable_struct_exists(_t, "popup_text") ? string(_t.popup_text) : "Подбери предмет";
        draw_text_ext(_cx, _top_y, _txt, 18, _wrap_w);

        draw_set_alpha(1);

        if (variable_struct_exists(_t, "prompt_item_id")
            && _t.prompt_item_id != -1
            && instance_exists(_t.prompt_item_id)) {
            var _it = _t.prompt_item_id;

            var _cam = view_camera[0];
            var _vx = camera_get_view_x(_cam);
            var _vy = camera_get_view_y(_cam);
            var _vw = camera_get_view_width(_cam);
            var _vh = camera_get_view_height(_cam);

            var _sx = _gw / _vw;
            var _sy = _gh / _vh;

            var _bx1 = _it.bbox_left;
            var _by1 = _it.bbox_top;
            var _bx2 = _it.bbox_right;
            var _by2 = _it.bbox_bottom;

            var _gx1 = (_bx1 - _vx) * _sx - 6;
            var _gy1 = (_by1 - _vy) * _sy - 6;
            var _gx2 = (_bx2 - _vx) * _sx + 6;
            var _gy2 = (_by2 - _vy) * _sy + 6;

            var _col = merge_color(make_color_rgb(200, 160, 70), make_color_rgb(255, 225, 120), _pulse);
            var _len = 10;
            var _thick = 2;

            draw_set_color(_col);
            draw_set_alpha(_a);

            draw_rectangle(_gx1, _gy1, _gx1 + _len, _gy1 + _thick, false);
            draw_rectangle(_gx1, _gy1, _gx1 + _thick, _gy1 + _len, false);
            draw_rectangle(_gx2 - _len, _gy1, _gx2, _gy1 + _thick, false);
            draw_rectangle(_gx2 - _thick, _gy1, _gx2, _gy1 + _len, false);
            draw_rectangle(_gx1, _gy2 - _thick, _gx1 + _len, _gy2, false);
            draw_rectangle(_gx1, _gy2 - _len, _gx1 + _thick, _gy2, false);
            draw_rectangle(_gx2 - _len, _gy2 - _thick, _gx2, _gy2, false);
            draw_rectangle(_gx2 - _thick, _gy2 - _len, _gx2, _gy2, false);

            draw_set_alpha(1);
        }
    }

    // ШАГ 4: инвентарь
    else if (_t.step == 4) {
        var _ks = 52;
        var _kx = _cx - _ks * 0.5;
        var _ky = _top_y;

        draw_set_alpha(_a);

        draw_set_color(c_black);
        draw_rectangle(_kx + 2, _ky + 2, _kx + _ks + 2, _ky + _ks + 2, false);
        draw_set_color(make_color_rgb(40, 36, 30));
        draw_rectangle(_kx, _ky, _kx + _ks, _ky + _ks, false);

        draw_set_color(merge_color(make_color_rgb(200, 170, 90), make_color_rgb(255, 225, 120), _pulse));
        draw_rectangle(_kx, _ky, _kx + _ks, _ky + _ks, true);

        draw_set_font(fnt_ithaca);
        draw_set_halign(fa_center);
        draw_set_valign(fa_middle);
        draw_set_color(c_white);
        draw_text(_kx + _ks * 0.5, _ky + _ks * 0.5, "I");

        draw_text(_cx, _ky + _ks + 24, "Нажми I - открой инвентарь");
        draw_set_alpha(1);
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_alpha(1);
}