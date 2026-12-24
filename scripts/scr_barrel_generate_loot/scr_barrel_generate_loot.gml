/// @description Сгенерировать лут в бочке (1–3 предмета еды)
function scr_barrel_generate_loot() {
    loot_items = [];
    has_loot = true;
    is_opened = false;
    gui_open = false;
    gui_item_idx = 0;
    show_hint = false;

    if (array_length(loot_table) <= 0) return;

    var _count = irandom_range(1, 3);
    for (var i = 0; i < _count; i++) {
        var _spr = loot_table[irandom(array_length(loot_table) - 1)];
        array_push(loot_items, { sprite: _spr, taken: false });
    }
}