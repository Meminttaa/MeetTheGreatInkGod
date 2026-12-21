scr_music_step();
// ============================================================================
// obj_intro :: Step
// ============================================================================
if (skip_cooldown < 10) skip_cooldown++;

// Плавное появление текущей строки
fade_in = lerp(fade_in, 1, 0.1);
if (fade_in > 0.99) fade_in = 1;

// --- Подсказка внизу: исчезает через hint_timer кадров ---
if (hint_timer > 0) {
    hint_timer--;
    hint_alpha = clamp(hint_timer / 30, 0, 1);
} else {
    hint_alpha = 0;
}

// --- Финальный переход (растворение → вспышка) ---
if (outro_phase == 1) {
    // Растворение текста
    outro_timer++;
    outro_dissolve = clamp(outro_timer / 30, 0, 1); // 0.5 сек
    if (outro_timer >= 30) {
        outro_phase = 2;
        outro_timer = 0;
    }
    exit;
}
else if (outro_phase == 2) {
    // Белая вспышка: разгорается и гаснет
    outro_timer++;
    if (outro_timer <= 20) {
        flash_alpha = clamp(outro_timer / 20, 0, 1); // 0.33 сек
    } else if (outro_timer <= 50) {
        flash_alpha = 1 - clamp((outro_timer - 20) / 30, 0, 1); // 0.5 сек затухания
    } else {
        flash_alpha = 0;
        // Переход в игру
        global.player_name = "";
        if (variable_global_exists("tutorial"))     global.tutorial     = undefined;
        if (variable_global_exists("buffs"))        global.buffs        = [];
        if (variable_global_exists("death_screen")) global.death_screen.active = false;

        room_goto(rm_sea_of_mistakes);
        exit;
    }
    exit;
}

// --- Печатная машинка ---
var _line = texts[current];
var _line_len = string_length(_line);

if (!line_done) {
    if (skip_cooldown >= 10 && keyboard_check(vk_space)) {
        chars_shown = _line_len;
        line_done = true;
    } else {
        char_timer++;
        if (char_timer >= char_speed) {
            char_timer = 0;
            chars_shown++;
            if (chars_shown >= _line_len) {
                chars_shown = _line_len;
                line_done = true;
            }
        }
    }
}

// --- Скип по удержанию Пробела 2 секунды ---
if (!done) {
    if (keyboard_check(vk_space)) {
        skip_hold++;
        if (skip_hold >= skip_required) {
            // Запускаем финальный переход (растворение + вспышка)
            done = true;
            outro_phase = 1;
            outro_timer = 0;
            outro_dissolve = 0;
        }
    } else {
        skip_hold = 0; // отпустил — сброс
    }
}

// --- Переход к следующей строке по ЛКМ ---
if (!done && skip_cooldown >= 10 && mouse_check_button_pressed(mb_left)) {
    if (!line_done) {
        chars_shown = _line_len;
        line_done = true;
    } else {
        current++;
        if (current >= array_length(texts)) {
            // Конец интро — запускаем финальный переход
            done = true;
            outro_phase = 1;
            outro_timer = 0;
            outro_dissolve = 0;
        } else {
            chars_shown = 0;
            char_timer = 0;
            line_done = false;
            fade_in = 0;
            hint_timer = 180;
            hint_alpha = 1;
        }
    }
}