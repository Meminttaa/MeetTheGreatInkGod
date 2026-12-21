function scr_pause_activate(_index) {
    var _self = instance_find(obj_pause_menu, 0);
    if (!instance_exists(_self)) return;

    switch (_index) {
        case 0: // Продолжить
            _self.closing = true;
            break;

        case 1: // Сохраниться
            if (scr_save_game()) _self.save_msg_timer = 120;
            break;

        case 2: // Настройки
            // Пока можно уведомить или открыть заглушку:
            _self.save_msg_timer = 0;
            // Если хотите вернуться в меню настроек — лучше сделать отдельный panel_state
            break;

        case 3: // Выйти в главное меню
            global.paused = false;
            global.ink_fx = [];
            global.dmg_numbers = [];
            instance_destroy();
            room_goto(rm_main_menu);
            break;

        case 4: // Выход из игры
            game_end();
            break;
    }
}