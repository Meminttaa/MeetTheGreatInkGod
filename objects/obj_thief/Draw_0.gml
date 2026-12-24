// ============================================================================
// obj_thief :: Draw
// ============================================================================
// Тень под ногами (как у демона)
if (!is_dying) {
    draw_set_color(c_black);
    draw_set_alpha(0.22);
    draw_ellipse(x - 9, y + 6, x + 9, y + 12, false);
    draw_set_alpha(1);
}

// Спрайт (draw_self — как у демона draw_sprite_ext в (x, y))
draw_self();