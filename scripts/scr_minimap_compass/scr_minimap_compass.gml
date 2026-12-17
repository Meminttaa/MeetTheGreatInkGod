/// @function scr_minimap_panel_rect()
function scr_minimap_panel_rect() {
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _pw = 228;
    var _ph = 154;

    var _slide = 1.0;
    if (instance_exists(obj_gawain) && variable_instance_exists(obj_gawain.id, "minimap_slide")) {
        _slide = clamp(obj_gawain.minimap_slide, 0, 1);
    }

    var _ease = 1 - power(1 - _slide, 3);
    var _x = lerp(_gw + 8, _gw - _pw - 16, _ease);
    var _y = _gh - _ph - 16;

    return { x: _x, y: _y, w: _pw, h: _ph };
}

/// @function scr_minimap_point_in_panel(mx, my)
function scr_minimap_point_in_panel(_mx, _my) {
    var _r = scr_minimap_panel_rect();
    return point_in_rectangle(_mx, _my, _r.x, _r.y, _r.x + _r.w, _r.y + _r.h);
}

/// @function scr_minimap_draw()
function scr_minimap_draw() {
    if (!instance_exists(obj_gawain)) return;

    var _r = scr_minimap_panel_rect();
    var _px = round(_r.x);
    var _py = round(_r.y);
    var _pw = _r.w;
    var _ph = _r.h;

    // Палитра старой бумаги (пергамент)
    var _col_ink       = make_color_rgb(68, 44, 26);
    var _col_ink_soft  = make_color_rgb(118, 90, 58);
    var _col_paper     = make_color_rgb(218, 198, 158);
    var _col_paper_mid = make_color_rgb(204, 182, 140);
    var _col_paper_dk  = make_color_rgb(176, 150, 108);
    var _col_grid      = make_color_rgb(182, 158, 118);

    // --- Тень под листом ---
    draw_set_color(c_black);
    draw_set_alpha(0.28);
    draw_rectangle(_px + 3, _py + 3, _px + _pw + 3, _py + _ph + 3, false);
    draw_set_alpha(1);

    // --- Базовый лист пергамента ---
    draw_set_color(_col_ink);
    draw_rectangle(_px - 1, _py - 1, _px + _pw + 1, _py + _ph + 1, false);

    draw_set_color(_col_paper_dk);
    draw_rectangle(_px, _py, _px + _pw, _py + _ph, false);

    draw_set_color(_col_paper);
    draw_rectangle(_px + 2, _py + 2, _px + _pw - 2, _py + _ph - 2, false);

    // Лёгкие затемнения-потёртости по краям (эффект старой бумаги)
    draw_set_color(_col_paper_dk);
    draw_set_alpha(0.45);
    draw_rectangle(_px + 2, _py + 2, _px + _pw - 2, _py + 7, false);
    draw_rectangle(_px + 2, _py + _ph - 7, _px + _pw - 2, _py + _ph - 2, false);
    draw_set_alpha(1);

    // Тонкая внутренняя рамка чернилами
    draw_set_color(_col_ink_soft);
    draw_rectangle(_px + 5, _py + 5, _px + _pw - 5, _py + _ph - 5, true);

    // "Надрывы" на углах листа (пиксельные вырезы)
    draw_set_color(_col_ink);
    draw_rectangle(_px, _py, _px + 4, _py + 2, false);
    draw_rectangle(_px, _py, _px + 2, _py + 4, false);
    draw_rectangle(_px + _pw - 4, _py, _px + _pw, _py + 2, false);
    draw_rectangle(_px + _pw - 2, _py, _px + _pw, _py + 4, false);
    draw_rectangle(_px, _py + _ph - 2, _px + 4, _py + _ph, false);
    draw_rectangle(_px, _py + _ph - 4, _px + 2, _py + _ph, false);
    draw_rectangle(_px + _pw - 4, _py + _ph - 2, _px + _pw, _py + _ph, false);
    draw_rectangle(_px + _pw - 2, _py + _ph - 4, _px + _pw, _py + _ph, false);

    // --- Заголовок на пергаменте ---
    draw_set_font(fnt_item);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(_col_ink);
    draw_text(_px + 10, _py + 8, "Карта");

    draw_set_font(fnt_item_small);
    draw_set_halign(fa_right);
    draw_set_color(_col_ink_soft);
    draw_text(_px + _pw - 10, _py + 11, "M");

    // --- Поле карты ---
    var _mx = _px + 10;
    var _my = _py + 26;
    var _mw = _pw - 20;
    var _mh = _ph - 36;

    draw_set_color(_col_paper_mid);
    draw_rectangle(_mx, _my, _mx + _mw, _my + _mh, false);

    // Тонкая сетка
    draw_set_color(_col_grid);
    var _grid_step = 32;
    for (var _gx = _mx + _grid_step; _gx < _mx + _mw; _gx += _grid_step) {
        draw_line_width(_gx, _my + 1, _gx, _my + _mh - 1, 1);
    }
    for (var _gy = _my + _grid_step; _gy < _my + _mh; _gy += _grid_step) {
        draw_line_width(_mx + 1, _gy, _mx + _mw - 1, _gy, 1);
    }

    // Рамка поля карты
    draw_set_color(_col_ink_soft);
    draw_rectangle(_mx, _my, _mx + _mw, _my + _mh, true);

    // Масштаб комнаты
    var _rw = max(1, room_width);
    var _rh = max(1, room_height);
    var _sc = min(_mw / _rw, _mh / _rh);
    var _map_w = _rw * _sc;
    var _map_h = _rh * _sc;
    var _ox = _mx + (_mw - _map_w) * 0.5;
    var _oy = _my + (_mh - _map_h) * 0.5;

    // --- Бочки и ящики (коричневые чернила) ---
    draw_set_color(_col_ink_soft);
    with (obj_barrel) {
        var _dx = _ox + clamp(x, 0, room_width) * _sc;
        var _dy = _oy + clamp(y, 0, room_height) * _sc;
        draw_rectangle(_dx - 1, _dy - 1, _dx + 1, _dy + 1, false);
    }
    with (obj_box) {
        var _dx = _ox + clamp(x, 0, room_width) * _sc;
        var _dy = _oy + clamp(y, 0, room_height) * _sc;
        draw_rectangle(_dx - 1, _dy - 1, _dx + 1, _dy + 1, false);
    }

    // --- Предметы на земле (сине-бирюзовые точки) ---
    draw_set_color(make_color_rgb(54, 114, 130));
    with (obj_item) {
        if (drop_landed) {
            var _dx = _ox + clamp(x, 0, room_width) * _sc;
            var _dy = _oy + clamp(y, 0, room_height) * _sc;
            draw_rectangle(_dx - 1, _dy - 1, _dx + 1, _dy + 1, false);
        }
    }

    // --- Демоны (красно-ржавые ромбы) ---
    draw_set_color(make_color_rgb(158, 46, 38));
    with (obj_demon) {
        if (!is_dying && hp > 0) {
            var _dx = _ox + clamp(x, 0, room_width) * _sc;
            var _dy = _oy + clamp(y, 0, room_height) * _sc;
            draw_triangle(_dx, _dy - 2, _dx - 2, _dy, _dx + 2, _dy, false);
            draw_triangle(_dx, _dy + 2, _dx - 2, _dy, _dx + 2, _dy, false);
        }
    }

    // --- Рамка текущего обзора камеры (чернильный контур) ---
    if (view_enabled && view_camera[0] != -1) {
        var _cam = view_camera[0];
        var _vx = camera_get_view_x(_cam);
        var _vy = camera_get_view_y(_cam);
        var _vw = camera_get_view_width(_cam);
        var _vh = camera_get_view_height(_cam);

        var _cx1 = clamp(_ox + _vx * _sc, _ox, _ox + _map_w);
        var _cy1 = clamp(_oy + _vy * _sc, _oy, _oy + _map_h);
        var _cx2 = clamp(_ox + (_vx + _vw) * _sc, _ox, _ox + _map_w);
        var _cy2 = clamp(_oy + (_vy + _vh) * _sc, _oy, _oy + _map_h);

        draw_set_color(_col_ink);
        draw_set_alpha(0.75);
        draw_rectangle(_cx1, _cy1, _cx2, _cy2, true);
        draw_set_alpha(1);
    }

    // --- Главный герой (тёмная метка + красная точка) ---
    var _pdx = _ox + clamp(obj_gawain.x, 0, room_width) * _sc;
    var _pdy = _oy + clamp(obj_gawain.y, 0, room_height) * _sc;

    var _fdir = (obj_gawain.facing >= 0) ? 0 : 180;
    var _lx = _pdx + lengthdir_x(5, _fdir);
    var _ly = _pdy + lengthdir_y(5, _fdir);

    draw_set_color(_col_ink);
    draw_line_width(_pdx, _pdy, _lx, _ly, 2);

    draw_set_color(_col_ink);
    draw_rectangle(_pdx - 3, _pdy - 3, _pdx + 3, _pdy + 3, false);
    draw_set_color(make_color_rgb(150, 40, 32));
    draw_rectangle(_pdx - 2, _pdy - 2, _pdx + 2, _pdy + 2, false);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}