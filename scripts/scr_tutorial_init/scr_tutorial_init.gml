/// @function scr_tutorial_init()
/// @description Инициализирует глобальную структуру туториала.
///              Безопасно вызывать повторно: если структура уже есть,
///              ничего не перезаписывает (прогресс сохраняется).
function scr_tutorial_init() {
    if (variable_global_exists("tutorial")) return;

    global.tutorial = {
        // --- Прогресс ---
        step: 0,                 // 0 = не начат, 1..4 = активный шаг, 5 = всё пройдено
        active: false,           // показываем ли текущую подсказку
        completed: [false, false, false, false], // [0]=WASD, [1]=атака, [2]=подбор, [3]=инвентарь

        // --- Шаг 1: ходьба ---
        walk_distance: 0,        // накопленное расстояние (px)
        walk_target: 32 * 4,     // "немного тайлов": 4 тайла по 32 px = 128 px

        // --- Шаг 3: подбор ---
        prompt_target_x: -1,     // мировые координаты подсвечиваемого предмета
        prompt_target_y: -1,
        prompt_item_id: -1,      // id экземпляра obj_item (или -1)
        first_item_picked: false,

        // --- Визуал подсказки ---
        popup_text: "",          // текущий текст подсказки
        popup_icon: -1,          // 0=WASD, 1=мышь, 2=подбор, 3=клавиша I
        popup_alpha: 0,          // 0..1, плавное появление

        // --- Блокировки ввода до соответствующего шага ---
        lock_attack: true,       // атака недоступна до шага 2
        lock_pickup: true        // подбор недоступен до шага 3
    };
}