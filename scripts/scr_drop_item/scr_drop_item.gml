/// @param {Asset.GMSprite} _spr - спрайт выбрасываемого предмета
/// @param {Real} _qty - количество
/// @param {Real} _x - координата X
/// @param {Real} _y - координата Y
function scr_drop_item(_spr, _qty, _x, _y) {
    var _found = noone;
    var _spr_name = sprite_get_name(_spr);

    // Ищем рядом такой же предмет для стакинга
    with (obj_item) {
        if (stack_key == _spr_name && point_distance(x, y, _x, _y) <= 32) {
            _found = id;
            break;
        }
    }

    if (_found != noone) {
        _found.quantity += _qty;
    } else {
        var _item = instance_create_layer(_x, _y, "Instances", obj_item);
        scr_item_init(_item, _spr);
        _item.quantity = _qty;
    }
}