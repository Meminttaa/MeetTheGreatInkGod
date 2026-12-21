if (global.paused) exit;
// ============================================================================
// obj_barrel :: Step
// ============================================================================
if (!instance_exists(obj_gawain)) exit;
var _g = obj_gawain;

var _dist = point_distance(x, y, _g.x, _g.y);
var _near = (_dist <= 40);

// Подсказка, если рядом, ещё есть лут и бочка не открыта
show_hint = (_near && !is_opened && has_loot);

// Открытие по E
if (_near && !is_opened && has_loot && keyboard_check_pressed(ord("E"))) {
    is_opened = true;
    gui_open  = true;
    gui_item_idx = 0;
}

// Обработка GUI
if (gui_open) {
    var _n = array_length(loot_items);

    if (_n > 0) {
        if (keyboard_check_pressed(vk_left))  gui_item_idx = max(0, gui_item_idx - 1);
        if (keyboard_check_pressed(vk_right)) gui_item_idx = min(_n - 1, gui_item_idx + 1);

        if (keyboard_check_pressed(ord("E"))) {
            var _it = loot_items[gui_item_idx];
            if (!_it.taken) {
                _it.taken = true;

                var _tmp = instance_create_depth(_g.x, _g.y, _g.depth, obj_item);
                _tmp.sprite_index = _it.sprite;
                scr_item_init(_tmp, _it.sprite);
                _tmp.quantity = 1;
                scr_inventory_add(_tmp);
                instance_destroy(_tmp);
            }
        }

        if (keyboard_check_pressed(vk_escape)) {
            gui_open = false;
        }
    }

    // Если всё забрали — закрываем и помечаем, что лута больше нет
    var _all_taken = true;
    for (var i = 0; i < array_length(loot_items); i++) {
        if (!loot_items[i].taken) { _all_taken = false; break; }
    }
    if (_all_taken) {
        has_loot = false;
        gui_open = false;
    }
}