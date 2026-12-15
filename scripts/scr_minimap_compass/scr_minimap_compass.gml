/// @function scr_minimap_draw()
/// Рисует мини-карту с компасом в правом нижнем углу GUI
function scr_minimap_draw() {
    if (!instance_exists(obj_gawain)) return;

    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();

    var _pw = 196;
    var _ph = 166;
    var _px = _gw - _pw - 16;
    var _py = _gh - _ph - 16;

    // --- Панель ---
    draw_set_color(make_color_rgb(20, 20, 26));
    draw_set_alpha(0.90);
    draw_rectangle(_px, _py, _px + _pw, _py + _ph, false);
    draw_set_alpha(1);

    draw_set_color(make_color_rgb(90, 85, 70));
    draw_rectangle(_px, _py, _px + _pw, _py + _ph, true);

    // --- Область карты (под пропорции комнаты 16:9) ---
    var _mx = _px + 10;
    var _my = _py + 10;
    var _mw = _pw - 20; // 176
    var _mh = 99;       // 176 / 1.777 ≈ 99

    draw_set_color(make_color_rgb(42, 48, 32));
    draw_rectangle(_mx, _my, _mx + _mw, _my + _mh, false);
    draw_set_color(make_color_rgb(70, 75, 60));
    draw_rectangle(_mx, _my, _mx + _mw, _my + _mh, true);

    // Масштаб комнаты в карту (сохраняем пропорции)
    var _rw = max(1, room_width);
    var _rh = max(1, room_height);
    var _sc = min(_mw / _rw, _mh / _rh);
    var _map_w = _rw * _sc;
    var _map_h = _rh * _sc;
    var _ox = _mx + (_mw - _map_w) * 0.5;
    var _oy = _my + (_mh - _map_h) * 0.5;

    // --- Метки сторон света по краям карты ---
    draw_set_font(fnt_item_small);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    draw_set_color(make_color_rgb(215, 195, 130));
    draw_text(_mx + _mw * 0.5, _my + 7, "С");
    draw_text(_mx + _mw * 0.5, _my + _mh - 7, "Ю");
    draw_text(_mx + 7, _my + _mh * 0.5, "З");
    draw_text(_mx + _mw - 7, _my + _mh * 0.5, "В");

    // --- Объекты на карте ---
    // Бочки и ящики
    draw_set_color(make_color_rgb(155, 120, 70));
    with (obj_barrel) {
        var _dx = _ox + clamp(x, 0, room_width) * _sc;
        var _dy = _oy + clamp(y, 0, room_height) * _sc;
        draw_rectangle(_dx - 1, _dy - 1, _dx + 1, _dy + 1, false);
    }
    draw_set_color(make_color_rgb(175, 140, 85));
    with (obj_box) {
        var _dx = _ox + clamp(x, 0, room_width) * _sc;
        var _dy = _oy + clamp(y, 0, room_height) * _sc;
        draw_rectangle(_dx - 1, _dy - 1, _dx + 1, _dy + 1, false);
    }

    // Предметы на земле
    draw_set_color(make_color_rgb(110, 220, 245));
    with (obj_item) {
        var _dx = _ox + clamp(x, 0, room_width) * _sc;
        var _dy = _oy + clamp(y, 0, room_height) * _sc;
        draw_rectangle(_dx - 1, _dy - 1, _dx + 1, _dy + 1, false);
    }

    // Демоны
    with (obj_demon) {
        if (!is_dying && hp > 0) {
            var _dx = _ox + clamp(x, 0, room_width) * _sc;
            var _dy = _oy + clamp(y, 0, room_height) * _sc;
            draw_set_color(make_color_rgb(215, 50, 60));
            draw_rectangle(_dx - 2, _dy - 2, _dx + 2, _dy + 2, false);
        }
    }

    // --- Прямоугольник текущего обзора камеры ---
    if (view_enabled && view_camera[0] != -1) {
        var _cam = view_camera[0];
        var _vx = camera_get_view_x(_cam);
        var _vy = camera_get_view_y(_cam);
        var _vw = camera_get_view_width(_cam);
        var _vh = camera_get_view_height(_cam);

        var _cx1 = _ox + _vx * _sc;
        var _cy1 = _oy + _vy * _sc;
        var _cx2 = _ox + (_vx + _vw) * _sc;
        var _cy2 = _oy + (_vy + _vh) * _sc;

        draw_set_color(make_color_rgb(255, 235, 160));
        draw_set_alpha(0.75);
        draw_rectangle(clamp(_cx1, _ox, _ox + _map_w), clamp(_cy1, _oy, _oy + _map_h),
                        clamp(_cx2, _ox, _ox + _map_w), clamp(_cy2, _oy, _oy + _map_h), true);
        draw_set_alpha(1);
    }

    // --- Главный герой (пульсирующая точка + направление взгляда) ---
    var _pdx = _ox + clamp(obj_gawain.x, 0, room_width) * _sc;
    var _pdy = _oy + clamp(obj_gawain.y, 0, room_height) * _sc;

    var _pulse = 0.5 + 0.5 * sin(current_time * 0.008);
    draw_set_color(make_color_rgb(255, 225, 90));
    draw_set_alpha(0.35 + 0.35 * _pulse);
    draw_circle(_pdx, _pdy, 4.5 + _pulse * 1.5, false);
    draw_set_alpha(1);

    // Точка героя
    draw_set_color(make_color_rgb(255, 245, 170));
    draw_rectangle(_pdx - 2, _pdy - 2, _pdx + 2, _pdy + 2, false);
    draw_set_color(make_color_rgb(45, 30, 10));
    draw_rectangle(_pdx - 2, _pdy - 2, _pdx + 2, _pdy + 2, true);

    // Указатель направления взгляда
    var _fdir = (obj_gawain.facing >= 0) ? 0 : 180;
    var _lx = _pdx + lengthdir_x(6, _fdir);
    var _ly = _pdy + lengthdir_y(6, _fdir);
    draw_set_color(make_color_rgb(255, 240, 140));
    draw_line_width(_pdx, _pdy, _lx, _ly, 2);

    // --- Нижняя полоса: координаты, зум и компас ---
    var _strip_y = _py + 118;

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(fnt_item_small);

    var _zoom_val = 1.0;
    if (variable_instance_exists(obj_gawain.id, "cam_zoom_cur")) {
        _zoom_val = obj_gawain.cam_zoom_cur;
    }

    draw_set_color(make_color_rgb(195, 195, 210));
    draw_text(_px + 10, _strip_y, "X: " + string(round(obj_gawain.x)) + "  Y: " + string(round(obj_gawain.y)));
    draw_set_color(make_color_rgb(150, 205, 165));
    draw_text(_px + 10, _strip_y + 18, "Обзор: " + string(round(_zoom_val * 100)) + "%");
    draw_set_color(make_color_rgb(140, 140, 155));
    draw_text(_px + 10, _strip_y + 34, "Tab - обзор");

    // --- Компас (справа внизу панели) ---
    var _ccx = _px + _pw - 34;
    var _ccy = _py + _ph - 34;
    var _rad = 13;

    // Фон и кольцо компаса
    draw_set_color(make_color_rgb(28, 28, 36));
    draw_circle(_ccx, _ccy, _rad + 4, false);
    draw_set_color(make_color_rgb(110, 95, 65));
    draw_circle(_ccx, _ccy, _rad + 4, true);
    draw_set_color(make_color_rgb(65, 65, 78));
    draw_circle(_ccx, _ccy, _rad, true);

    // Деления С/В/Ю/З
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);
    draw_set_color(make_color_rgb(225, 200, 130));
    draw_text(_ccx, _ccy - _rad - 9, "С");
    draw_text(_ccx, _ccy + _rad + 9, "Ю");
    draw_text(_ccx - _rad - 9, _ccy, "З");
    draw_text(_ccx + _rad + 9, _ccy, "В");

    // Стрелка компаса (север — красный, юг — светлый)
    draw_set_color(make_color_rgb(220, 65, 60));
    draw_triangle(_ccx, _ccy - 9, _ccx - 4, _ccy + 1, _ccx + 4, _ccy + 1, false);

    draw_set_color(make_color_rgb(205, 205, 215));
    draw_triangle(_ccx, _ccy + 9, _ccx - 4, _ccy - 1, _ccx + 4, _ccy - 1, false);

    // Центральная ось
    draw_set_color(make_color_rgb(30, 30, 38));
    draw_circle(_ccx, _ccy, 2, false);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}