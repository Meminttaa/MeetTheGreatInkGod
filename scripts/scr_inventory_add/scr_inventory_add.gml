function scr_inventory_add(_item) {
    var _inv = obj_gawain.inventory;
    var _key = _item.stack_key;
    var _qty = _item.quantity;

    for (var i = 0; i < array_length(_inv); i++) {
        if (_inv[i].stack_key == _key) {
            _inv[i].quantity += _qty;
            return true;
        }
    }

    array_push(_inv, {
        stack_key: _key,
        sprite: _item.item_sprite,
        name: _item.item_name,
        description: _item.item_description,
        effect_text: _item.effect_text,
        stats: { hp: _item.stats.hp, damage: _item.stats.damage, speed: _item.stats.speed }, // копия, чтобы не мутировать базу
        price: _item.price,
        edible: _item.edible,
        quantity: _qty
    });
    return true;
}