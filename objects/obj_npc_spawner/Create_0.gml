/// @description Контроллер спавна NPC
if (!variable_global_exists("npc_db")) scr_npc_db_init();
if (!variable_global_exists("paused")) global.paused = false;

max_npcs       = 7;
respawn_delay  = 60 * 60; // 60 секунд
respawn_timer  = 0;
_initialized   = false;   // флаг: заполнение выполним на первом Step