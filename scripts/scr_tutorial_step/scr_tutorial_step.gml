/// @function scr_tutorial_step(gawain_id)
/// @description Продвигает туториал. Вызывается в конце Step obj_gawain.
///              Шаги:
///                1 — WASD (накопить walk_target px)
///                2 — атака (нажатие ЛКМ/ПКМ, когда lock_attack снят)
///                3 — подбор (навести мышь на приземлённый obj_item + нажать)
///                4 — инвентарь (открыть по I)
/// @param {id} gawain_id — id экземпляра obj_gawain
function scr_tutorial_step(_gawain_id) {
    if (!variable_global_exists("tutorial")) return;
    var _t = global.tutorial;

    if (!_t.active || _t.step <= 0 || _t.step >= 5) return;

    // Если игрок мёртв — не продвигаем шаги, но и не сбрасываем прогресс
    if (_gawain_id.is_dead) return;

    // Плавное появление подсказки (общее для всех шагов)
    _t.popup_alpha = lerp(_t.popup_alpha, 1, 0.14);
    if (_t.popup_alpha > 0.99) _t.popup_alpha = 1;

    switch (_t.step) {

        // ====================================================================
        // ШАГ 1: WASD — накопить пройденное расстояние
        // ====================================================================
        case 1: {
            // Считаем реальную скорость (vx/vy уже с lerp и нормализацией диагонали)
            _t.walk_distance += point_distance(0, 0, _gawain_id.vx, _gawain_id.vy);

            if (_t.walk_distance >= _t.walk_target) {
                _t.completed[0] = true;
                _t.step = 2;
                _t.popup_alpha = 0;
                _t.popup_text = "ЛКМ — ударить";
                _t.popup_icon = 1;          // мышь
                _t.lock_attack = false;     // снимаем блокировку атаки
                _t.lock_pickup = true;      // подбор всё ещё заблокирован
                // Подсказку покажем в Draw GUI, когда alpha дорастёт
                scr_tutorial_play_popup_sound();
            }
            break;
        }

        // ====================================================================
        // ШАГ 2: атака — ждём нажатие кнопки атаки
        // Засчитывается и ЛКМ, и ПКМ (в проекте атака на ЛКМ,
        // но в тексте подсказки — ПКМ; поддерживаем оба варианта).
        // ====================================================================
        case 2: {
            break;
        }

        // ====================================================================
        // ШАГ 3: подбор — рядом должен быть приземлённый obj_item,
        //        мышь над ним, нажата кнопка подбора.
        // ====================================================================
        case 3: {
            // Ищем ближайший приземлённый предмет в радиусе 96 px
            var _it = noone;
            var _best_dist = 96;

            with (obj_item) {
                if (drop_landed) {
                    var _d = point_distance(x, y, _gawain_id.x, _gawain_id.y);
                    if (_d <= _best_dist) {
                        _best_dist = _d;
                        _it = id;
                    }
                }
            }

            if (_it != noone) {
                // Запоминаем цель для Draw GUI (пульсирующая рамка)
                _t.prompt_target_x = _it.x;
                _t.prompt_target_y = _it.y;
                _t.prompt_item_id  = _it;

                // Проверяем: мышь над предметом и нажата кнопка подбора
                var _mx = device_mouse_x_to_gui(0);
                var _my = device_mouse_y_to_gui(0);
                var _over = position_meeting(_mx, _my, _it);

                var _pressed = mouse_check_button_pressed(mb_left)
                            || mouse_check_button_pressed(mb_right);

                if (_over && _pressed && !_gawain_id.inventory_open) {
                    _t.completed[2] = true;
                    _t.first_item_picked = true;
                    _t.step = 4;
                    _t.popup_alpha = 0;
                    _t.popup_text = "Нажми I — открой инвентарь";
                    _t.popup_icon = 3;      // клавиша I
                    _t.prompt_target_x = -1;
                    _t.prompt_target_y = -1;
                    _t.prompt_item_id  = -1;
                    scr_tutorial_play_popup_sound();
                }
            } else {
                // Предмета рядом нет — сбрасываем цель, но шаг не меняем
                _t.prompt_target_x = -1;
                _t.prompt_target_y = -1;
                _t.prompt_item_id  = -1;
            }
            break;
        }

        // ====================================================================
        // ШАГ 4: инвентарь — ждём открытие по I
        // ====================================================================
        case 4: {
            break;
        }
    }
}