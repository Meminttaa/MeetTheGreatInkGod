/// @function scr_item_get_category(slot)
function scr_item_get_category(_slot) {
    if (_slot == undefined || _slot == noone || !is_struct(_slot)) return "misc";
    if (variable_struct_exists(_slot, "category")) return _slot.category;

    if (variable_struct_exists(_slot, "edible") && _slot.edible) return "food";

    var _n = variable_struct_exists(_slot, "name") ? string(_slot.name) : "";
    var _k = variable_struct_exists(_slot, "stack_key") ? string(_slot.stack_key) : "";

    if (string_pos("свит", _n) > 0 || string_pos("заклин", _n) > 0 ||
        string_pos("маг", _n) > 0 || string_pos("чар", _n) > 0 ||
        string_pos("рун", _n) > 0 || string_pos("посох", _n) > 0 ||
        string_pos("spell", _k) > 0 || string_pos("magic", _k) > 0) {
        return "magic";
    }

    if (variable_struct_exists(_slot, "stats") && is_struct(_slot.stats)
        && variable_struct_exists(_slot.stats, "damage")
        && _slot.stats.damage > 0) {
        return "weapon";
    }

    return "misc";
}

/// @function scr_inv_ui_layout()
function scr_inv_ui_layout() {
    var _gw = display_get_gui_width();
    var _gh = display_get_gui_height();
    var _pw = 900;
    var _ph = 550;
    var _px = floor((_gw - _pw) * 0.5);
    var _py = floor((_gh - _ph) * 0.5);

    return {
        gui_w: _gw, gui_h: _gh,
        px: _px, py: _py, panel_w: _pw, panel_h: _ph,

        tab_x: _px + 20, tab_y: _py + 16,
        tab_w: 148, tab_h: 38, tab_gap: 10,

        eq_x: _px + 20, eq_y: _py + 74,
        port_size: 120,
        eq_slot: 64, eq_gap: 6, eq_offset_y: 150,

        grid_cols: 6, grid_rows: 4,
        slot_w: 64, slot_h: 64, slot_gap: 8,
        gx: _px + 250, gy: _py + 80,

        det_x: _px + 690, det_y: _py + 80, det_w: 190, det_h: 360
    };
}

/// @function scr_inv_point_in_panel(mx, my)
function scr_inv_point_in_panel(_mx, _my) {
    var _L = scr_inv_ui_layout();
    return point_in_rectangle(_mx, _my, _L.px, _L.py, _L.px + _L.panel_w, _L.py + _L.panel_h);
}

/// @function scr_any_ground_item_hovered()
function scr_any_ground_item_hovered() {
    var _res = false;
    with (obj_item) {
        if (variable_instance_exists(id, "hovered") && hovered) _res = true;
    }
    return _res;
}

/// @function scr_inv_get_filtered()
function scr_inv_get_filtered() {
    var _res = [];
    if (!instance_exists(obj_gawain)) return _res;
    var _g = instance_find(obj_gawain, 0);
    var _inv = variable_instance_exists(_g, "inventory") ? _g.inventory : [];
    var _tab = variable_instance_exists(_g, "inv_tab") ? _g.inv_tab : 0;
    var _len = array_length(_inv);

    for (var i = 0; i < _len; i++) {
        var _s = _inv[i];
        var _cat = scr_item_get_category(_s);
        var _ok = false;
        if (_tab == 0) _ok = true;
        else if (_tab == 1 && _cat == "weapon") _ok = true;
        else if (_tab == 2 && _cat == "magic") _ok = true;
        else if (_tab == 3 && _cat == "food") _ok = true;

        if (_ok) {
            array_push(_res, { inv_index: i, slot: _s });
        }
    }
    return _res;
}

/// @function scr_inv_get_hover(mx, my)
function scr_inv_get_hover(_mx, _my) {
    var _L = scr_inv_ui_layout();
    var _out = { target: "none", index: -1 };

    for (var t = 0; t < 4; t++) {
        var _tx = _L.tab_x + t * (_L.tab_w + _L.tab_gap);
        var _ty = _L.tab_y;
        if (point_in_rectangle(_mx, _my, _tx, _ty, _tx + _L.tab_w, _ty + _L.tab_h)) {
            _out.target = "tab";
            _out.index = t;
            return _out;
        }
    }

    var _wx = _L.eq_x + 4;
    var _wy = _L.eq_y + _L.eq_offset_y;
    var _step = _L.eq_slot + _L.eq_gap;

    if (point_in_rectangle(_mx, _my, _wx, _wy, _wx + _L.eq_slot, _wy + _L.eq_slot)) {
        _out.target = "weapon"; return _out;
    }
    if (point_in_rectangle(_mx, _my, _wx + _step, _wy, _wx + _step + _L.eq_slot, _wy + _L.eq_slot)) {
        _out.target = "magic"; return _out;
    }
    if (point_in_rectangle(_mx, _my, _wx + _step * 2, _wy, _wx + _step * 2 + _L.eq_slot, _wy + _L.eq_slot)) {
        _out.target = "food"; return _out;
    }

    for (var i = 0; i < _L.grid_cols * _L.grid_rows; i++) {
        var _col = i mod _L.grid_cols;
        var _row = i div _L.grid_cols;
        var _sx = _L.gx + _col * (_L.slot_w + _L.slot_gap);
        var _sy = _L.gy + _row * (_L.slot_h + _L.slot_gap);
        if (point_in_rectangle(_mx, _my, _sx, _sy, _sx + _L.slot_w, _sy + _L.slot_h)) {
            _out.target = "grid";
            _out.index = i;
            return _out;
        }
    }

    return _out;
}

