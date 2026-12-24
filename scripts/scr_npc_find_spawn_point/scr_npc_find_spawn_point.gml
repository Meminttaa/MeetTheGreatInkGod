/// @description Поиск валидной точки для спавна NPC
function scr_npc_find_spawn_point() {
    var _cam = view_camera[0];
    var _cam_l = camera_get_view_x(_cam);
    var _cam_t = camera_get_view_y(_cam);
    var _cam_r = _cam_l + camera_get_view_width(_cam);
    var _cam_b = _cam_t + camera_get_view_height(_cam);

    var _layers = [];
    var _layer_names = [
        "Tiles_Collision", "Tiles_Collision_8x8", "Tiles_collision_8x8",
        "Tiles_Walls", "Tiles_Walls_2", "Tiles_Trees",
        "Tiles_Buildings", "Tiles_Buildings_2", "Tiles_Ladder"
    ];
    for (var i = 0; i < array_length(_layer_names); i++) {
        var _id = layer_tilemap_get_id(_layer_names[i]);
        if (_id != -1) array_push(_layers, _id);
    }

    var _room_w = room_width;
    var _room_h = room_height;
    var _margin  = 64;

    for (var _i = 0; _i < 120; _i++) {
        var _tx = irandom_range(_margin, _room_w - _margin);
        var _ty = irandom_range(_margin, _room_h - _margin);

        var _on_screen = point_in_rectangle(_tx, _ty, _cam_l - 64, _cam_t - 64, _cam_r + 64, _cam_b + 64);
        if (_on_screen) continue;

        var _blocked = false;
        for (var _l = 0; _l < array_length(_layers); _l++) {
            var _tid = _layers[_l];
            var _tile = tilemap_get_at_pixel(_tid, _tx, _ty);
            if (_tile != 0) { _blocked = true; break; }
        }
        if (_blocked) continue;

        if (instance_position(_tx, _ty, obj_barrel)) continue;
        if (instance_position(_tx, _ty, obj_chest))  continue;

        var _too_close = false;
        with (obj_npc_base) {
            if (point_distance(x, y, _tx, _ty) < 96) { _too_close = true; break; }
        }
        if (_too_close) continue;

        return { x: _tx, y: _ty };
    }
    return undefined;
}