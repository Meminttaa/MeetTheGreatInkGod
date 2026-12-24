// ============================================================================
// obj_loot_point :: Step
// ============================================================================
if (!variable_global_exists("paused")) global.paused = false;
if (global.paused) exit;

// Если лут уже создан и жив — ничего не делаем
if (spawned_loot != noone && instance_exists(spawned_loot)) exit;

// Если лута нет — ждём таймер и спавним
if (spawn_timer > 0) {
    spawn_timer--;
    exit;
}

// Выбор типа: сундук или бочка
var _is_chest = (random(1) < chest_chance);

// Создаём на слое "Instances" (чтобы Y-sort/слои работали как у остальных объектов)
var _layer = layer_get_id("Instances");
var _inst;
if (_layer != -1) {
    _inst = instance_create_layer(x, y, "Instances", _is_chest ? obj_chest : obj_barrel);
} else {
    _inst = instance_create_depth(x, y, -y, _is_chest ? obj_chest : obj_barrel);
}

if (instance_exists(_inst)) {
    spawned_loot = _inst;
    // (опционально) можно передать точке тип для отладки
    loot_type = _is_chest ? "chest" : "barrel";
}