/// @function scr_inv_adjust_weapon_bonus(old_slot, new_slot)
function scr_inv_adjust_weapon_bonus(_old, _new) {
    return;
}

/// @function scr_inv_equip_from_inventory(inv_index, equip_type)
function scr_inv_equip_from_inventory(_inv_idx, _eq_type) {
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);
    if (!variable_instance_exists(_g, "inventory")) return;
    if (_inv_idx < 0 || _inv_idx >= array_length(_g.inventory)) return;

    var _item = _g.inventory[_inv_idx];
    var _cat = scr_item_get_category(_item);

    if (_eq_type == "weapon" && _cat != "weapon") return;
    if (_eq_type == "magic" && _cat != "magic") return;
    if (_eq_type == "food" && _cat != "food") return;

    var _old = undefined;
    if (_eq_type == "weapon") _old = variable_instance_exists(_g, "equipped_weapon") ? _g.equipped_weapon : undefined;
    else if (_eq_type == "magic") _old = variable_instance_exists(_g, "equipped_magic") ? _g.equipped_magic : undefined;
    else if (_eq_type == "food") _old = variable_instance_exists(_g, "equipped_food") ? _g.equipped_food : undefined;

    if (_old != undefined && _old != noone && is_struct(_old)) {
        _g.inventory[_inv_idx] = _old;
    } else {
        array_delete(_g.inventory, _inv_idx, 1);
    }

    if (_eq_type == "weapon") _g.equipped_weapon = _item;
    else if (_eq_type == "magic") _g.equipped_magic = _item;
    else if (_eq_type == "food") _g.equipped_food = _item;

    if (variable_instance_exists(_g, "selected_slot")) {
        _g.selected_slot = clamp(_g.selected_slot, 0, max(0, array_length(_g.inventory) - 1));
    }
}

/// @function scr_inv_unequip(eq_type)
function scr_inv_unequip(_eq_type) {
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);
    if (!variable_instance_exists(_g, "inventory")) _g.inventory = [];

    var _item = undefined;

    if (_eq_type == "weapon") {
        _item = variable_instance_exists(_g, "equipped_weapon") ? _g.equipped_weapon : undefined;
        _g.equipped_weapon = undefined;
    } else if (_eq_type == "magic") {
        _item = variable_instance_exists(_g, "equipped_magic") ? _g.equipped_magic : undefined;
        _g.equipped_magic = undefined;
    } else if (_eq_type == "food") {
        _item = variable_instance_exists(_g, "equipped_food") ? _g.equipped_food : undefined;
        _g.equipped_food = undefined;
    }

    if (_item != undefined && _item != noone && is_struct(_item)) {
        array_push(_g.inventory, _item);
    }
}

/// @function scr_inv_use_food_struct(slot)
function scr_inv_use_food_struct(_food) {
    if (!instance_exists(obj_gawain)) return;
    if (_food == undefined || _food == noone || !is_struct(_food)) return;
    if (!variable_struct_exists(_food, "edible") || !_food.edible) return;

    var _g = instance_find(obj_gawain, 0);

    var _hp_gain = 0;
    var _dmg_gain = 0;
    var _spd_gain = 0;
    if (variable_struct_exists(_food, "stats") && is_struct(_food.stats)) {
        if (variable_struct_exists(_food.stats, "hp")) _hp_gain = _food.stats.hp;
        if (variable_struct_exists(_food.stats, "damage")) _dmg_gain = _food.stats.damage;
        if (variable_struct_exists(_food.stats, "speed")) _spd_gain = _food.stats.speed;
    }

    _g.hp = min(_g.hp + _hp_gain, _g.max_hp);

    if (asset_get_index("scr_buff_add") != -1) {
        if (_dmg_gain != 0) script_execute(asset_get_index("scr_buff_add"), "damage", _dmg_gain, 600);
        if (_spd_gain != 0) script_execute(asset_get_index("scr_buff_add"), "speed", _spd_gain, 600);
    } else {
        _g.damage += _dmg_gain;
        _g.move_speed += _spd_gain;
    }

    if (variable_struct_exists(_food, "quantity")) {
        _food.quantity--;
        if (_food.quantity <= 0) {
            _g.equipped_food = undefined;
        }
    }
}

/// @function scr_inv_portrait_step()
function scr_inv_portrait_step() {
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);

    if (!variable_instance_exists(_g.id, "portrait_frame")) {
        _g.portrait_frame = 0;
        _g.portrait_frame_timer = 0;
        _g.portrait_anim_left = 0;
        _g.portrait_wait_timer = irandom_range(60, 240);
    }

    var _frames = max(1, sprite_get_number(spr_gawain_idle));

    if (_g.portrait_anim_left > 0) {
        _g.portrait_anim_left--;
        _g.portrait_frame_timer++;

        if (_g.portrait_frame_timer >= 7) {
            _g.portrait_frame_timer = 0;
            _g.portrait_frame = (_g.portrait_frame + 1) mod _frames;
        }

        if (_g.portrait_anim_left <= 0) {
            _g.portrait_frame = 0;
            _g.portrait_wait_timer = irandom_range(90, 480);
        }
    } else {
        _g.portrait_frame = 0;
        _g.portrait_wait_timer--;

        if (_g.portrait_wait_timer <= 0) {
            _g.portrait_anim_left = irandom_range(max(1, _frames * 6), max(2, _frames * 14));
            _g.portrait_frame_timer = 0;
        }
    }
}

