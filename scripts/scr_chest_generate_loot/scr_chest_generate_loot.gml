/// @description Сгенерировать лут в сундуке (1–2 предмета из loot_table)
function scr_chest_generate_loot() {
    loot_items = [];
    has_loot = true;
    is_opened = false;
    gui_open = false;
    gui_item_idx = 0;
    show_hint = false;
    image_speed = 0;
    image_index = 0;

    if (variable_instance_exists(id, "spr_closed") && spr_closed != -1) {
        sprite_index = spr_closed;
        mask_index = spr_closed;
    }

    if (array_length(loot_table) <= 0) return;

    var _count = irandom_range(1, 2); // 1–2 предмета
    for (var i = 0; i < _count; i++) {
        var _entry = loot_table[irandom(array_length(loot_table) - 1)];
        array_push(loot_items, {
            sprite: _entry.sprite,
            name:   _entry.name,
            desc:   _entry.desc,
            taken:  false
        });
    }
}