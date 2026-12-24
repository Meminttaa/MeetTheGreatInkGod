/// @description Отладочная информация (можно убрать)
if (global.dev_mode_enabled) {
    draw_set_color(c_yellow);
    draw_set_font(fnt_item_small);
    draw_text(10, 10, "NPC: " + string(instance_number(obj_npc_base)) + "/" + string(max_npcs)
              + " | Respawn: " + string(respawn_timer));
    draw_set_color(c_white);
}