/// @function scr_dialogue_init()
/// @description Инициализация глобальной структуры диалогов/пузырей.
function scr_dialogue_init() {
    if (!variable_global_exists("dialogue")) {
        global.dialogue = {
            // активная последовательность (у NPC)
            active_npc: noone,
            active: false,
            lines: [],
            index: 0,
            // пузырь над NPC (одна реплика)
            bubble_text: "",
            bubble_timer: 0,
            bubble_npc: noone,
            bubble_duration: 180,
            bubble_alpha: 0
        };
    }
}

/// @function scr_dialogue_say(npc_id, text, duration)
/// @description Показать пузырь с текстом над NPC (одна реплика, авто-исчезновение).
function scr_dialogue_say(_npc_id, _text, _duration = 180) {
    scr_dialogue_init();
    if (!instance_exists(_npc_id)) return;
    global.dialogue.bubble_npc   = _npc_id;
    global.dialogue.bubble_text  = string(_text);
    global.dialogue.bubble_timer = _duration;
    global.dialogue.bubble_alpha = 0;
}

/// @function scr_dialogue_sequence_start(npc_id, lines)
/// @description Запустить последовательность реплик для NPC.
/// @param {id} _npc_id — экземпляр NPC
/// @param {Array} _lines — массив строк
function scr_dialogue_sequence_start(_npc_id, _lines) {
    scr_dialogue_init();
    if (!instance_exists(_npc_id)) return;
    if (!is_array(_lines) || array_length(_lines) <= 0) return;

    global.dialogue.active_npc = _npc_id;
    global.dialogue.active     = true;
    global.dialogue.lines      = _lines;
    global.dialogue.index      = 0;

    scr_dialogue_say(_npc_id, _lines[0], 600);
}

/// @function scr_dialogue_sequence_step()
/// @description Обработка нажатия E в активной последовательности.
///              E — следующая реплика; на последней — закрыть.
/// @returns {bool} — true, если диалог закрылся
function scr_dialogue_sequence_step() {
    scr_dialogue_init();
    if (!global.dialogue.active) return false;

    var _npc = global.dialogue.active_npc;
    if (!instance_exists(_npc)) {
        global.dialogue.active = false;
        global.dialogue.active_npc = noone;
        return true;
    }

    if (keyboard_check_pressed(ord("E"))) {
        global.dialogue.index++;
        if (global.dialogue.index >= array_length(global.dialogue.lines)) {
            global.dialogue.active = false;
            global.dialogue.active_npc = noone;
            global.dialogue.bubble_timer = 0;
            return true;
        } else {
            scr_dialogue_say(_npc, global.dialogue.lines[global.dialogue.index], 600);
        }
    }
    return false;
}

/// @function scr_dialogue_sequence_close()
/// @description Принудительно закрыть последовательность (например, игрок отошёл).
///              Пузырь доживает и затухает сам (bubble_timer не трогаем).
function scr_dialogue_sequence_close() {
    scr_dialogue_init();
    global.dialogue.active = false;
    global.dialogue.active_npc = noone;
    global.dialogue.lines = [];
    global.dialogue.index = 0;
}

/// @function scr_dialogue_bubble_step()
/// @description Тикает таймер пузыря, плавное появление/затухание (bubble_alpha).
function scr_dialogue_bubble_step() {
    scr_dialogue_init();
    var _d = global.dialogue;

    if (_d.bubble_timer > 0) {
        _d.bubble_timer--;
        _d.bubble_alpha = lerp(_d.bubble_alpha, 1, 0.15);
        if (_d.bubble_alpha > 0.99) _d.bubble_alpha = 1;

        if (_d.bubble_timer < 30) {
            _d.bubble_alpha = clamp(_d.bubble_timer / 30, 0, 1);
        }

        if (_d.bubble_timer <= 0) {
            _d.bubble_text  = "";
            _d.bubble_npc   = noone;
            _d.bubble_alpha = 0;
        }
    } else {
        _d.bubble_alpha = lerp(_d.bubble_alpha, 0, 0.2);
        if (_d.bubble_alpha < 0.01) _d.bubble_alpha = 0;
    }

    if (_d.bubble_npc != noone && !instance_exists(_d.bubble_npc)) {
        _d.bubble_text  = "";
        _d.bubble_npc   = noone;
        _d.bubble_timer = 0;
        _d.bubble_alpha = 0;
    }
    if (_d.active && _d.active_npc != noone && !instance_exists(_d.active_npc)) {
        scr_dialogue_sequence_close();
    }
}

