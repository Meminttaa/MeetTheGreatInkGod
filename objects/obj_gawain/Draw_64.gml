// ============================================================================
// obj_gawain :: Draw GUI
// ============================================================================

// --- Страховка ---
if (!variable_instance_exists(id, "minimap_visible")) minimap_visible = true;
if (!variable_instance_exists(id, "inventory_open"))  inventory_open  = false;

var _name_input_active = variable_global_exists("name_input")
    && variable_struct_exists(global.name_input, "active")
    && global.name_input.active;

var _level_up_active = variable_global_exists("level_up")
    && is_struct(global.level_up)
    && global.level_up.active;

// ============================================================================
// МИНИ-КАРТА
// ============================================================================
if (!variable_instance_exists(id, "minimap_slide"))   minimap_slide   = 0;
if (!variable_instance_exists(id, "minimap_visible")) minimap_visible = true;
if (!variable_instance_exists(id, "inventory_open"))  inventory_open  = false;

if (!inventory_open && !_level_up_active && minimap_slide > 0.01) {
    scr_minimap_draw();
}

if (!variable_instance_exists(id, "ground_info_t"))      ground_info_t      = 0;
if (!variable_instance_exists(id, "ground_info_data"))   ground_info_data   = undefined;

var _L = scr_inv_ui_layout();
var _death_active = variable_global_exists("death_screen") && global.death_screen.active;

// ============================================================================
// ЧАСТЬ 0: ХП-БАРЫ МОНСТРОВ И ВОРА
// ============================================================================
if (!inventory_open && !_level_up_active && (instance_exists(obj_demon) || instance_exists(obj_thief))) {
    var _cam = view_camera[0];
    var _vx = camera_get_view_x(_cam);
    var _vy = camera_get_view_y(_cam);
    var _vw = camera_get_view_width(_cam);
    var _vh = camera_get_view_height(_cam);

    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();

    var _scale_x = _gw / max(1, _vw);
    var _scale_y = _gh / max(1, _vh);

    // --- Демоны ---
    with (obj_demon) {
        if (hp_bar_alpha > 0.01) {
            var _gx = (x - _vx) * _scale_x;
            var _gy = (bbox_top - 6 - _vy) * _scale_y;

            var _bw = 40;
            var _bh = 6;

            var _bx = round(_gx - _bw * 0.5);
            var _by = round(_gy);

            draw_set_alpha(hp_bar_alpha);

            draw_set_color(make_color_rgb(20, 14, 18));
            draw_rectangle(_bx - 1, _by - 1, _bx + _bw + 1, _by + _bh + 1, false);

            var _ratio_disp = clamp(hp_display / max(1, max_hp), 0, 1);
            var _ratio_hp   = clamp(hp / max(1, max_hp), 0, 1);

            draw_set_color(make_color_rgb(235, 190, 110));
            draw_rectangle(_bx, _by, _bx + _bw * _ratio_disp, _by + _bh, false);

            draw_set_color(make_color_rgb(190, 45, 55));
            draw_rectangle(_bx, _by, _bx + _bw * _ratio_hp, _by + _bh, false);

            draw_set_color(make_color_rgb(90, 75, 75));
            draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, true);

            draw_set_alpha(1);
        }
    }

    // --- Воры ---
    with (obj_thief) {
        if (hp_bar_alpha > 0.01 && !is_dying) {
            var _gx = (x - _vx) * _scale_x;
            var _gy = (bbox_top - 10 - _vy) * _scale_y;

            var _bw = 40;
            var _bh = 6;

            var _bx = round(_gx - _bw * 0.5);
            var _by = round(_gy);

            draw_set_alpha(hp_bar_alpha);

            draw_set_color(make_color_rgb(20, 14, 18));
            draw_rectangle(_bx - 1, _by - 1, _bx + _bw + 1, _by + _bh + 1, false);

            var _ratio_disp = clamp(hp_display / max(1, max_hp), 0, 1);
            var _ratio_hp   = clamp(hp / max(1, max_hp), 0, 1);

            draw_set_color(make_color_rgb(235, 190, 110));
            draw_rectangle(_bx, _by, _bx + _bw * _ratio_disp, _by + _bh, false);

            draw_set_color(make_color_rgb(190, 45, 55));
            draw_rectangle(_bx, _by, _bx + _bw * _ratio_hp, _by + _bh, false);

            draw_set_color(make_color_rgb(90, 75, 75));
            draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, true);

            // Монетка с числом украденного
            var _stolen = stolen_total;
            if (_stolen > 0) {
                var _coin_cx = _bx - 10;
                var _coin_cy = _by + _bh * 0.5;

                draw_set_color(make_color_rgb(40, 22, 12));
                draw_circle(_coin_cx, _coin_cy, 5.0, false);
                draw_set_color(make_color_rgb(196, 138, 32));
                draw_circle(_coin_cx, _coin_cy, 4.0, false);
                draw_set_color(make_color_rgb(242, 193, 78));
                draw_circle(_coin_cx, _coin_cy, 2.8, false);
                draw_set_color(make_color_rgb(255, 232, 150));
                draw_circle(_coin_cx - 1, _coin_cy - 1, 1.0, false);

                draw_set_font(fnt_ithaca_small);
                draw_set_halign(fa_right);
                draw_set_valign(fa_middle);
                scr_draw_text_outline(_coin_cx - 7, _coin_cy, string(_stolen), c_white, c_black);
                draw_set_halign(fa_left);
                draw_set_valign(fa_top);
            }

            draw_set_alpha(1);
        }
    }
}

