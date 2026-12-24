/// @function scr_debug_button(x, y, w, h, text, toggled)
function scr_debug_button(_x, _y, _w, _h, _text, _toggled = false) {
    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);
    var _hov = point_in_rectangle(_mx, _my, _x, _y, _x + _w, _y + _h);

    if (_toggled) {
        draw_set_color(make_color_rgb(78, 66, 42));
    } else if (_hov) {
        draw_set_color(make_color_rgb(60, 60, 74));
    } else {
        draw_set_color(make_color_rgb(38, 38, 48));
    }
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);

    draw_set_color(_hov ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
    draw_rectangle(_x, _y, _x + _w, _y + _h, true);

    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    draw_set_color(c_black);
    draw_text(_x + _w * 0.5 + 1, _y + _h * 0.5 + 1, _text);
    draw_set_color(c_white);
    draw_text(_x + _w * 0.5, _y + _h * 0.5, _text);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    return (_hov && mouse_check_button_pressed(mb_left));
}

/// @function scr_debug_spawn_demon(x, y, hp_val)
function scr_debug_spawn_demon(_x, _y, _hp_val) {
    _x = clamp(_x, 32, room_width - 32);
    _y = clamp(_y, 32, room_height - 32);

    var _depth = 0;
    if (instance_exists(obj_gawain)) {
        var _g = instance_find(obj_gawain, 0);
        _depth = _g.depth;
    }

    var _d = instance_create_depth(_x, _y, _depth, obj_demon);
    _d.hp = max(1, _hp_val);
    _d.max_hp = max(1, _hp_val);
    _d.hp_display = _d.hp;
    _d.hp_bar_timer = 60;
    _d.hp_bar_alpha = 0;
    return _d;
}

/// @function scr_debug_give_item(sprite)
function scr_debug_give_item(_spr) {
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);
    var _tmp = instance_create_depth(_g.x, _g.y, _g.depth, obj_item);
    _tmp.sprite_index = _spr;
    scr_item_init(_tmp, _spr);
    _tmp.quantity = 1;
    scr_inventory_add(_tmp);
    instance_destroy(_tmp);
}

/// @function scr_debug_panel_rect()
function scr_debug_panel_rect() {
    var _gw = display_get_gui_width();
    var _pw = 336;
    var _ph = 568;
    var _px = _gw - _pw - 16;
    var _py = 16;
    return { x: _px, y: _py, w: _pw, h: _ph };
}

/// @function scr_debug_step()
function scr_debug_step() {
    if (!variable_instance_exists(id, "dev_panel_open")) {
        dev_panel_open = false;
        dev_unlocked = false;
        debug_god = false;
        debug_ui_hovered = false;
        debug_spawn_hp = 30;
    }

    // --- СЕКРЕТНАЯ РАЗБЛОКИРОВКА: Ctrl + Shift + D ---
    if (keyboard_check(vk_control) && keyboard_check(vk_shift) && keyboard_check_pressed(ord("D"))) {
        dev_unlocked = true;
        dev_panel_open = true;
    }

    // --- СЕКРЕТНАЯ БЛОКИРОВКА: Ctrl + Shift + X ---
    if (keyboard_check(vk_control) && keyboard_check(vk_shift) && keyboard_check_pressed(ord("X"))) {
        dev_unlocked = false;
        dev_panel_open = false;
        debug_god = false;
    }

    if (dev_unlocked && keyboard_check_pressed(vk_f1)) {
        dev_panel_open = !dev_panel_open;
    }

    if (!dev_unlocked) {
        dev_panel_open = false;
        debug_god = false;
    }

    // --- Горячие клавиши Dev Mode ---
    if (dev_unlocked && dev_panel_open) {
        if (keyboard_check_pressed(vk_f2)) {
            debug_god = !debug_god;
        }
        if (debug_god) {
            hp = max_hp;
            is_hurt = false;
            hurt_timer = 0;
        }
        if (keyboard_check_pressed(vk_f6)) {
            scr_debug_spawn_demon(x + facing * 90, y, debug_spawn_hp);
        }
        if (keyboard_check_pressed(vk_f7)) {
            with (obj_demon) {
                if (!is_dying && hp > 0) {
                    hp = 0;
                    hp_bar_timer = 60;
                }
            }
        }
        if (keyboard_check_pressed(vk_f8)) {
            hp = max_hp;
        }
    }

    debug_ui_hovered = false;
    if (dev_unlocked && dev_panel_open && !inventory_open) {
        var _r = scr_debug_panel_rect();
        var _mx = device_mouse_x_to_gui(0);
        var _my = device_mouse_y_to_gui(0);
        if (point_in_rectangle(_mx, _my, _r.x, _r.y, _r.x + _r.w, _r.y + _r.h)) {
            debug_ui_hovered = true;
        }
    }
}

