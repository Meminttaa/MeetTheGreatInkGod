function scr_inventory_add(_item) {
    if (!instance_exists(obj_gawain)) return false;
    if (!instance_exists(_item)) return false;

    var _g = instance_find(obj_gawain, 0);
    if (!variable_instance_exists(_g, "inventory")) _g.inventory = [];

    var _inv = _g.inventory;
    var _key = _item.stack_key;
    var _qty = _item.quantity;

    // Стакинг по stack_key
    for (var i = 0; i < array_length(_inv); i++) {
        if (_inv[i].stack_key == _key) {
            _inv[i].quantity += _qty;
            return true;
        }
    }

    // Копия stats (если есть)
    var _stats = { hp: 0, damage: 0, speed: 0 };
    if (variable_instance_exists(_item, "stats") && is_struct(_item.stats)) {
        if (variable_struct_exists(_item.stats, "hp"))     _stats.hp     = _item.stats.hp;
        if (variable_struct_exists(_item.stats, "damage")) _stats.damage = _item.stats.damage;
        if (variable_struct_exists(_item.stats, "speed"))  _stats.speed  = _item.stats.speed;
    }

    array_push(_inv, {
        stack_key: _key,
        sprite: _item.item_sprite,
        name: _item.item_name,
        description: _item.item_description,
        effect_text: _item.effect_text,
        stats: _stats,
        price: _item.price,
        edible: _item.edible,
        quantity: _qty
    });
    return true;
}