/// @function scr_minimap_panel_rect()
function scr_minimap_panel_rect() {
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();

    var _slide  = 1.0;
    var _full_t = 0.0;
    if (instance_exists(obj_gawain)) {
        var _g = instance_find(obj_gawain, 0);
        if (variable_instance_exists(_g, "minimap_slide")) {
            _slide = clamp(_g.minimap_slide, 0, 1);
        }
        if (variable_instance_exists(_g, "minimap_full_t")) {
            _full_t = clamp(_g.minimap_full_t, 0, 1);
        }
    }

    var _pw_small = 228;
    var _ph_small = 154;
    var _ease = 1 - power(1 - _slide, 3);
    var _x_small = lerp(_gw + 8, _gw - _pw_small - 16, _ease);
    var _y_small = _gh - _ph_small - 16;

    var _margin_x = 80;
    var _margin_y = 60;
    var _pw_big = _gw - _margin_x * 2;
    var _ph_big = _gh - _margin_y * 2;
    var _x_big = _margin_x;
    var _y_big = _margin_y;

    var _x = lerp(_x_small, _x_big, _full_t);
    var _y = lerp(_y_small, _y_big, _full_t);
    var _w = lerp(_pw_small, _pw_big, _full_t);
    var _h = lerp(_ph_small, _ph_big, _full_t);

    return { x: _x, y: _y, w: _w, h: _h };
}

/// @function scr_minimap_point_in_panel(mx, my)
function scr_minimap_point_in_panel(_mx, _my) {
    var _r = scr_minimap_panel_rect();
    return point_in_rectangle(_mx, _my, _r.x, _r.y, _r.x + _r.w, _r.y + _r.h);
}