/// @function scr_inv_gameplay_step()
function scr_inv_gameplay_step() {
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);

    var _is_dead = variable_instance_exists(_g, "is_dead") ? _g.is_dead : false;
    var _inv_open = variable_instance_exists(_g, "inventory_open") ? _g.inventory_open : false;
    var _respawning = variable_instance_exists(_g, "is_respawning") ? _g.is_respawning : false;
    if (_is_dead || _inv_open || _respawning) return;

    if (!variable_instance_exists(_g, "magic_cooldown")) _g.magic_cooldown = 0;

    // Быстрое поедание еды по F
    if (keyboard_check_pressed(ord("F"))
        && variable_instance_exists(_g, "equipped_food")
        && _g.equipped_food != undefined && _g.equipped_food != noone) {
        scr_inv_use_food_struct(_g.equipped_food);
    }

    // Магия по ПКМ
    if (mouse_check_button_pressed(mb_right)
        && variable_instance_exists(_g, "equipped_magic")
        && _g.equipped_magic != undefined && _g.equipped_magic != noone
        && _g.magic_cooldown <= 0) {

        _g.magic_cooldown = 30;

        var _dmg = 1;
        if (variable_struct_exists(_g.equipped_magic, "stats")
            && is_struct(_g.equipped_magic.stats)
            && variable_struct_exists(_g.equipped_magic.stats, "damage")) {
            _dmg = max(1, _g.equipped_magic.stats.damage);
        }

        var _x1 = _g.x - 60;
        var _y1 = _g.y - 50;
        var _x2 = _g.x + 60;
        var _y2 = _g.y + 50;

        var _list = ds_list_create();
        collision_rectangle_list(_x1, _y1, _x2, _y2, obj_demon, false, true, _list, false);
        for (var i = 0; i < ds_list_size(_list); i++) {
            var _t = _list[| i];
            if (variable_instance_exists(_t, "is_dying") && _t.is_dying) continue;
            if (variable_instance_exists(_t, "hp") && _t.hp <= 0) continue;
            _t.hp -= _dmg;
            if (variable_instance_exists(_t, "hp_bar_timer")) _t.hp_bar_timer = 60;
            scr_spawn_damage_number(_t.x, _t.y - 20, _dmg, false);
        }
        ds_list_destroy(_list);

        var _facing = variable_instance_exists(_g, "facing") ? _g.facing : 1;
        scr_demon_death_fx(_g.x + _facing * 40, _g.y);
    }

    if (_g.magic_cooldown > 0) _g.magic_cooldown--;
}

