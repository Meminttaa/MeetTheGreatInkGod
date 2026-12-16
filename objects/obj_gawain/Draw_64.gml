// ============================================================================
// obj_gawain :: Draw GUI
// ============================================================================

if (!inventory_open) {
    scr_minimap_draw();
}

if (!variable_instance_exists(id, "ground_info_t")) ground_info_t = 0;
if (!variable_instance_exists(id, "ground_info_data")) ground_info_data = undefined;

var _L = scr_inv_ui_layout();
var _death_active = variable_global_exists("death_screen") && global.death_screen.active;

// === ЧАСТЬ 0: ХП-БАРЫ МОНСТРОВ (в экранных пикселях) ===
if (!inventory_open && instance_exists(obj_demon)) {
    var _cam = view_camera[0];
    var _vx = camera_get_view_x(_cam);
    var _vy = camera_get_view_y(_cam);
    var _vw = camera_get_view_width(_cam);
    var _vh = camera_get_view_height(_cam);

    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();

    var _scale_x = _gw / max(1, _vw);
    var _scale_y = _gh / max(1, _vh);

    with (obj_demon) {
        if (hp_bar_alpha > 0.01) {
            var _gx = (x - _vx) * _scale_x;
            var _gy = (bbox_top - 6 - _vy) * _scale_y;

            var _bw = 40;
            var _bh = 6;

            var _bx = round(_gx - _bw * 0.5);
            var _by = round(_gy);

            draw_set_alpha(hp_bar_alpha);

            // Фон
            draw_set_color(make_color_rgb(20, 14, 18));
            draw_rectangle(_bx - 1, _by - 1, _bx + _bw + 1, _by + _bh + 1, false);

            var _ratio_disp = clamp(hp_display / max(1, max_hp), 0, 1);
            var _ratio_hp = clamp(hp / max(1, max_hp), 0, 1);

            // Светлый след от недавнего урона
            draw_set_color(make_color_rgb(235, 190, 110));
            draw_rectangle(_bx, _by, _bx + _bw * _ratio_disp, _by + _bh, false);

            // Текущее HP
            draw_set_color(make_color_rgb(190, 45, 55));
            draw_rectangle(_bx, _by, _bx + _bw * _ratio_hp, _by + _bh, false);

            // Рамка
            draw_set_color(make_color_rgb(90, 75, 75));
            draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, true);

            draw_set_alpha(1);
        }
    }
}

// === ЧАСТЬ 1: HUD ГЕРОЯ (medieval style) ===
scr_draw_hud_medieval();

