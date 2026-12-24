// ============================================================================
// obj_demon :: Draw
// ============================================================================
var _death_timer = variable_instance_exists(id, "death_timer") ? death_timer : 0;
var _hit_flash   = variable_instance_exists(id, "hit_flash") ? hit_flash : 0;

// Тень или чернильная лужа
if (is_dying) {
    var _p    = clamp(_death_timer / 28, 0, 1);
    var _fade = clamp(1 - (_death_timer - 26) / 20, 0, 1);

    draw_set_color(make_color_rgb(24, 14, 34));
    draw_set_alpha(0.55 * _p * _fade);
    draw_ellipse(x - 10 * _p, y + 4, x + 10 * _p, y + 12, false);
    draw_set_alpha(1);
} else {
    draw_set_color(c_black);
    draw_set_alpha(0.22);
    draw_ellipse(x - 9, y + 6, x + 9, y + 12, false);
    draw_set_alpha(1);
}

// Спрайт
draw_sprite_ext(
    sprite_index, image_index,
    x, y,
    image_xscale, image_yscale, image_angle,
    image_blend, image_alpha
);

// Вспышка в момент смерти
if (_hit_flash > 0) {
    var _flash_alpha = (_hit_flash / 6) * 0.85;
    gpu_set_blendmode(bm_add);
    draw_sprite_ext(
        sprite_index, image_index,
        x, y,
        image_xscale, image_yscale, image_angle,
        make_color_rgb(255, 220, 200), image_alpha * _flash_alpha
    );
    gpu_set_blendmode(bm_normal);
}