/// @function scr_inv_handle_step()
function scr_inv_handle_step() {
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);

    if (!variable_instance_exists(_g, "inventory")) _g.inventory = [];
    if (!variable_instance_exists(_g, "inv_tab")) _g.inv_tab = 0;
    if (!variable_instance_exists(_g, "selected_slot")) _g.selected_slot = 0;
    if (!variable_instance_exists(_g, "drag_active")) _g.drag_active = false;
    if (!variable_instance_exists(_g, "drag_source")) _g.drag_source = "";
    if (!variable_instance_exists(_g, "drag_inv_index")) _g.drag_inv_index = -1;
    if (!variable_instance_exists(_g, "drag_item")) _g.drag_item = undefined;
    if (!variable_instance_exists(_g, "equipped_weapon")) _g.equipped_weapon = undefined;
    if (!variable_instance_exists(_g, "equipped_magic")) _g.equipped_magic = undefined;
    if (!variable_instance_exists(_g, "equipped_food")) _g.equipped_food = undefined;

    var _L = scr_inv_ui_layout();
    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);
    var _hov = scr_inv_get_hover(_mx, _my);
    var _filtered = scr_inv_get_filtered();

    if (keyboard_check_pressed(ord("1"))) _g.inv_tab = 0;
    if (keyboard_check_pressed(ord("2"))) _g.inv_tab = 1;
    if (keyboard_check_pressed(ord("3"))) _g.inv_tab = 2;
    if (keyboard_check_pressed(ord("4"))) _g.inv_tab = 3;

    if (!_g.drag_active && _hov.target == "grid" && _hov.index < array_length(_filtered)) {
        _g.selected_slot = _filtered[_hov.index].inv_index;
    }

    if (!_g.drag_active && array_length(_filtered) > 0) {
        var _sel_vis = -1;
        for (var i = 0; i < array_length(_filtered); i++) {
            if (_filtered[i].inv_index == _g.selected_slot) { _sel_vis = i; break; }
        }
        if (_sel_vis == -1) _sel_vis = 0;

        if (keyboard_check_pressed(vk_left))  _sel_vis = max(0, _sel_vis - 1);
        if (keyboard_check_pressed(vk_right)) _sel_vis = min(array_length(_filtered) - 1, _sel_vis + 1);
        if (keyboard_check_pressed(vk_up))    _sel_vis = max(0, _sel_vis - _L.grid_cols);
        if (keyboard_check_pressed(vk_down))  _sel_vis = min(array_length(_filtered) - 1, _sel_vis + _L.grid_cols);

        _g.selected_slot = _filtered[_sel_vis].inv_index;
    }

    if (mouse_check_button_pressed(mb_left) && _hov.target == "tab") {
        _g.inv_tab = _hov.index;
    }

    if (!_g.drag_active && keyboard_check_pressed(ord("E"))) {
        if (_hov.target == "grid" && _hov.index < array_length(_filtered)) {
            var _idx = _filtered[_hov.index].inv_index;
            var _slot = _g.inventory[_idx];
            var _cat = scr_item_get_category(_slot);

            if (_cat == "weapon") scr_inv_equip_from_inventory(_idx, "weapon");
            else if (_cat == "magic") scr_inv_equip_from_inventory(_idx, "magic");
            else if (_cat == "food") {
                if (_g.equipped_food == undefined || _g.equipped_food == noone) scr_inv_equip_from_inventory(_idx, "food");
                else scr_inv_use_food_struct(_slot);
            }
        }
        else if (_hov.target == "weapon") scr_inv_unequip("weapon");
        else if (_hov.target == "magic") scr_inv_unequip("magic");
        else if (_hov.target == "food") scr_inv_unequip("food");
    }

    if (!_g.drag_active && keyboard_check_pressed(ord("R"))) {
        if (_hov.target == "grid" && _hov.index < array_length(_filtered)) {
            var _idx = _filtered[_hov.index].inv_index;
            var _slot = _g.inventory[_idx];
            scr_drop_item(_slot.sprite, _slot.quantity, _g.x, _g.y);
            array_delete(_g.inventory, _idx, 1);
            _g.selected_slot = clamp(_g.selected_slot, 0, max(0, array_length(_g.inventory) - 1));
        } else if (_hov.target == "weapon" && _g.equipped_weapon != undefined && _g.equipped_weapon != noone) {
            var _it = _g.equipped_weapon;
            scr_drop_item(_it.sprite, _it.quantity, _g.x, _g.y);
            _g.equipped_weapon = undefined;
        } else if (_hov.target == "magic" && _g.equipped_magic != undefined && _g.equipped_magic != noone) {
            var _it = _g.equipped_magic;
            scr_drop_item(_it.sprite, _it.quantity, _g.x, _g.y);
            _g.equipped_magic = undefined;
        } else if (_hov.target == "food" && _g.equipped_food != undefined && _g.equipped_food != noone) {
            var _it = _g.equipped_food;
            scr_drop_item(_it.sprite, _it.quantity, _g.x, _g.y);
            _g.equipped_food = undefined;
        }
    }

    if (!_g.drag_active && mouse_check_button_pressed(mb_left)) {
        if (_hov.target == "grid" && _hov.index < array_length(_filtered)) {
            var _f = _filtered[_hov.index];
            _g.drag_active = true;
            _g.drag_source = "grid";
            _g.drag_inv_index = _f.inv_index;
            _g.drag_item = _f.slot;
            _g.selected_slot = _f.inv_index;
        } else if (_hov.target == "weapon" && _g.equipped_weapon != undefined && _g.equipped_weapon != noone) {
            _g.drag_active = true; _g.drag_source = "weapon"; _g.drag_item = _g.equipped_weapon;
        } else if (_hov.target == "magic" && _g.equipped_magic != undefined && _g.equipped_magic != noone) {
            _g.drag_active = true; _g.drag_source = "magic"; _g.drag_item = _g.equipped_magic;
        } else if (_hov.target == "food" && _g.equipped_food != undefined && _g.equipped_food != noone) {
            _g.drag_active = true; _g.drag_source = "food"; _g.drag_item = _g.equipped_food;
        }
    }

    if (_g.drag_active && (!mouse_check_button(mb_left) || keyboard_check_pressed(vk_escape))) {
        var _cancel = keyboard_check_pressed(vk_escape);

        if (!_cancel && _g.drag_item != undefined && _g.drag_item != noone && is_struct(_g.drag_item)) {
            var _in_panel = scr_inv_point_in_panel(_mx, _my);

            if (!_in_panel) {
                scr_drop_item(_g.drag_item.sprite, _g.drag_item.quantity, _g.x, _g.y);
                if (_g.drag_source == "grid") {
                    if (_g.drag_inv_index >= 0 && _g.drag_inv_index < array_length(_g.inventory)) {
                        array_delete(_g.inventory, _g.drag_inv_index, 1);
                    }
                } else if (_g.drag_source == "weapon") {
                    _g.equipped_weapon = undefined;
                } else if (_g.drag_source == "magic") {
                    _g.equipped_magic = undefined;
                } else if (_g.drag_source == "food") {
                    _g.equipped_food = undefined;
                }
            } else if (_hov.target == "weapon" || _hov.target == "magic" || _hov.target == "food") {
                var _cat = scr_item_get_category(_g.drag_item);
                var _ok = (_hov.target == "weapon" && _cat == "weapon")
                       || (_hov.target == "magic" && _cat == "magic")
                       || (_hov.target == "food" && _cat == "food");

                if (_ok) {
                    if (_g.drag_source == "grid") {
                        if (_g.drag_inv_index >= 0 && _g.drag_inv_index < array_length(_g.inventory)) {
                            array_delete(_g.inventory, _g.drag_inv_index, 1);
                        }
                    } else if (_g.drag_source == "weapon") {
                        _g.equipped_weapon = undefined;
                    } else if (_g.drag_source == "magic") {
                        _g.equipped_magic = undefined;
                    } else if (_g.drag_source == "food") {
                        _g.equipped_food = undefined;
                    }

                    var _old_eq = undefined;
                    if (_hov.target == "weapon") _old_eq = _g.equipped_weapon;
                    else if (_hov.target == "magic") _old_eq = _g.equipped_magic;
                    else if (_hov.target == "food") _old_eq = _g.equipped_food;

                    if (_old_eq != undefined && _old_eq != noone && is_struct(_old_eq)) array_push(_g.inventory, _old_eq);

                    if (_hov.target == "weapon") _g.equipped_weapon = _g.drag_item;
                    else if (_hov.target == "magic") _g.equipped_magic = _g.drag_item;
                    else if (_hov.target == "food") _g.equipped_food = _g.drag_item;
                }
            } else if (_hov.target == "grid") {
                if (_g.drag_source == "grid") {
                    if (_hov.index < array_length(_filtered)) {
                        var _f_target = _filtered[_hov.index];
                        var _t_idx = _f_target.inv_index;
                        if (_t_idx != _g.drag_inv_index) {
                            var _t_slot = _g.inventory[_t_idx];
                            if (_t_slot.stack_key == _g.drag_item.stack_key) {
                                _t_slot.quantity += _g.drag_item.quantity;
                                array_delete(_g.inventory, _g.drag_inv_index, 1);
                            } else {
                                _g.inventory[_t_idx] = _g.inventory[_g.drag_inv_index];
                                _g.inventory[_g.drag_inv_index] = _t_slot;
                            }
                        }
                    }
                } else {
                    if (_g.drag_source == "weapon") {
                        _g.equipped_weapon = undefined;
                    } else if (_g.drag_source == "magic") {
                        _g.equipped_magic = undefined;
                    } else if (_g.drag_source == "food") {
                        _g.equipped_food = undefined;
                    }
                    array_push(_g.inventory, _g.drag_item);
                }
            }
        }

        _g.drag_active = false;
        _g.drag_source = "";
        _g.drag_inv_index = -1;
        _g.drag_item = undefined;
    }
}

