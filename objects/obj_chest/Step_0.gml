// ============================================================================
// obj_chest :: Step
// ============================================================================
if (!variable_global_exists("paused")) global.paused = false;
if (global.paused) exit;
if (!instance_exists(obj_gawain)) exit;

var _g = obj_gawain;

var _dist = point_distance(x, y, _g.x, _g.y);
var _near = (_dist <= 56);
var _inv_block = variable_instance_exists(_g.id, "inventory_open") && _g.inventory_open;

// Подсказка (как у бочки)
show_hint = (_near && !gui_open && !_inv_block);

// E — открыть (если закрыто) или закрыть (если открыто)
if (_near && !_inv_block && keyboard_check_pressed(ord("E"))) {
    if (!gui_open) {
        gui_open = true;
        gui_item_idx = 0;
        is_opened = true;
        // Спрайт открытого сундука (без анимации)
        if (spr_open != -1) {
            sprite_index = spr_open;
            image_index = 0;
        }
    } else {
        gui_open = false;
        // Возврат к закрытому спрайту
        if (spr_closed != -1) {
            sprite_index = spr_closed;
            image_index = 0;
        }
    }
}

if (gui_open) {
    // Esc — закрыть
    if (keyboard_check_pressed(vk_escape)) {
        gui_open = false;
        if (spr_closed != -1) {
            sprite_index = spr_closed;
            image_index = 0;
        }
        exit;
    }

    var _n = array_length(loot_items);
    if (_n > 0) {
        if (keyboard_check_pressed(vk_left))  gui_item_idx = max(0, gui_item_idx - 1);
        if (keyboard_check_pressed(vk_right)) gui_item_idx = min(_n - 1, gui_item_idx + 1);

        // ЛКМ по слоту — забрать предмет
        var _mx = device_mouse_x_to_gui(0);
        var _my = device_mouse_y_to_gui(0);
        var _gw = display_get_gui_width();
        var _gh = display_get_gui_height();
        var _cx = _gw * 0.5;
        var _cy = _gh * 0.5;
        var _pw = 400;
        var _ph = 260;
        var _px = _cx - _pw * 0.5;
        var _py = _cy - _ph * 0.5;
        var _slot_size = 72;
        var _gap = 12;
        var _total_w = _n * _slot_size + (_n - 1) * _gap;
        var _start_x = _cx - _total_w * 0.5;
        var _slot_y = _py + 64;

        if (mouse_check_button_pressed(mb_left)) {
            for (var i = 0; i < _n; i++) {
                var _sx = _start_x + i * (_slot_size + _gap);
                if (point_in_rectangle(_mx, _my, _sx, _slot_y, _sx + _slot_size, _slot_y + _slot_size)) {
                    gui_item_idx = i;
                    var _it = loot_items[i];
                    if (!_it.taken) {
                        _it.taken = true;

                        // Особый случай: монеты → в gold
                        var _is_money = (_it.sprite == spr_money || _it.sprite == spr_money_more);
                        if (_is_money) {
                            var _amount = (_it.sprite == spr_money_more) ? irandom_range(50, 70) : irandom_range(10, 30);
                            if (variable_instance_exists(_g, "gold")) _g.gold += _amount;
                            else _g.gold = _amount;
                            scr_spawn_damage_number(_g.x, _g.y - 24, _amount, false);
                        } else {
                            var _tmp = instance_create_depth(_g.x, _g.y, _g.depth, obj_item);
                            _tmp.sprite_index = _it.sprite;
                            scr_item_init(_tmp, _it.sprite);
                            if (_tmp.item_name == "" || _tmp.item_name == undefined) _tmp.item_name = _it.name;
                            if (_tmp.item_description == "" || _tmp.item_description == undefined) _tmp.item_description = _it.desc;
                            _tmp.quantity = 1;
                            scr_inventory_add(_tmp);
                            instance_destroy(_tmp);
                        }
                    }
                    break;
                }
            }
        }
    }

    // Если всё забрали — помечаем сундук пустым, но GUI не закрываем
    var _all_taken = true;
    for (var i = 0; i < array_length(loot_items); i++) {
        if (!loot_items[i].taken) { _all_taken = false; break; }
    }
    if (_all_taken && has_loot) {
        has_loot = false;
    }
}