if (variable_instance_exists(id, "cam_base_w") && view_enabled && view_camera[0] != -1) {
    var _cam = view_camera[0];

    // Зажимаем Tab (удерживать) — плавно отдаляем камеру
    var _zoom_held = (keyboard_check(vk_tab) && !inventory_open) ? cam_zoom_out_mult : 1.0;
    cam_zoom_cur = lerp(cam_zoom_cur, _zoom_held, 0.14);
    if (abs(cam_zoom_cur - _zoom_held) < 0.002) cam_zoom_cur = _zoom_held;
    cam_zoom_target = _zoom_held;

    // Размер вида кратно 2 — чтобы пиксельная сетка не рябила
    var _new_w = max(64, round((cam_base_w * cam_zoom_cur) / 2) * 2);
    var _new_h = max(64, round((cam_base_h * cam_zoom_cur) / 2) * 2);
    camera_set_view_size(_cam, _new_w, _new_h);

    // Держим камеру на герое и ограничиваем краями комнаты (если комната больше вида)
    var _cx = x - _new_w * 0.5;
    var _cy = y - _new_h * 0.5;
    if (room_width > _new_w) _cx = clamp(_cx, 0, room_width - _new_w);
    if (room_height > _new_h) _cy = clamp(_cy, 0, room_height - _new_h);

    camera_set_view_pos(_cam, round(_cx), round(_cy));
}