/// @function scr_inv_draw_sprite_centered(spr, cx, cy, max_size)
function scr_inv_draw_sprite_centered(_spr, _cx, _cy, _max_size) {
    if (_spr == -1) return;
    var _sw = sprite_get_width(_spr);
    var _sh = sprite_get_height(_spr);
    if (_sw <= 0 || _sh <= 0) return;

    var _sc = min(_max_size / _sw, _max_size / _sh);
    var _ox = sprite_get_xoffset(_spr) * _sc;
    var _oy = sprite_get_yoffset(_spr) * _sc;

    var _draw_x = _cx - (_sw * _sc * 0.5) + _ox;
    var _draw_y = _cy - (_sh * _sc * 0.5) + _oy;

    draw_sprite_ext(_spr, 0, _draw_x, _draw_y, _sc, _sc, 0, c_white, 1);
}

/// @function scr_inv_draw_panel_frame(_x, _y, _w, _h)
function scr_inv_draw_panel_frame(_x, _y, _w, _h) {
    var _slot_spr = asset_get_index("spr_inv_slot");
    if (_slot_spr == -1) _slot_spr = asset_get_index("InvSlot");

    draw_set_color(make_color_rgb(36, 33, 40));
    draw_set_alpha(0.97);
    draw_rectangle(_x, _y, _x + _w, _y + _h, false);
    draw_set_alpha(1);

    if (_slot_spr != -1) {
        var _sw = sprite_get_width(_slot_spr);
        var _sh = sprite_get_height(_slot_spr);
        var _b = min(8, floor(min(_sw, _sh) * 0.25));

        draw_sprite_part_ext(_slot_spr, 0, _b, _b, _sw - _b * 2, _sh - _b * 2,
            _x + _b, _y + _b, (_w - _b * 2) / max(1, _sw - _b * 2), (_h - _b * 2) / max(1, _sh - _b * 2),
            make_color_rgb(36, 33, 40), 1);

        draw_sprite_part_ext(_slot_spr, 0, _b, 0, _sw - _b * 2, _b, _x + _b, _y, (_w - _b * 2) / max(1, _sw - _b * 2), 1, c_white, 1);
        draw_sprite_part_ext(_slot_spr, 0, _b, _sh - _b, _sw - _b * 2, _b, _x + _b, _y + _h - _b, (_w - _b * 2) / max(1, _sw - _b * 2), 1, c_white, 1);
        draw_sprite_part_ext(_slot_spr, 0, 0, _b, _b, _sh - _b * 2, _x, _y + _b, 1, (_h - _b * 2) / max(1, _sh - _b * 2), c_white, 1);
        draw_sprite_part_ext(_slot_spr, 0, _sw - _b, _b, _b, _sh - _b * 2, _x + _w - _b, _y + _b, 1, (_h - _b * 2) / max(1, _sh - _b * 2), c_white, 1);
        draw_sprite_part_ext(_slot_spr, 0, 0, 0, _b, _b, _x, _y, 1, 1, c_white, 1);
        draw_sprite_part_ext(_slot_spr, 0, _sw - _b, 0, _b, _b, _x + _w - _b, _y, 1, 1, c_white, 1);
        draw_sprite_part_ext(_slot_spr, 0, 0, _sh - _b, _b, _b, _x, _y + _h - _b, 1, 1, c_white, 1);
        draw_sprite_part_ext(_slot_spr, 0, _sw - _b, _sh - _b, _b, _b, _x + _w - _b, _y + _h - _b, 1, 1, c_white, 1);
    } else {
        draw_set_color(make_color_rgb(190, 140, 50));
        draw_rectangle(_x, _y, _x + _w, _y + _h, true);
    }
    draw_set_color(c_white);
    draw_set_alpha(1);
}

/// @function scr_inv_draw_slot_bg(_x, _y, _w, _h, _hover, _selected)
function scr_inv_draw_slot_bg(_x, _y, _w, _h, _hover, _selected) {
    var _spr = asset_get_index("spr_inv_slot");
    if (_spr == -1) _spr = asset_get_index("InvSlot");

    if (_spr != -1) {
        var _sw = max(1, sprite_get_width(_spr));
        var _sh = max(1, sprite_get_height(_spr));
        draw_sprite_ext(_spr, 0, _x, _y, _w / _sw, _h / _sh, 0, c_white, 1);
    } else {
        draw_set_color(make_color_rgb(52, 50, 58));
        draw_rectangle(_x, _y, _x + _w, _y + _h, false);
        draw_set_color(make_color_rgb(190, 140, 50));
        draw_rectangle(_x, _y, _x + _w, _y + _h, true);
    }

    if (_selected) {
        draw_set_color(make_color_rgb(255, 235, 140));
        draw_set_alpha(0.85);
        draw_rectangle(_x + 3, _y + 3, _x + _w - 3, _y + _h - 3, true);
        draw_set_alpha(1);
    } else if (_hover) {
        draw_set_color(make_color_rgb(240, 200, 100));
        draw_set_alpha(0.55);
        draw_rectangle(_x + 2, _y + 2, _x + _w - 2, _y + _h - 2, true);
        draw_set_alpha(1);
    }
    draw_set_color(c_white);
    draw_set_alpha(1);
}

