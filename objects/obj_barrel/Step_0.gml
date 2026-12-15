if (hp <= 0 && !is_broken) {
    is_broken = true;
    sprite_index = spr_barrel_hit;
    image_index = 0;
    image_speed = 1;

    // Выпадение только если ещё не дропали
    if (!has_dropped) {
        has_dropped = true;
        var _count = irandom_range(1, 2);
        for (var i = 0; i < _count; i++) {
            var _spr = loot_table[irandom(array_length(loot_table) - 1)];
            scr_drop_item(_spr, 1, x + irandom_range(-12, 12), y + irandom_range(-12, 12));
        }
    }

    hp = 1;
    alarm[0] = room_speed * 0.4;
}