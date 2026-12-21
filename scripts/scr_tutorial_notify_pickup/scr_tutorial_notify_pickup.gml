/// @function scr_tutorial_notify_pickup()
/// @description Засчитывает шаг 3 туториала (подбор предмета).
function scr_tutorial_notify_pickup() {
    if (!variable_global_exists("tutorial")) return;
    var _t = global.tutorial;
    if (!_t.active || _t.step != 3) return;

    _t.completed[2] = true;
    _t.first_item_picked = true;
    _t.step = 4;
    _t.popup_alpha = 0;
    _t.popup_text = "Нажми I - открой инвентарь";
    _t.popup_icon = 3;
    _t.prompt_target_x = -1;
    _t.prompt_target_y = -1;
    _t.prompt_item_id  = -1;
    scr_tutorial_play_popup_sound();
}