/// @function scr_dialogue_bubble_draw()
/// @description Пузырь над NPC: хвостик в bbox_top, размер по тексту,
///              мелкий текст (масштаб 0.7, как описание в инвентаре), плавная альфа.
function scr_dialogue_bubble_draw() {
    scr_dialogue_init();
    var _d = global.dialogue;
    if (_d.bubble_npc == noone || _d.bubble_text == "" || _d.bubble_timer <= 0) return;
    if (!instance_exists(_d.bubble_npc)) return;

    var _n = _d.bubble_npc;
    var _a = clamp(_d.bubble_alpha, 0, 1);
    if (_a <= 0.01) return;

    draw_set_font(fnt_ithaca_small);
    var _sc = 0.7;

    var _wrap_w = 180;
    var _line_h = 10;
    var _pad_x  = 8;
    var _pad_y  = 6;

    var _single_w = string_width(_d.bubble_text) * _sc;
    var _tw, _th;
    if (_single_w < _wrap_w) {
        _tw = _single_w;
        _th = string_height(_d.bubble_text) * _sc;
    } else {
        _tw = _wrap_w;
        _th = string_height_ext(_d.bubble_text, _line_h, _wrap_w) * _sc;
    }

    var _bw = _tw + _pad_x * 2;
    var _bh = _th + _pad_y * 2;

    var _cx = _n.x;
    var _npc_top = _n.bbox_top;
    var _tail_h  = 8;
    var _bx = _cx - _bw * 0.5;
    var _by = _npc_top - _tail_h - _bh;

    // Фон
    draw_set_color(make_color_rgb(18, 16, 14));
    draw_set_alpha(0.92 * _a);
    draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, false);
    draw_set_alpha(_a);

    // Рамка
    draw_set_color(make_color_rgb(168, 115, 68));
    draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, true);

    // Хвостик
    var _tail_base_y = _by + _bh;
    var _tail_tip_y  = _npc_top;

    draw_set_color(make_color_rgb(18, 16, 14));
    draw_set_alpha(0.92 * _a);
    draw_triangle(_cx - 5, _tail_base_y, _cx + 5, _tail_base_y, _cx, _tail_tip_y, false);
    draw_set_alpha(_a);
    draw_set_color(make_color_rgb(168, 115, 68));
    draw_line(_cx - 5, _tail_base_y, _cx, _tail_tip_y);
    draw_line(_cx + 5, _tail_base_y, _cx, _tail_tip_y);

    // Текст (мелкий, масштаб 0.7)
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);

    draw_set_color(c_black);
    draw_set_alpha(_a * 0.8);
    draw_text_transformed(_bx + _pad_x + 1, _by + _pad_y + 1, _d.bubble_text, _sc, _sc, 0);

    draw_set_color(c_white);
    draw_set_alpha(_a);
    draw_text_transformed(_bx + _pad_x, _by + _pad_y, _d.bubble_text, _sc, _sc, 0);

    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    draw_set_alpha(1);
}

/// @function scr_dialogue_random_idle(npc_id)
/// @description Случайная короткая фраза в покое (вызывать в Step NPC с кулдауном).
function scr_dialogue_random_idle(_npc_id) {
    if (!instance_exists(_npc_id)) return;
    var _n = _npc_id;
    var _phrases = [];
    if (variable_instance_exists(_n, "npc_data") && is_struct(_n.npc_data)) {
        var _folder = _n.npc_data.folder;
        if (_folder == "Folk") {
            _phrases = ["Доброго дня...", "Слышал, в тумане опять демоны...", "Ох, дела..."];
        } else if (_folder == "Follower") {
            _phrases = ["Жду приказа.", "Готов к бою.", "Куда пойдём?"];
        } else {
            _phrases = ["Хм...", "Что-то не так?", "Осторожнее тут."];
        }
    }
    if (array_length(_phrases) > 0) {
        var _t = _phrases[irandom(array_length(_phrases) - 1)];
        scr_dialogue_say(_npc_id, _t, 120);
    }
}

/// @function scr_dialogue_random_chase(npc_id)
/// @description Случайная фраза при погоне (демон/вор рядом).
function scr_dialogue_random_chase(_npc_id) {
    if (!instance_exists(_npc_id)) return;
    var _phrases = ["Помогите!", "Демоны!", "Бежим!", "Спасите!"];
    scr_dialogue_say(_npc_id, _phrases[irandom(array_length(_phrases) - 1)], 120);
}