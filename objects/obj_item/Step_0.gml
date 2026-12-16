// Подбор предмета
var _inv_open   = instance_exists(obj_gawain) && obj_gawain.inventory_open;
var _debug_block = instance_exists(obj_gawain) && obj_gawain.debug_ui_hovered;
var _tut_block  = variable_global_exists("tutorial") && global.tutorial.lock_pickup;


if (drop_landed && !_inv_open && !_debug_block && !_tut_block) {
    var _pick_e     = place_meeting(x, y, obj_gawain) && keyboard_check_pressed(ord("E"));
    var _pick_mouse = hovered && mouse_check_button_pressed(mb_left);

    if (_pick_e || _pick_mouse) {
    if (variable_global_exists("tutorial") && global.tutorial.active) {
        scr_tutorial_notify_pickup();
    }
    scr_inventory_add(id);
    instance_destroy();
}
}