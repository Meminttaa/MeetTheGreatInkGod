/// @description Отрисовка NPC: спрайт (с растворением при смерти), HP-бар, имя, [E] Говорить, пузырь диалога
// --- Спрайт ---
if (is_dead) {
    // Растворение: альфа уменьшается по dead_timer
    var _a = image_alpha;
    if (dead_timer <= 60) {
        _a = clamp(dead_timer / 60, 0, 1);
    }
    draw_sprite_ext(sprite_index, image_index, x, y, image_xscale, image_yscale, image_angle, image_blend, _a);
} else {
    draw_self();
}

// --- HP-бар (если повреждён) ---
if (hp < max_hp && !is_dead) {
    var _w = 28 * 1.5;
    var _x = x - _w * 0.5;
    var _y = y - sprite_height * 1.5 - 6;

    draw_set_color(c_black);
    draw_rectangle(_x - 1, _y - 1, _x + _w + 1, _y + 4, false);
    draw_set_color(c_red);
    draw_rectangle(_x, _y, _x + _w * (hp / max_hp), _y + 3, false);
    draw_set_color(make_color_rgb(90, 75, 75));
    draw_rectangle(_x, _y, _x + _w, _y + 3, true);
}

// --- Пузырь диалога (если этот NPC — источник пузыря) ---
if (!is_dead && variable_global_exists("dialogue") && is_struct(global.dialogue)) {
    if (global.dialogue.bubble_npc == id && global.dialogue.bubble_timer > 0) {
        scr_dialogue_bubble_draw();
    }
}

// --- Имя и подсказка [E] Говорить ---
if (!is_dead) {
    var _has_bubble = variable_global_exists("dialogue")
        && is_struct(global.dialogue)
        && global.dialogue.bubble_npc == id
        && global.dialogue.bubble_timer > 0;

    gpu_set_texfilter(false);

    draw_set_font(fnt_ithaca_small);
    draw_set_halign(fa_center);
    draw_set_valign(fa_bottom);

    var _ty = bbox_top - 10;

    // Имя — только если нет пузыря и не активен диалог
    if (!_has_bubble && !dialog_active) {
        draw_set_color(c_black);
        draw_text(x + 1, _ty - 16 + 1, display_name);
        draw_set_color(c_white);
        draw_text(x, _ty - 16, display_name);
    }

    // Подсказка [E] Говорить — только если нет пузыря и не в диалоге
    if (show_prompt && !_has_bubble && !dialog_active) {
        draw_set_color(c_black);
        draw_text(x + 1, _ty + 1, "[E] Говорить");
        draw_set_color(c_yellow);
        draw_text(x, _ty, "[E] Говорить");
    }

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_font(-1);
}