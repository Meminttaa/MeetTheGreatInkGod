if (global.paused) exit;
// ============================================================================
// obj_chest :: Step
// ============================================================================
if (!instance_exists(obj_gawain)) exit;

var _g = obj_gawain;
var _dist = point_distance(x, y, _g.x, _g.y);
var _near = (_dist <= 40);

show_hint = (_near && !is_opened && has_loot);

if (_near && !is_opened && has_loot && keyboard_check_pressed(ord("E"))) {
    is_opened = true;
    gui_open  = true;

    // Анимация открытия (один раз, остаётся на последнем кадре)
    var _open_spr = asset_get_index("spr_chest_open");
    if (_open_spr != -1) {
        sprite_index = _open_spr;
        image_index = 0;
        image_speed = 1;
        // Останавливаем на последнем кадре (если нужно)
        // Можно сделать в Step: если image_index >= sprite_get_number(sprite_index)-1 → image_speed = 0
    }

    if (asset_get_index("snd_chest_open") != -1) {
        scr_play_sfx(asset_get_index("snd_chest_open"));
    }
}

// Остановка анимации открытия на последнем кадре
if (is_opened && image_speed > 0 && sprite_index == asset_get_index("spr_chest_open")) {
    if (image_index >= sprite_get_number(sprite_index) - 1) {
        image_speed = 0;
        image_index = sprite_get_number(sprite_index) - 1;
    }
}

// Обработка GUI
if (gui_open) {
    var _n = array_length(loot_items);
    if (_n > 0) {
        var _it = loot_items[0]; // в сундуке 1 предмет
        if (!_it.taken && keyboard_check_pressed(ord("E"))) {
            _it.taken = true;
            // Создаём предмет и добавляем в инвентарь
            var _tmp = instance_create_depth(_g.x, _g.y, _g.depth, obj_item);
            _tmp.sprite_index = _it.sprite;
            scr_item_init(_tmp, _it.sprite);
            // Если в item_db нет записи — подставляем имя/описание из сундука
            if (_tmp.item_name == "" || _tmp.item_name == undefined) _tmp.item_name = _it.name;
            if (_tmp.item_description == "" || _tmp.item_description == undefined) _tmp.item_description = _it.desc;
            _tmp.quantity = 1;
            scr_inventory_add(_tmp);
            instance_destroy(_tmp);
        }
        if (keyboard_check_pressed(vk_escape)) gui_open = false;
    }
    // Если предмет забран — закрываем GUI
    if (array_length(loot_items) > 0 && loot_items[0].taken) {
        has_loot = false;
        gui_open = false;
    }
}