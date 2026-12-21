/// @function scr_tutorial_step(gawain_id)
function scr_tutorial_step(_gawain_id) {
    if (!variable_global_exists("tutorial")) return;
    var _t = global.tutorial;

    // Защита от сброшенного/неинициализированного global.tutorial
    if (is_undefined(_t) || _t == noone || !is_struct(_t)) return;
    if (!variable_struct_exists(_t, "active") || !variable_struct_exists(_t, "step")) return;

    if (!_t.active || _t.step <= 0 || _t.step >= 5) return;

    if (_gawain_id.is_dead) return;

    _t.popup_alpha = lerp(_t.popup_alpha, 1, 0.14);
    if (_t.popup_alpha > 0.99) _t.popup_alpha = 1;

    switch (_t.step) {
        case 1: {
            _t.walk_distance += point_distance(0, 0, _gawain_id.vx, _gawain_id.vy);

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
                if (drop_landed) {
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

                var _mx = device_mouse_x_to_gui(0);
                var _my = device_mouse_y_to_gui(0);
                var _over = position_meeting(_mx, _my, _it);

                var _pressed = mouse_check_button_pressed(mb_left)
                            || mouse_check_button_pressed(mb_right);

                if (_over && _pressed && !_gawain_id.inventory_open) {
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