/// @function scr_tutorial_notify_attack()
/// @description Засчитывает шаг 2 туториала (атака).
///              Вызывается из obj_gawain → Step в момент нажатия атаки.
///              Если туториал не активен или шаг не 2 - тихо ничего не делает.
function scr_tutorial_notify_attack() {
    if (!variable_global_exists("tutorial")) return;
    var _t = global.tutorial;
    if (!_t.active || _t.step != 2) return;

    _t.completed[1] = true;
    _t.step = 3;
    _t.popup_alpha = 0;
    _t.popup_text = "Пора убить первого монстра! Нажми ЛКМ чтобы собрать что-то полезное";
    _t.popup_icon = 2;
    _t.lock_pickup = false;

    // звук появления подсказки (если ресурс есть - проиграет, если нет - молча пропустит)
    if (audio_exists(snd_tut_popup)) {
        audio_play_sound(snd_tut_popup, 1, false);
    }
}