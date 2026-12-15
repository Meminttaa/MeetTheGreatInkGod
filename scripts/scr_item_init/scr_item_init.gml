/// @param {Id.Instance} _inst — экземпляр obj_item
/// @param {Asset.GMSprite} _spr — спрайт предмета
function scr_item_init(_inst, _spr) {
    _inst.item_sprite = _spr;
    _inst.sprite_index = _spr;

    var _spr_name = sprite_get_name(_spr);

    if (ds_map_exists(global.item_db, _spr_name)) {
        var _data = global.item_db[? _spr_name];
        _inst.item_name = _data.name;
        _inst.item_description = _data.description;
        _inst.effect_text = _data.effect_text;
        _inst.stats = _data.stats;
        _inst.price = _data.price;
        _inst.edible = _data.edible;
        _inst.stack_key = _spr_name;
    } else {
        // fallback, если спрайта нет в базе (например, spr_flesh / spr_tooth)
        _inst.item_name = _spr_name;
        _inst.item_description = "Неизвестный предмет.";
        _inst.effect_text = "";
        _inst.stats = { hp: 0, damage: 0, speed: 0 };
        _inst.price = 1;
        _inst.edible = false;
        _inst.stack_key = _spr_name;
    }
}