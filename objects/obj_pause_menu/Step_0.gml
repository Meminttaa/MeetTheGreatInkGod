if (!closing) {
    slide_t = lerp(slide_t, 1, 0.18);
} else {
    slide_t = lerp(slide_t, 0, 0.22);
    if (slide_t < 0.02) {
        global.paused = false;
        instance_destroy();
        exit;
    }
}

if (esc_lock > 0) esc_lock--;
if (save_msg_timer > 0) save_msg_timer--;

if (closing) exit;

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _panel_w = _gw * 0.5;
var _panel_x = lerp(_gw, _gw - _panel_w, slide_t);

// Клавиатура
if (keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"))) {
    selected = (selected - 1 + array_length(menu_items)) mod array_length(menu_items);
    scr_play_sfx(snd_paper, 0.6, 1);
}
if (keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"))) {
    selected = (selected + 1) mod array_length(menu_items);
    scr_play_sfx(snd_paper, 0.6, 1);
}

// Мышь
var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);
var _item_h = 56;
var _list_y = _gh * 0.35;

for (var i = 0; i < array_length(menu_items); i++) {
    var _iy = _list_y + i * _item_h;
    if (point_in_rectangle(_mx, _my, _panel_x + 50, _iy - 8, _gw - 50, _iy + 40)) {
        selected = i;
        if (mouse_check_button_pressed(mb_left)) {
            scr_pause_activate(selected);
        }
    }
}

if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_space)) {
    scr_pause_activate(selected);
}

if (keyboard_check_pressed(vk_escape) && esc_lock <= 0) {
    closing = true;
}