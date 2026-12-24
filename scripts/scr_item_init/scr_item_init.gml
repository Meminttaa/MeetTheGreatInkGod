/// @param {Id.Instance} _inst - экземпляр obj_item
/// @param {Asset.GMSprite} _spr - спрайт предмета
function scr_item_init(_inst, _spr) {
    if (!instance_exists(_inst)) return;

    _inst.item_sprite = _spr;
    _inst.sprite_index = _spr;

    var _spr_name = (_spr != -1) ? sprite_get_name(_spr) : "";

    // Безопасная проверка базы
    if (!variable_global_exists("item_db") || !ds_exists(global.item_db, ds_type_map)) {
        scr_item_database_init();
    }

    if (_spr != -1 && ds_map_exists(global.item_db, _spr_name)) {
        var _data = global.item_db[? _spr_name];
        _inst.item_name = _data.name;
        _inst.item_description = _data.description;
        _inst.effect_text = _data.effect_text;

        // Копия stats, чтобы не мутировать базу
        _inst.stats = { hp: 0, damage: 0, speed: 0 };
        if (variable_struct_exists(_data, "stats") && is_struct(_data.stats)) {
            if (variable_struct_exists(_data.stats, "hp"))     _inst.stats.hp     = _data.stats.hp;
            if (variable_struct_exists(_data.stats, "damage")) _inst.stats.damage = _data.stats.damage;
            if (variable_struct_exists(_data.stats, "speed"))  _inst.stats.speed  = _data.stats.speed;
        }

        _inst.price = _data.price;
        _inst.edible = _data.edible;
        _inst.stack_key = _spr_name;
    } else {
        _inst.item_name = (_spr_name != "") ? _spr_name : "Неизвестный предмет";
        _inst.item_description = "Неизвестный предмет.";
        _inst.effect_text = "";
        _inst.stats = { hp: 0, damage: 0, speed: 0 };
        _inst.price = 1;
        _inst.edible = false;
        _inst.stack_key = _spr_name;
    }

    // Стандартные поля obj_item (на случай, если Create их не задал)
    if (!variable_instance_exists(_inst.id, "quantity")) _inst.quantity = 1;
    if (!variable_instance_exists(_inst.id, "hovered"))  _inst.hovered  = false;
    if (!variable_instance_exists(_inst.id, "drop_landed")) _inst.drop_landed = false;
}