/// @function scr_debug_draw()
function scr_debug_draw() {
    if (!variable_instance_exists(id, "dev_panel_open")) return;
    if (!dev_unlocked || !dev_panel_open || inventory_open) return;

    var _r = scr_debug_panel_rect();
    var _x = _r.x;
    var _y = _r.y;
    var _w = _r.w;
    var _h = _r.h;

    draw_set_color(make_color_rgb(20, 20, 26));
    draw_set_alpha(0.92);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);

    draw_set_color(make_color_rgb(190, 155, 80));
    draw_rectangle(_x, _y, _x + _w, _y + _h, true);

    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    scr_draw_text_outline(_x + 12, _y + 8, "DEBUG", make_color_rgb(245, 215, 120), c_black);

    draw_set_font(fnt_ithaca_small);
    var _info = "FPS: " + string(fps) + " | Мобов: " + string(instance_number(obj_demon)) + " | GOD: " + (debug_god ? "ON" : "OFF");
    draw_set_color(make_color_rgb(180, 180, 195));
    draw_text(_x + 12, _y + 30, _info);

    var _bx = _x + 12;
    var _inner_w = _w - 24;
    var _bw2 = 152;
    var _gap = 8;
    var _bh = 26;
    var _cy = _y + 50;

    // --- Игрок ---
    if (scr_debug_button(_bx, _cy, _bw2, _bh, "-10 maxHP")) {
        max_hp = max(10, max_hp - 10);
        hp = min(hp, max_hp);
    }
    if (scr_debug_button(_bx + _bw2 + _gap, _cy, _bw2, _bh, "+10 maxHP")) {
        max_hp += 10;
        hp += 10;
    }
    _cy += _bh + 6;

    if (scr_debug_button(_bx, _cy, _inner_w, _bh, "Полное HP [F8]")) {
        hp = max_hp;
    }
    _cy += _bh + 6;

    if (scr_debug_button(_bx, _cy, _bw2, _bh, "Урон -2")) {
        damage = max(1, damage - 2);
    }
    if (scr_debug_button(_bx + _bw2 + _gap, _cy, _bw2, _bh, "Урон +2")) {
        damage += 2;
    }
    _cy += _bh + 6;

    if (scr_debug_button(_bx, _cy, _bw2, _bh, "Скор -0.2")) {
        move_speed = max(0.2, move_speed - 0.2);
    }
    if (scr_debug_button(_bx + _bw2 + _gap, _cy, _bw2, _bh, "Скор +0.2")) {
        move_speed += 0.2;
    }
    _cy += _bh + 6;

    if (scr_debug_button(_bx, _cy, _bw2, _bh, "+50 Опыт")) {
        experience += 50;
    }
    if (scr_debug_button(_bx + _bw2 + _gap, _cy, _bw2, _bh, "+1 Уровень")) {
        level += 1;
    }
    _cy += _bh + 6;

    if (scr_debug_button(_bx, _cy, _inner_w, _bh, "Бессмертие [F2]", debug_god)) {
        debug_god = !debug_god;
    }
    _cy += _bh + 6;

    // --- Сброс имени ---
    if (scr_debug_button(_bx, _cy, _inner_w, _bh, "Сбросить имя")) {
        scr_debug_reset_name();
    }
    _cy += _bh + 12;

    // --- Монстры ---
    scr_draw_text_outline(_bx, _cy, "Монстры", make_color_rgb(220, 190, 130), c_black);
    _cy += 20;

    if (scr_debug_button(_bx, _cy, _bw2, _bh, "HP моба -10")) {
        debug_spawn_hp = max(10, debug_spawn_hp - 10);
    }
    if (scr_debug_button(_bx + _bw2 + _gap, _cy, _bw2, _bh, "HP моба +10")) {
        debug_spawn_hp += 10;
    }
    _cy += _bh + 6;

    draw_set_font(fnt_ithaca);
    draw_set_color(make_color_rgb(200, 230, 255));
    draw_text(_bx, _cy, "HP спавна: " + string(debug_spawn_hp));
    _cy += 20;

    if (scr_debug_button(_bx, _cy, _bw2, _bh, "Спавн обычный")) {
        scr_debug_spawn_demon(x + facing * 90, y, debug_spawn_hp);
    }
    if (scr_debug_button(_bx + _bw2 + _gap, _cy, _bw2, _bh, "Спавн 100 HP")) {
        scr_debug_spawn_demon(x + facing * 90, y, 100);
    }
    _cy += _bh + 6;

    if (scr_debug_button(_bx, _cy, _bw2, _bh, "Спавн у мыши")) {
        scr_debug_spawn_demon(mouse_x, mouse_y, debug_spawn_hp);
    }
    if (scr_debug_button(_bx + _bw2 + _gap, _cy, _bw2, _bh, "Убить всех [F7]")) {
        with (obj_demon) {
            if (!is_dying && hp > 0) {
                hp = 0;
                hp_bar_timer = 60;
            }
        }
    }
    _cy += _bh + 12;

    // --- Предметы ---
    scr_draw_text_outline(_bx, _cy, "Предметы", make_color_rgb(220, 190, 130), c_black);
    _cy += 20;

    if (scr_debug_button(_bx, _cy, _bw2, _bh, "Дать зуб")) {
        scr_debug_give_item(spr_tooth);
    }
    if (scr_debug_button(_bx + _bw2 + _gap, _cy, _bw2, _bh, "Дать плоть")) {
        scr_debug_give_item(spr_flesh);
    }
    _cy += _bh + 6;

    if (scr_debug_button(_bx, _cy, _bw2, _bh, "Дать яблоко")) {
        scr_debug_give_item(spr_apple);
    }
    if (scr_debug_button(_bx + _bw2 + _gap, _cy, _bw2, _bh, "Дать кабана")) {
        scr_debug_give_item(spr_boar);
    }

    // Нижняя подсказка
    draw_set_font(fnt_ithaca_small);
    draw_set_color(make_color_rgb(145, 145, 160));
    draw_text(_bx, _y + _h - 18, "Ctrl+Shift+X - скрыть и заблокировать");

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
}

/// @function scr_debug_reset_name()
function scr_debug_reset_name() {
    global.player_name = "";
    if (variable_global_exists("name_input") && is_struct(global.name_input)) {
        if (variable_struct_exists(global.name_input, "active")) {
            global.name_input.active = false;
        }
    }
    scr_name_input_open();
}