// ============================================================================
// ЧАСТЬ 1: HUD ГЕРОЯ + баффы
// ============================================================================
if (!_level_up_active) {
    scr_draw_hud_medieval();
    scr_buff_draw();
}

// ============================================================================
// ЧАСТЬ 2: ИНВЕНТАРЬ
// ============================================================================
if (inventory_open) {
    scr_inv_draw_ui();
}

// ============================================================================
// ЧАСТЬ 3: ОКОШКО ИНФОРМАЦИИ О ПРЕДМЕТЕ НА ЗЕМЛЕ
// ============================================================================
if (!inventory_open && !_level_up_active && ground_info_t > 0.01 && ground_info_data != undefined) {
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

    draw_set_font(fnt_ithaca);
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
        if (ground_info_data.stats.hp != 0)     _stats_str += "HP: +" + string(ground_info_data.stats.hp) + "\n";
        if (ground_info_data.stats.damage != 0) _stats_str += "Урон: +" + string(ground_info_data.stats.damage) + "\n";
        if (ground_info_data.stats.speed != 0)  _stats_str += "Скорость: +" + string(ground_info_data.stats.speed) + "\n";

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

// ============================================================================
// ЧАСТЬ 4: ТУТОРИАЛ
// ============================================================================
if (!_level_up_active
    && variable_global_exists("tutorial")
    && !is_undefined(global.tutorial)
    && global.tutorial != noone
    && is_struct(global.tutorial)) {
    scr_tutorial_draw();
}

// ============================================================================
// ЧАСТЬ 5: DEV-ПАНЕЛЬ
// ============================================================================
scr_debug_draw();

// ============================================================================
// ЧАСТЬ 6: ЭКРАН СМЕРТИ
// ============================================================================
if (variable_global_exists("death_screen") && global.death_screen.active) {
    scr_death_screen_draw();
}

// ============================================================================
// ЧАСТЬ 7: ОКНО ВВОДА ИМЕНИ
// ============================================================================
scr_name_input_draw();

// ============================================================================
// ЧАСТЬ 8: МЕНЮ ПОВЫШЕНИЯ УРОВНЯ (самый верхний слой)
// ============================================================================
scr_level_up_draw();