/// @function scr_inv_draw_ui()
function scr_inv_draw_ui() {
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);

    if (!variable_instance_exists(_g, "inventory")) _g.inventory = [];
    if (!variable_instance_exists(_g, "inv_tab")) _g.inv_tab = 0;
    if (!variable_instance_exists(_g, "selected_slot")) _g.selected_slot = 0;
    if (!variable_instance_exists(_g, "equipped_weapon")) _g.equipped_weapon = undefined;
    if (!variable_instance_exists(_g, "equipped_magic")) _g.equipped_magic = undefined;
    if (!variable_instance_exists(_g, "equipped_food")) _g.equipped_food = undefined;
    if (!variable_instance_exists(_g, "drag_active")) _g.drag_active = false;
    if (!variable_instance_exists(_g, "drag_source")) _g.drag_source = "";
    if (!variable_instance_exists(_g, "drag_inv_index")) _g.drag_inv_index = -1;
    if (!variable_instance_exists(_g, "drag_item")) _g.drag_item = undefined;

    var _L = scr_inv_ui_layout();
    var _px = _L.px;
    var _py = _L.py;
    var _pw = _L.panel_w;
    var _ph = _L.panel_h;

    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);
    var _hov = scr_inv_get_hover(_mx, _my);
    var _filtered = scr_inv_get_filtered();

    draw_set_alpha(0.48);
    draw_set_color(c_black);
    draw_rectangle(0, 0, _L.gui_w, _L.gui_h, false);
    draw_set_alpha(1);

    scr_inv_draw_panel_frame(_px, _py, _pw, _ph);

    var _tab_names = ["Всё", "Оружие", "Магия", "Еда"];
    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_middle);

    for (var t = 0; t < 4; t++) {
        var _tx = _L.tab_x + t * (_L.tab_w + _L.tab_gap);
        var _ty = _L.tab_y;
        var _active = (_g.inv_tab == t);
        var _thov = (_hov.target == "tab" && _hov.index == t);

        draw_set_color(_active ? make_color_rgb(62, 55, 42) : (_thov ? make_color_rgb(50, 50, 64) : make_color_rgb(36, 36, 46)));
        draw_rectangle(_tx, _ty, _tx + _L.tab_w, _ty + _L.tab_h, false);

        draw_set_color(_active ? make_color_rgb(235, 205, 115) : make_color_rgb(85, 85, 100));
        draw_rectangle(_tx, _ty, _tx + _L.tab_w, _ty + _L.tab_h, true);

        draw_set_color(_active ? c_white : make_color_rgb(200, 200, 210));
        draw_text(_tx + _L.tab_w * 0.5, _ty + _L.tab_h * 0.5, _tab_names[t]);
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(fnt_ithaca);
    draw_set_color(make_color_rgb(235, 220, 190));
    var _pname = (variable_global_exists("player_name") && string_length(global.player_name) > 0)
    ? global.player_name
    : "Гавейн";
draw_text(_L.eq_x + 50, _L.eq_y, _pname);
    var _bx = _L.eq_x + 50;
    var _by = _L.eq_y + 24;
    var _bs = _L.port_size;

    scr_inv_draw_slot_bg(_bx, _by, _bs, _bs, false, false);

    var _frame = variable_instance_exists(_g.id, "portrait_frame") ? _g.portrait_frame : 0;
    var _anim_left = variable_instance_exists(_g.id, "portrait_anim_left") ? _g.portrait_anim_left : 0;
    var _bob = (_anim_left > 0) ? sin(current_time * 0.015) * 1.5 : 0;

    draw_sprite_ext(
        spr_gawain_idle, _frame,
        _bx + _bs * 0.5,
        _by + _bs * 0.5 + 2 + _bob,
        2.4, 2.4, 0,
        c_white, 1
    );

    var _eq_y = _L.eq_y + _L.eq_offset_y;
    var _step = _L.eq_slot + _L.eq_gap;
    var _eq_slots = [
        { type: "weapon", x: _L.eq_x + 4,             label: "Оружие" },
        { type: "magic",  x: _L.eq_x + 4 + _step,     label: "Магия" },
        { type: "food",   x: _L.eq_x + 4 + _step * 2, label: "Еда [F]" }
    ];

    for (var e = 0; e < 3; e++) {
        var _s = _eq_slots[e];
        var _item = undefined;
        if (_s.type == "weapon") _item = _g.equipped_weapon;
        else if (_s.type == "magic") _item = _g.equipped_magic;
        else if (_s.type == "food") _item = _g.equipped_food;

        var _valid_eq = (_item != undefined && _item != noone && is_struct(_item));
        var _hov_eq = (_hov.target == _s.type);

        scr_inv_draw_slot_bg(_s.x, _eq_y, _L.eq_slot, _L.eq_slot, _hov_eq, false);

        if (_valid_eq && !(_g.drag_active && _g.drag_source == _s.type)) {
            if (_item.sprite != -1) {
                scr_inv_draw_sprite_centered(
                    _item.sprite,
                    _s.x + _L.eq_slot * 0.5,
                    _eq_y + _L.eq_slot * 0.5,
                    48
                );
            }
            if (_item.quantity > 1) {
                draw_set_font(fnt_ithaca);
                draw_set_halign(fa_right);
                draw_set_valign(fa_bottom);
                scr_draw_text_outline(_s.x + _L.eq_slot - 3, _eq_y + _L.eq_slot - 3, "x" + string(_item.quantity), c_white, c_black);
                draw_set_halign(fa_left);
                draw_set_valign(fa_top);
            }
        }

        draw_set_font(fnt_ithaca);
        draw_set_halign(fa_center);
        draw_set_valign(fa_top);
        draw_set_color(make_color_rgb(215, 205, 185));
        draw_text(_s.x + _L.eq_slot * 0.5, _eq_y + _L.eq_slot + 4, _s.label);
    }
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    for (var i = 0; i < _L.grid_cols * _L.grid_rows; i++) {
        var _col = i mod _L.grid_cols;
        var _row = i div _L.grid_cols;
        var _sx = _L.gx + _col * (_L.slot_w + _L.slot_gap);
        var _sy = _L.gy + _row * (_L.slot_h + _L.slot_gap);

        var _has = (i < array_length(_filtered));
        var _is_sel = false;
        var _dragged_from = false;
        var _is_hov = (_hov.target == "grid" && _hov.index == i);

        if (_has) {
            var _f = _filtered[i];
            _is_sel = (_f.inv_index == _g.selected_slot);
            _dragged_from = (_g.drag_active && _g.drag_source == "grid" && _g.drag_inv_index == _f.inv_index);
        }

        scr_inv_draw_slot_bg(_sx, _sy, _L.slot_w, _L.slot_h, _is_hov, _is_sel);

        if (_has && !_dragged_from) {
            var _slot = _filtered[i].slot;
            if (_slot.sprite != -1) {
                scr_inv_draw_sprite_centered(
                    _slot.sprite,
                    _sx + _L.slot_w * 0.5,
                    _sy + _L.slot_h * 0.5,
                    48
                );
            }
            if (_slot.quantity > 1) {
                draw_set_font(fnt_ithaca);
                draw_set_halign(fa_right);
                draw_set_valign(fa_bottom);
                scr_draw_text_outline(_sx + _L.slot_w - 3, _sy + _L.slot_h - 3, "x" + string(_slot.quantity), c_white, c_black);
                draw_set_halign(fa_left);
                draw_set_valign(fa_top);
            }
        }
    }

    var _dx = _L.det_x;
    var _dy = _L.det_y;
    var _dw = _L.det_w;
    var _dh = _L.det_h;

    scr_inv_draw_panel_frame(_dx, _dy, _dw, _dh);

        // ============================================================
    // Панель описания: блочная вёрстка + прокрутка
    // ============================================================
    var _info_item = undefined;
    if (_g.drag_active && _g.drag_item != undefined && _g.drag_item != noone && is_struct(_g.drag_item)) {
        _info_item = _g.drag_item;
    } else if (_g.selected_slot >= 0 && _g.selected_slot < array_length(_g.inventory)) {
        _info_item = _g.inventory[_g.selected_slot];
    }

    // Автосброс прокрутки при смене предмета
    if (!variable_instance_exists(_g, "inv_desc_scroll")) _g.inv_desc_scroll = 0;
    if (!variable_instance_exists(_g, "inv_desc_last_item")) _g.inv_desc_last_item = undefined;
    if (_info_item != _g.inv_desc_last_item) {
        _g.inv_desc_last_item = _info_item;
        _g.inv_desc_scroll = 0;
    }

    var _tx = _dx + 12;
    var _ty = _dy + 12;
    var _wrap_w = _dw - 24;
    var _line_h = string_height("А") + 2;
    var _content_h = _dh - 130; // высота области под текст (оставляем место цене/подсказкам)

    // Прокрутка колёсиком, если курсор над панелью описания
    var _mx0 = device_mouse_x_to_gui(0);
    var _my0 = device_mouse_y_to_gui(0);
    if (point_in_rectangle(_mx0, _my0, _dx, _dy, _dx + _dw, _dy + _dh)) {
        var _wheel = mouse_wheel_down() - mouse_wheel_up();
        if (_wheel != 0) _g.inv_desc_scroll = max(0, _g.inv_desc_scroll - _wheel * 24);
    }

    // Считаем полную высоту контента
    var _full_h = 0;
    if (_info_item != undefined && _info_item != noone && is_struct(_info_item)) {
        _full_h += string_height_ext(string(_info_item.name), _line_h, _wrap_w) + 8;
        _full_h += string_height_ext(string(_info_item.description), _line_h, _wrap_w) + 8;

        if (string(_info_item.effect_text) != "") {
            _full_h += string_height_ext(string(_info_item.effect_text), _line_h, _wrap_w) + 8;
        }

        var _cat_pre = scr_item_get_category(_info_item);
        if (_cat_pre == "weapon" || _cat_pre == "magic" || _info_item.edible) {
            var _st_pre = "";
            var _d0 = 0, _h0 = 0, _s0 = 0;
            if (variable_struct_exists(_info_item, "stats") && is_struct(_info_item.stats)) {
                if (variable_struct_exists(_info_item.stats, "damage")) _d0 = _info_item.stats.damage;
                if (variable_struct_exists(_info_item.stats, "hp"))     _h0 = _info_item.stats.hp;
                if (variable_struct_exists(_info_item.stats, "speed"))  _s0 = _info_item.stats.speed;
            }
            if (_d0 != 0) _st_pre += "Урон: +" + string(_d0) + "\n";
            if (_h0 != 0) _st_pre += "HP: +" + string(_h0) + "\n";
            if (_s0 != 0) _st_pre += "Скор: +" + string(_s0) + "\n";
            if (_st_pre != "") _full_h += string_height_ext(_st_pre, _line_h, _wrap_w) + 8;
        }
    }

    // Ограничиваем прокрутку
    var _max_scroll = max(0, _full_h - _content_h);
    _g.inv_desc_scroll = clamp(_g.inv_desc_scroll, 0, _max_scroll);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_font(fnt_ithaca);

    if (_info_item != undefined && _info_item != noone && is_struct(_info_item)) {
        var _cur_y = _ty - _g.inv_desc_scroll;

        // Имя
        draw_set_color(make_color_rgb(245, 220, 145));
        draw_text_ext(_tx, _cur_y, string(_info_item.name), _line_h, _wrap_w);
        _cur_y += string_height_ext(string(_info_item.name), _line_h, _wrap_w) + 8;

        // Описание
        draw_set_color(make_color_rgb(210, 210, 220));
        draw_text_ext(_tx, _cur_y, string(_info_item.description), _line_h, _wrap_w);
        _cur_y += string_height_ext(string(_info_item.description), _line_h, _wrap_w) + 8;

        // Эффект
        if (string(_info_item.effect_text) != "") {
            draw_set_color(make_color_rgb(150, 220, 150));
            draw_text_ext(_tx, _cur_y, string(_info_item.effect_text), _line_h, _wrap_w);
            _cur_y += string_height_ext(string(_info_item.effect_text), _line_h, _wrap_w) + 8;
        }

        // Статы
        var _cat = scr_item_get_category(_info_item);
        if (_cat == "weapon" || _cat == "magic" || _info_item.edible) {
            var _st = "";
            var _dmg_v = 0, _hp_v = 0, _spd_v = 0;
            if (variable_struct_exists(_info_item, "stats") && is_struct(_info_item.stats)) {
                if (variable_struct_exists(_info_item.stats, "damage")) _dmg_v = _info_item.stats.damage;
                if (variable_struct_exists(_info_item.stats, "hp"))     _hp_v  = _info_item.stats.hp;
                if (variable_struct_exists(_info_item.stats, "speed"))  _spd_v = _info_item.stats.speed;
            }
            if (_dmg_v != 0) _st += "Урон: +" + string(_dmg_v) + "\n";
            if (_hp_v != 0)  _st += "HP: +" + string(_hp_v) + "\n";
            if (_spd_v != 0) _st += "Скор: +" + string(_spd_v) + "\n";
            if (_st != "") {
                draw_set_color(make_color_rgb(175, 225, 255));
                draw_text_ext(_tx, _cur_y, _st, _line_h, _wrap_w);
            }
        }

        // Цена и подсказки — фиксированно внизу панели
        draw_set_color(make_color_rgb(205, 195, 155));
        draw_text(_tx, _dy + _dh - 92, "Цена: " + string(_info_item.price));

    } else {
        draw_set_color(make_color_rgb(145, 145, 155));
        draw_text(_dx + 14, _dy + 14, "Нет предмета");
    }

    // Полоса прокрутки (если есть что листать)
    if (_max_scroll > 0) {
        var _bar_x = _dx + _dw - 8;
        var _bar_y = _dy + 12;
        var _bar_h = _content_h;
        var _bar_w = 4;

        draw_set_color(make_color_rgb(40, 40, 50));
        draw_rectangle(_bar_x, _bar_y, _bar_x + _bar_w, _bar_y + _bar_h, false);

        var _thumb_h = max(16, _bar_h * (_content_h / max(1, _full_h)));
        var _thumb_y = _bar_y + (_bar_h - _thumb_h) * (_g.inv_desc_scroll / _max_scroll);
        draw_set_color(make_color_rgb(200, 170, 90));
        draw_rectangle(_bar_x, _thumb_y, _bar_x + _bar_w, _thumb_y + _thumb_h, false);
    }

    draw_set_font(fnt_ithaca);
    draw_set_halign(fa_center);
    draw_set_valign(fa_top);

    var _hint1 = "1-4 / Клик - вкладки  |  ЛКМ - тащить";
    var _hint2 = "E - экипировать  |  R - выбросить  |  I / ESC - закрыть";

    var _hx = _px + _pw * 0.5;
    var _hy1 = _py + _ph - 86;
    var _hy2 = _py + _ph - 44;

    draw_set_color(c_black);
    draw_text_transformed(_hx + 2, _hy1 + 2, _hint1, 2, 2, 0);
    draw_text_transformed(_hx + 2, _hy2 + 2, _hint2, 2, 2, 0);

    draw_set_color(make_color_rgb(235, 228, 210));
    draw_text_transformed(_hx, _hy1, _hint1, 2, 2, 0);
    draw_text_transformed(_hx, _hy2, _hint2, 2, 2, 0);

    if (_g.drag_active && _g.drag_item != undefined && _g.drag_item != noone && is_struct(_g.drag_item)) {
        if (_g.drag_item.sprite != -1) {
            scr_inv_draw_sprite_centered(_g.drag_item.sprite, _mx, _my, 48);
        }
        draw_set_halign(fa_left);
        draw_set_valign(fa_top);
        draw_set_font(fnt_ithaca);
        scr_draw_text_outline(_mx + 16, _my - 10, "x" + string(_g.drag_item.quantity), c_white, c_black);
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_alpha(1);
}