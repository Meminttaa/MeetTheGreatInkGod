/// @function scr_tutorial_step(gawain_id)
function scr_tutorial_step(_gawain_id) {
    if (!variable_global_exists("tutorial")) return;
    if (!instance_exists(_gawain_id)) return;

    var _t = global.tutorial;
    if (is_undefined(_t) || _t == noone || !is_struct(_t)) return;
    if (!variable_struct_exists(_t, "active") || !variable_struct_exists(_t, "step")) return;

    if (!_t.active || _t.step <= 0 || _t.step >= 5) return;

    if (variable_instance_exists(_gawain_id, "is_dead") && _gawain_id.is_dead) return;

    _t.popup_alpha = lerp(_t.popup_alpha, 1, 0.14);
    if (_t.popup_alpha > 0.99) _t.popup_alpha = 1;

    switch (_t.step) {
        case 1: {
            var _vx = variable_instance_exists(_gawain_id, "vx") ? _gawain_id.vx : 0;
            var _vy = variable_instance_exists(_gawain_id, "vy") ? _gawain_id.vy : 0;
            _t.walk_distance += point_distance(0, 0, _vx, _vy);

            if (_t.walk_distance >= _t.walk_target) {
                _t.completed[0] = true;
                _t.step = 2;
                _t.popup_alpha = 0;
                _t.popup_text = "ЛКМ - ударить";
                _t.popup_icon = 1;
                _t.lock_attack = false;
                _t.lock_pickup = true;
                scr_tutorial_play_popup_sound();
            }
            break;
        }

        case 2: {
            break;
        }

        case 3: {
            var _it = noone;
            var _best_dist = 96;

            with (obj_item) {
                if (variable_instance_exists(id, "drop_landed") && drop_landed) {
                    var _d = point_distance(x, y, _gawain_id.x, _gawain_id.y);
                    if (_d <= _best_dist) {
                        _best_dist = _d;
                        _it = id;
                    }
                }
            }

            if (_it != noone) {
                _t.prompt_target_x = _it.x;
                _t.prompt_target_y = _it.y;
                _t.prompt_item_id  = _it;

                // Проверка наведения: сначала через hovered, если есть; иначе через мировые координаты мыши
                var _over = false;
                if (variable_instance_exists(_it, "hovered") && _it.hovered) {
                    _over = true;
                } else {
                    var _cam = view_camera[0];
                    var _vx_w = camera_get_view_x(_cam);
                    var _vy_w = camera_get_view_y(_cam);
                    var _vw   = camera_get_view_width(_cam);
                    var _vh   = camera_get_view_height(_cam);
                    var _gw   = display_get_gui_width();
                    var _gh   = display_get_gui_height();
                    var _mx_w = _vx_w + device_mouse_x_to_gui(0) * (_vw / _gw);
                    var _my_w = _vy_w + device_mouse_y_to_gui(0) * (_vh / _gh);
                    _over = position_meeting(_mx_w, _my_w, _it);
                }

                var _pressed = mouse_check_button_pressed(mb_left)
                            || mouse_check_button_pressed(mb_right);
                var _inv_open = variable_instance_exists(_gawain_id, "inventory_open") && _gawain_id.inventory_open;

                if (_over && _pressed && !_inv_open) {
                    _t.completed[2] = true;
                    _t.first_item_picked = true;
                    _t.step = 4;
                    _t.popup_alpha = 0;
                    _t.popup_text = "Нажми I - открой инвентарь";
                    _t.popup_icon = 3;
                    _t.prompt_target_x = -1;
                    _t.prompt_target_y = -1;
                    _t.prompt_item_id  = -1;
                    scr_tutorial_play_popup_sound();
                }
            } else {
                _t.prompt_target_x = -1;
                _t.prompt_target_y = -1;
                _t.prompt_item_id  = -1;
            }
            break;
        }

        case 4: {
            break;
        }
    }
}