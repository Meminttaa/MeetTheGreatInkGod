/// @description Проверка: занято ли место тайлами коллизии ИЛИ объектами-препятствиями
/// @param {real} _x
/// @param {real} _y
/// @param {Array} _layers
/// @returns {Bool}
function scr_is_blocked(_x, _y, _layers) {
    // Тайлы
    if (array_length(_layers) > 0) {
        if (place_meeting(_x, _y, _layers)) return true;
    }
    // Объекты-препятствия
    if (instance_place(_x, _y, obj_barrel) != noone) return true;
    if (instance_place(_x, _y, obj_chest)  != noone) return true;
    // NPC блокируют только если это НЕ сам проверяющий (проверка через id не нужна: instance_place вернёт любой, включая себя; поэтому для NPC сделаем отдельную функцию ниже)
    return false;
}