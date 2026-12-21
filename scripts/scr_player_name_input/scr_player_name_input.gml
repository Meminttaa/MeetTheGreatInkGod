/// @function scr_player_name_is_valid_char(ch)
/// @description Проверяет, допустим ли символ для имени.
///              Разрешены: буквы (A-Z, a-z, кириллица), дефис "-".
///              Цифры, пробелы, спецсимволы - запрещены.
/// @param {string} _ch - один символ (длина 1)
/// @returns {bool}
function scr_player_name_is_valid_char(_ch) {
    if (string_length(_ch) != 1) return false;

    var _code = ord(_ch);

    // A-Z
    if (_code >= 65 && _code <= 90) return true;
    // a-z
    if (_code >= 97 && _code <= 122) return true;
    // Кириллица А-Я (1040–1071) и а-я (1072–1103)
    if (_code >= 1040 && _code <= 1103) return true;
    // Дефис
    if (_code == 45) return true;

    return false;
}

/// @function scr_player_name_set(raw)
/// @description Устанавливает имя игрока с валидацией.
///              Отбрасывает недопустимые символы, обрезает до 2 символов.
///              Пустой результат не записывается (имя остаётся прежним).
/// @param {string} _raw - сырой ввод
/// @returns {bool} - true, если имя успешно установлено
function scr_player_name_set(_raw) {
    var _clean = "";
    var _len = string_length(_raw);

    for (var i = 1; i <= _len; i++) {
        var _ch = string_char_at(_raw, i);
        if (scr_player_name_is_valid_char(_ch)) {
            _clean += _ch;
            if (string_length(_clean) >= 20) break;
        }
    }

    if (string_length(_clean) == 0) return false;

    global.player_name = _clean;
    return true;
}

/// @function scr_player_name_get()
/// @description Возвращает имя игрока (или "Гавейн", если не задано).
/// @returns {string}
function scr_player_name_get() {
    if (!variable_global_exists("player_name")) return "Гавейн";
    if (string_length(global.player_name) == 0) return "Гавейн";
    return global.player_name;
}

/// @function scr_player_name_init()
/// @description Инициализирует глобальную переменную имени.
///              Вызывать один раз при старте игры (например, в Create первой комнаты).
function scr_player_name_init() {
    if (!variable_global_exists("player_name")) {
        global.player_name = "";
    }
}