/// @function scr_minimap_draw()
function scr_minimap_draw() {
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);

    var _r = scr_minimap_panel_rect();
    var _px = round(_r.x);
    var _py = round(_r.y);
    var _pw = _r.w;
    var _ph = _r.h;

    var _col_ink       = make_color_rgb(68, 44, 26);
    var _col_ink_soft  = make_color_rgb(118, 90, 58);
    var _col_paper_mid = make_color_rgb(192, 172, 132);

    gpu_set_texfilter(false);

    // Фон панели
    var _mm_spr = asset_get_index("MiniMap");
    if (_mm_spr != -1) {
        var _sw = sprite_get_width(_mm_spr);
        var _sh = sprite_get_height(_mm_spr);
        var _sx = _pw / max(1, _sw);
        var _sy = _ph / max(1, _sh);

        draw_sprite_ext(_mm_spr, 0, _px + 3, _py + 3, _sx, _sy, 0, c_black, 0.28);
        draw_sprite_ext(_mm_spr, 0, _px, _py, _sx, _sy, 0, make_color_rgb(234, 226, 212), 1);
    } else {
        draw_set_color(c_black);
        draw_set_alpha(0.28);
        draw_rectangle(_px + 3, _py + 3, _px + _pw + 3, _py + _ph + 3, false);
        draw_set_alpha(1);
        draw_set_color(_col_ink);
        draw_rectangle(_px - 1, _py - 1, _px + _pw + 1, _py + _ph + 1, false);
        draw_set_color(_col_paper_mid);
        draw_rectangle(_px, _py, _px + _pw, _py + _ph, false);
    }

    var _mx = _px + 10;
    var _my = _py + 14;
    var _mw = _pw - 20;
    var _mh = _ph - 24;

    var _rw = max(1, room_width);
    var _rh = max(1, room_height);
    var _sc = min(_mw / _rw, _mh / _rh);
    var _map_w = _rw * _sc;
    var _map_h = _rh * _sc;
    var _ox = _mx + (_mw - _map_w) * 0.5;
    var _oy = _my + (_mh - _map_h) * 0.5;

    // Бочки/сундуки
    draw_set_color(_col_ink_soft);
    with (obj_barrel) {
        var _dx = _ox + clamp(x, 0, room_width) * _sc;
        var _dy = _oy + clamp(y, 0, room_height) * _sc;
        draw_rectangle(_dx - 1, _dy - 1, _dx + 1, _dy + 1, false);
    }
    with (obj_chest) {
        var _dx = _ox + clamp(x, 0, room_width) * _sc;
        var _dy = _oy + clamp(y, 0, room_height) * _sc;
        draw_rectangle(_dx - 1, _dy - 1, _dx + 1, _dy + 1, false);
    }

    // Предметы
    draw_set_color(make_color_rgb(54, 114, 130));
    with (obj_item) {
        if (variable_instance_exists(id, "drop_landed") && drop_landed) {
            var _dx = _ox + clamp(x, 0, room_width) * _sc;
            var _dy = _oy + clamp(y, 0, room_height) * _sc;
            draw_rectangle(_dx - 1, _dy - 1, _dx + 1, _dy + 1, false);
        }
    }

    // NPC — голубые точки
    draw_set_color(make_color_rgb(80, 180, 235));
    with (obj_npc_base) {
        if (!variable_instance_exists(id, "is_dead") || !is_dead) {
            var _dx = _ox + clamp(x, 0, room_width) * _sc;
            var _dy = _oy + clamp(y, 0, room_height) * _sc;
            draw_circle(_dx, _dy, 1.8, false);
        }
    }

    // Демоны — красные ромбы
    var _obj_demon_id = asset_get_index("obj_demon");
    if (_obj_demon_id != -1) {
        draw_set_color(make_color_rgb(158, 46, 38));
        with (_obj_demon_id) {
            var _dying = variable_instance_exists(id, "is_dying") ? is_dying : false;
            var _hp    = variable_instance_exists(id, "hp") ? hp : 1;
            if (!_dying && _hp > 0) {
                var _dx = _ox + clamp(x, 0, room_width) * _sc;
                var _dy = _oy + clamp(y, 0, room_height) * _sc;
                draw_triangle(_dx, _dy - 2, _dx - 2, _dy, _dx + 2, _dy, false);
                draw_triangle(_dx, _dy + 2, _dx - 2, _dy, _dx + 2, _dy, false);
            }
        }
    }

    // Вор — бардовый квадрат
    var _obj_thief_id = asset_get_index("obj_thief");
    if (_obj_thief_id != -1) {
        draw_set_color(make_color_rgb(128, 20, 62));
        with (_obj_thief_id) {
            var _dying = variable_instance_exists(id, "is_dying") ? is_dying : false;
            var _hp    = variable_instance_exists(id, "hp") ? hp : 1;
            if (!_dying && _hp > 0) {
                var _dx = _ox + clamp(x, 0, room_width) * _sc;
                var _dy = _oy + clamp(y, 0, room_height) * _sc;
                draw_rectangle(_dx - 2, _dy - 2, _dx + 2, _dy + 2, false);
            }
        }
    }

    // Герой
    var _pdx = _ox + clamp(_g.x, 0, room_width) * _sc;
    var _pdy = _oy + clamp(_g.y, 0, room_height) * _sc;

    draw_set_color(c_white);
    draw_set_alpha(1);

    var _icon = asset_get_index("GawainMiniMapIcon");
    if (_icon != -1) {
        var _iw = sprite_get_width(_icon);
        var _ih = sprite_get_height(_icon);
        draw_sprite_ext(_icon, 0, _pdx - _iw * 0.5, _pdy - _ih * 0.5, 1, 1, 0, c_white, 1);
    } else {
        draw_set_color(_col_ink);
        draw_rectangle(_pdx - 3, _pdy - 3, _pdx + 3, _pdy + 3, false);
        draw_set_color(make_color_rgb(150, 40, 32));
        draw_rectangle(_pdx - 2, _pdy - 2, _pdx + 2, _pdy + 2, false);
    }

    draw_set_color(c_white);
    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}