// === ЧАСТЬ 2: ИНВЕНТАРЬ ===
if (inventory_open) {
    var _inv_len = array_length(inventory);

    draw_set_alpha(0.35);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _L.gui_w, _L.gui_h, false);
    draw_set_alpha(1);

    draw_set_color(make_color_rgb(24, 24, 30));
    draw_set_alpha(0.94);
    draw_rectangle(_L.px, _L.py, _L.px + _L.panel_w, _L.py + _L.panel_h, false);
    draw_set_alpha(1);

    draw_set_color(make_color_rgb(90, 85, 70));
    draw_rectangle(_L.px, _L.py, _L.px + _L.panel_w, _L.py + _L.panel_h, true);

    draw_set_font(fnt_item);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    draw_set_color(make_color_rgb(225, 200, 130));
    draw_text(_L.px + _L.pad, _L.py + 14, "ИНВЕНТАРЬ");

    draw_set_color(make_color_rgb(150, 150, 160));
    draw_text(_L.px + _L.pad + 150, _L.py + 14, "I / ESC - закрыть");

    for (var i = 0; i < _L.rows * _L.cols; i++) {
        var _col = i mod _L.cols;
        var _row = i div _L.cols;

        var _sx = _L.gx + _col * (_L.slot_w + _L.gap);
        var _sy = _L.gy + _row * (_L.slot_h + _L.gap);

        var _is_selected = (i == selected_slot);
        var _has_item = (i < _inv_len);
        var _is_dragged_from = (drag_active && i == drag_index);

        if (_is_dragged_from) {
            draw_set_color(make_color_rgb(24, 24, 28));
        } else if (_is_selected) {
            draw_set_color(make_color_rgb(52, 48, 38));
        } else {
            draw_set_color(make_color_rgb(34, 34, 42));
        }
        draw_rectangle(_sx, _sy, _sx + _L.slot_w, _sy + _L.slot_h, false);

        if (_is_selected) {
            draw_set_color(make_color_rgb(230, 200, 110));
            draw_rectangle(_sx, _sy, _sx + _L.slot_w, _sy + _L.slot_h, true);
            draw_rectangle(_sx + 1, _sy + 1, _sx + _L.slot_w - 1, _sy + _L.slot_h - 1, true);
        } else {
            draw_set_color(make_color_rgb(75, 75, 88));
            draw_rectangle(_sx, _sy, _sx + _L.slot_w, _sy + _L.slot_h, true);
        }

        if (_has_item && !_is_dragged_from) {
            var _slot = inventory[i];

            if (_slot.sprite != -1) {
                var _sw = sprite_get_width(_slot.sprite);
                var _sh = sprite_get_height(_slot.sprite);
                var _sc = min(40 / max(1, _sw), 40 / max(1, _sh), 1);

                var _ox = sprite_get_xoffset(_slot.sprite) * _sc;
                var _oy = sprite_get_yoffset(_slot.sprite) * _sc;

                var _sprite_x = _sx + _L.slot_w * 0.5 - (_sw * _sc * 0.5) + _ox;
                var _sprite_y = _sy + _L.slot_h * 0.5 - (_sh * _sc * 0.5) + _oy;

                draw_sprite_ext(_slot.sprite, 0, _sprite_x, _sprite_y, _sc, _sc, 0, c_white, 1);
            }

            draw_set_font(fnt_item);
            draw_set_halign(fa_right);
            draw_set_valign(fa_bottom);

            var _qty_str = "x" + string(_slot.quantity);
            scr_draw_text_outline(_sx + _L.slot_w - 4, _sy + _L.slot_h - 4, _qty_str, c_white, c_black);
        }
    }

    // Панель описания справа
    draw_set_color(make_color_rgb(30, 30, 38));
    draw_rectangle(_L.dx, _L.dy, _L.dx + _L.detail_w, _L.dy + _L.grid_h, false);
    draw_set_color(make_color_rgb(70, 70, 82));
    draw_rectangle(_L.dx, _L.dy, _L.dx + _L.detail_w, _L.dy + _L.grid_h, true);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    if (_inv_len > 0 && selected_slot < _inv_len) {
        var _sel = inventory[selected_slot];
        var _tx = _L.dx + 14;
        var _ty = _L.dy + 14;

        draw_set_color(make_color_rgb(240, 215, 140));
        draw_text_ext(_tx, _ty, string(_sel.name), 18, _L.detail_w - 28);
        _ty += 28;

        draw_set_color(make_color_rgb(210, 210, 220));
        draw_text_ext(_tx, _ty, string(_sel.description), 16, _L.detail_w - 28);
        _ty += 70;

        if (string(_sel.effect_text) != "") {
            draw_set_color(make_color_rgb(150, 220, 150));
            draw_text_ext(_tx, _ty, string(_sel.effect_text), 16, _L.detail_w - 28);
            _ty += 56;
        }

        if (_sel.edible) {
            draw_set_color(make_color_rgb(180, 230, 255));
            var _stats_str = "";
            if (_sel.stats.hp != 0) _stats_str += "HP: +" + string(_sel.stats.hp) + "\n";
            if (_sel.stats.damage != 0) _stats_str += "Урон: +" + string(_sel.stats.damage) + "\n";
            if (_sel.stats.speed != 0) _stats_str += "Скорость: +" + string(_sel.stats.speed) + "\n";
            draw_text_ext(_tx, _ty, _stats_str, 16, _L.detail_w - 28);
            _ty += 60;
        }

        draw_set_color(make_color_rgb(200, 190, 150));
        draw_text(_tx, _L.dy + _L.grid_h - 70, "Цена: " + string(_sel.price));

        draw_set_color(make_color_rgb(235, 235, 240));
        if (_sel.edible) {
            draw_text(_tx, _L.dy + _L.grid_h - 46, "[E] Использовать");
        } else {
            draw_set_color(make_color_rgb(120, 120, 130));
            draw_text(_tx, _L.dy + _L.grid_h - 46, "[E] Нельзя использовать");
        }

        draw_set_color(make_color_rgb(235, 235, 240));
        draw_text(_tx, _L.dy + _L.grid_h - 24, "[R] Выбросить | ЛКМ - перетащить");
    } else {
        draw_set_color(make_color_rgb(130, 130, 140));
        draw_text(_L.dx + 14, _L.dy + 14, "Инвентарь пуст.");
    }

    draw_set_halign(fa_center);
    draw_set_valign(fa_top);
    draw_set_color(make_color_rgb(180, 180, 190));
    draw_text(_L.px + _L.panel_w * 0.5, _L.py + _L.panel_h - 24, "Мышь / Стрелки - выбор | ЛКМ - тащить | E - использовать | R - выбросить | I / ESC - закрыть");

    if (drag_active && drag_item != undefined) {
        var _mx = device_mouse_x_to_gui(0);
        var _my = device_mouse_y_to_gui(0);

        if (drag_item.sprite != -1) {
            var _sw = sprite_get_width(drag_item.sprite);
            var _sh = sprite_get_height(drag_item.sprite);
            var _sc = min(44 / max(1, _sw), 44 / max(1, _sh), 1);
            draw_sprite_ext(drag_item.sprite, 0, _mx, _my, _sc, _sc, 0, c_white, 0.9);
        }

        draw_set_font(fnt_item);
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        scr_draw_text_outline(_mx + 14, _my - 8, "x" + string(drag_item.quantity), c_white, c_black);
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// === ЧАСТЬ 3: ВЫЕЗЖАЮЩЕЕ ОКОШКО ИНФОРМАЦИИ О ПРЕДМЕТЕ НА ЗЕМЛЕ ===
if (!inventory_open && ground_info_t > 0.01 && ground_info_data != undefined) {
    var _w = 370;
    var _h = 250;

    var _ease = 1 - power(1 - clamp(ground_info_t, 0, 1), 3);
    var _win_x = lerp(-_w - 20, 20, _ease);
    var _win_y = _L.gui_h - _h - 24;

    draw_set_color(make_color_rgb(24, 24, 30));
    draw_set_alpha(0.94 * ground_info_t);
    draw_rectangle(_win_x, _win_y, _win_x + _w, _win_y + _h, false);
    draw_set_alpha(1);

    draw_set_color(make_color_rgb(215, 185, 105));
    draw_set_alpha(0.85 * ground_info_t);
    draw_rectangle(_win_x, _win_y, _win_x + _w, _win_y + _h, true);
    draw_set_alpha(1);

    draw_set_font(fnt_item);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    var _tx = _win_x + 16;
    var _ty = _win_y + 14;
    var _wrap_w = _w - 32;

    var _title = ground_info_data.name + " x" + string(ground_info_data.quantity);
    scr_draw_text_outline(_tx, _ty, _title, make_color_rgb(245, 220, 145), c_black);
    _ty += 22;

    if (string(ground_info_data.desc) != "") {
        var _desc = string(ground_info_data.desc);
        draw_set_color(c_black);
        draw_text_ext(_tx + 1, _ty + 1, _desc, 12, _wrap_w);
        draw_set_color(make_color_rgb(205, 205, 215));
        draw_text_ext(_tx, _ty, _desc, 12, _wrap_w);

        _ty += string_height_ext(_desc, 12, _wrap_w) + 10;
    }

    if (string(ground_info_data.effect) != "") {
        var _eff = string(ground_info_data.effect);
        draw_set_color(c_black);
        draw_text_ext(_tx + 1, _ty + 1, _eff, 12, _wrap_w);
        draw_set_color(make_color_rgb(150, 220, 150));
        draw_text_ext(_tx, _ty, _eff, 12, _wrap_w);

        _ty += string_height_ext(_eff, 12, _wrap_w) + 10;
    }

    if (ground_info_data.edible) {
        var _stats_str = "";
        if (ground_info_data.stats.hp != 0) _stats_str += "HP: +" + string(ground_info_data.stats.hp) + "\n";
        if (ground_info_data.stats.damage != 0) _stats_str += "Урон: +" + string(ground_info_data.stats.damage) + "\n";
        if (ground_info_data.stats.speed != 0) _stats_str += "Скорость: +" + string(ground_info_data.stats.speed) + "\n";

        if (_stats_str != "") {
            draw_set_color(make_color_rgb(175, 225, 255));
            draw_text_ext(_tx, _ty, _stats_str, 14, _wrap_w);
        }
    }

    draw_set_color(make_color_rgb(200, 190, 150));
    draw_text(_tx, _win_y + _h - 44, "Цена: " + string(ground_info_data.price));

    draw_set_color(make_color_rgb(235, 235, 240));
    draw_text(_tx, _win_y + _h - 24, "[E] / ЛКМ - подобрать");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

// === ЧАСТЬ 4: ТУТОРИАЛ (поверх HUD, мини-карты и окошка предмета; под Dev-панелью) ===
scr_tutorial_draw();

// === ЧАСТЬ 5: DEV-ПАНЕЛЬ (самая верхняя) ===
scr_debug_draw();

// === ЧАСТЬ 6: ЭКРАН СМЕРТИ ===
if (variable_global_exists("death_screen") && global.death_screen.active) {
    scr_death_screen_draw();
}

// === ЧАСТЬ 7: ОКНО ВВОДА ИМЕНИ (самый верхний слой) ===
scr_name_input_draw();