/// @function scr_trade_init()
/// @description Инициализация глобальной структуры торговли (если нужно).
function scr_trade_init() {
    if (!variable_global_exists("trade")) {
        global.trade = {
            active: false,
            merchant_id: noone,
            is_suspicious: false,
            stock: [],
            selected: 0,
            tab: 0 // 0 = купить, 1 = продать
        };
    }
}

/// @function scr_trade_generate_stock(is_suspicious)
/// @description Генерирует ассортимент товаров из global.item_db.
///              Обычный торговец: 5–6 товаров, малый шанс редких.
///              Подозрительный: 5–6 товаров, высокий шанс редких.
function scr_trade_generate_stock(_is_suspicious) {
    var _stock = [];
    if (!variable_global_exists("item_db")) return _stock;

    // Собираем все ключи item_db
    var _keys = ds_map_keys_to_array(global.item_db);
    var _count = irandom_range(5, 6);
    var _used = [];

    var _guard = 0;
    while (array_length(_stock) < _count && _guard < 100) {
        _guard++;
        var _k = _keys[irandom(array_length(_keys) - 1)];
        if (variable_struct_exists(global.item_db, _k)) continue; // ds_map: проверим ниже

        var _item = global.item_db[? _k];
        if (!is_struct(_item)) continue;

        // Не берём уже добавленные
        var _dup = false;
        for (var i = 0; i < array_length(_used); i++) {
            if (_used[i] == _k) { _dup = true; break; }
        }
        if (_dup) continue;

        // Редкость по цене
        var _price = variable_struct_exists(_item, "price") ? _item.price : 5;
        var _rare = (_price >= 15);
        var _chance = _is_suspicious ? 0.6 : 0.2;

        if (_rare && random(1) > _chance) continue; // редкий не выпал — пропускаем

        var _spr = asset_get_index(_k);
        if (_spr == -1) continue;

        array_push(_stock, {
            key: _k,
            sprite: _spr,
            name: _item.name,
            price: _price,
            rare: _rare
        });
        array_push(_used, _k);
    }

    return _stock;
}

/// @function scr_trade_open(merchant_id, is_suspicious)
/// @description Открывает окно торговли с торговцем.
function scr_trade_open(_merchant_id, _is_suspicious) {
    scr_trade_init();
    global.trade.active = true;
    global.trade.merchant_id = _merchant_id;
    global.trade.is_suspicious = _is_suspicious;
    global.trade.stock = scr_trade_generate_stock(_is_suspicious);
    global.trade.selected = 0;
    global.trade.tab = 0;
}

/// @function scr_trade_close()
function scr_trade_close() {
    scr_trade_init();
    global.trade.active = false;
    global.trade.merchant_id = noone;
    global.trade.stock = [];
    global.trade.selected = 0;
    global.trade.tab = 0;
}

/// @function scr_trade_buy(index)
/// @description Купить товар из ассортимента.
///              Обычный торговец — списание gold; подозрительный — списание max_hp (навсегда).
function scr_trade_buy(_index) {
    scr_trade_init();
    if (!instance_exists(obj_gawain)) return;
    if (_index < 0 || _index >= array_length(global.trade.stock)) return;

    var _g = instance_find(obj_gawain, 0);
    var _it = global.trade.stock[_index];
    var _price = _it.price;

    if (global.trade.is_suspicious) {
        // Валюта — здоровье (max_hp навсегда)
        if (_g.max_hp <= _price + 10) return; // не даём убить себя
        _g.max_hp -= _price;
        _g.hp = min(_g.hp, _g.max_hp);
    } else {
        // Валюта — золото
        if (variable_instance_exists(_g, "gold") == false) _g.gold = 0;
        if (_g.gold < _price) return;
        _g.gold -= _price;
    }

    // Выдать предмет в инвентарь
    var _tmp = instance_create_depth(_g.x, _g.y, _g.depth, obj_item);
    _tmp.sprite_index = _it.sprite;
    scr_item_init(_tmp, _it.sprite);
    _tmp.quantity = 1;
    scr_inventory_add(_tmp);
    instance_destroy(_tmp);

    // Убираем товар из ассортимента
    array_delete(global.trade.stock, _index, 1);
    global.trade.selected = clamp(global.trade.selected, 0, max(0, array_length(global.trade.stock) - 1));
}

/// @function scr_trade_sell(inv_index)
/// @description Продать предмет из инвентаря (50% цены).
function scr_trade_sell(_inv_index) {
    scr_trade_init();
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);
    if (!variable_instance_exists(_g, "inventory")) return;
    if (_inv_index < 0 || _inv_index >= array_length(_g.inventory)) return;

    var _slot = _g.inventory[_inv_index];
    var _price = variable_struct_exists(_slot, "price") ? _slot.price : 1;
    var _sell = max(1, floor(_price * 0.5));

    if (variable_instance_exists(_g, "gold") == false) _g.gold = 0;
    _g.gold += _sell;

    array_delete(_g.inventory, _inv_index, 1);
    if (variable_instance_exists(_g, "selected_slot")) {
        _g.selected_slot = clamp(_g.selected_slot, 0, max(0, array_length(_g.inventory) - 1));
    }
}