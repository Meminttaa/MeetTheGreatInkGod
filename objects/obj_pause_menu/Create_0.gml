slide_t  = 0;      // 0 — справа за экраном, 1 — выехало
closing  = false;
selected = 0;
esc_lock = 6;      // защита от мгновенного закрытия в кадр открытия
save_msg_timer = 0;
panel_state = "main"; // "main" | "settings" (можно расширить)

menu_items = [
    "Продолжить",
    "Сохраниться",
    "Настройки",
    "Выйти в главное меню",
    "Выход из игры"
];

global.paused = true;