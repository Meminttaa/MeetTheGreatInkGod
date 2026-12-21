/// @function scr_tutorial_notify_inventory_opened()
/// @description Засчитывает шаг 4 туториала (открытие инвентаря).
///              Вызывается из obj_gawain → Step в момент нажатия I.
///              Если туториал не активен или шаг не 4 - тихо ничего не делает.
function scr_tutorial_notify_inventory_opened() {
    if (!variable_global_exists("tutorial")) return;
    var _t = global.tutorial;
    if (!_t.active || _t.step != 4) return;

    _t.completed[3] = true;
    _t.step = 5;
    _t.active = false;
    _t.popup_alpha = 0;
    _t.popup_text = "";
    _t.popup_icon = -1;

    // На всякий случай снимаем блокировки
    _t.lock_attack = false;
    _t.lock_pickup = false;
}