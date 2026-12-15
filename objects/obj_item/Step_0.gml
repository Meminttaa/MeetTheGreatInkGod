var _inv_open = instance_exists(obj_gawain) && obj_gawain.inventory_open;
var _debug_block = instance_exists(obj_gawain) && obj_gawain.debug_ui_hovered;

if (drop_landed && !_inv_open && !_debug_block) {
    var _pick_e = place_meeting(x, y, obj_gawain) && keyboard_check_pressed(ord("E"));
    var _pick_mouse = hovered && mouse_check_button_pressed(mb_left);

    if (_pick_e || _pick_mouse) {
        scr_inventory_add(id);
        instance_destroy();
    }
}