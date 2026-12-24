/// @function scr_tutorial_play_popup_sound()
/// @description Короткий звук появления новой подсказки.
///              Если звука snd_tut_popup нет - тихо ничего не делает.
function scr_tutorial_play_popup_sound() {
    if (asset_get_index("snd_tut_popup") != -1) {
        scr_play_sfx(snd_tut_popup, 1, 1);
    }
}