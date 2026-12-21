/// @function scr_item_db_add(sprite, name, description, effect_text, stats, price, edible)
/// @description Добавляет запись в global.item_db по имени спрайта.
///              Если global.item_db ещё не создан — создаёт (страховка).
/// @param {asset} _spr — спрайт предмета (Asset)
/// @param {string} _name — название
/// @param {string} _desc — описание
/// @param {string} _effect — текст эффекта
/// @param {struct} _stats — { hp, damage, speed }
/// @param {Real} _price — цена
/// @param {bool} _edible — съедобно ли
function scr_item_db_add(_spr, _name, _desc, _effect, _stats, _price, _edible) {
    if (!variable_global_exists("item_db")) {
        global.item_db = ds_map_create();
    }

    // Ключ — имя спрайта (строка). scr_item_init ищет именно по имени спрайта.
    var _key = sprite_get_name(_spr);

    global.item_db[? _key] = {
        name: _name,
        description: _desc,
        effect_text: _effect,
        stats: _stats,
        price: _price,
        edible: _edible
    };
}