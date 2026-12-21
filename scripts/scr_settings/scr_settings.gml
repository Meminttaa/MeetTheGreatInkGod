/// @function scr_settings_init()
/// @description Инициализирует глобальную структуру настроек (идемпотентно).
function scr_settings_init() {
    if (variable_global_exists("settings")) return;

    global.settings = {
        show_minimap:   true,
        master_volume:  1.0,
        sfx_volume:     1.0,
        music_volume:   1.0,
        mute_all:       false
    };
}

/// @function scr_settings_apply_audio()
/// @description Применяет громкость к аудиосистеме (для уже играющих звуков).
///              Вызывать после изменения настроек.
function scr_settings_apply_audio() {
    scr_settings_init();
    var _s = global.settings;

    // Общая громкость для всех звуков (в т.ч. уже играющих)
    var _master = _s.mute_all ? 0 : _s.master_volume;
    audio_master_gain(_master);

    // Если понадобится разделение SFX/Music через группы — можно добавить здесь
}

/// @function scr_play_sfx(sound, volume, pitch)
/// @description Проигрывает звуковой эффект с учётом настроек громкости/mute.
/// @param {asset} _snd — ресурс звука
/// @param {Real} _vol — локальная громкость (0..1), по умолчанию 1
/// @param {Real} _pitch — тон (по умолчанию 1)
function scr_play_sfx(_snd, _vol = 1, _pitch = 1) {
    scr_settings_init();
    var _s = global.settings;

    if (_s.mute_all) return;
    if (!audio_exists(_snd)) return;

    var _gain = clamp(_vol * _s.master_volume * _s.sfx_volume, 0, 1);
    if (_gain <= 0.001) return;

    var _inst = audio_play_sound(_snd, 10, false);
    audio_sound_pitch(_inst, _pitch);
    audio_sound_gain(_inst, _gain, 0);
    return _inst;
}

/// @function scr_play_music(sound, volume, loop)
/// @description Проигрывает музыку с учётом настроек (отдельный канал громкости).
/// @param {asset} _snd — ресурс музыки
/// @param {Real} _vol — локальная громкость (0..1)
/// @param {Bool} _loop — зациклить (по умолчанию true)
function scr_play_music(_snd, _vol = 1, _loop = true) {
    scr_settings_init();
    var _s = global.settings;

    if (!audio_exists(_snd)) return -1;

    var _gain = _s.mute_all ? 0 : clamp(_vol * _s.master_volume * _s.music_volume, 0, 1);

    var _inst = audio_play_sound(_snd, 5, _loop);
    audio_sound_gain(_inst, _gain, 0);
    return _inst;
}

/// @function scr_settings_change(index, delta)
/// @description Изменяет значение настройки по индексу на delta (обычно ±1).
/// @param {int} _idx — индекс строки настроек
/// @param {int} _delta — направление (-1 / +1)
function scr_settings_change(_idx, _delta) {
    scr_settings_init();
    var _s = global.settings;

    if (_idx == 0) {
        _s.master_volume = clamp(_s.master_volume + _delta * 0.05, 0, 1);
        scr_settings_apply_audio();
    }
    else if (_idx == 1) {
        _s.sfx_volume = clamp(_s.sfx_volume + _delta * 0.05, 0, 1);
        scr_settings_apply_audio();
    }
    else if (_idx == 2) {
        _s.music_volume = clamp(_s.music_volume + _delta * 0.05, 0, 1);
        scr_settings_apply_audio();
    }
    else if (_idx == 3) {
        _s.mute_all = !_s.mute_all;
        scr_settings_apply_audio();
    }
    else if (_idx == 4) {
        _s.show_minimap = !_s.show_minimap;
    }
}

/// @function scr_settings_set_slider(index, value)
/// @description Устанавливает значение ползунка (0..1) по индексу (0..2).
function scr_settings_set_slider(_idx, _val) {
    scr_settings_init();
    var _s = global.settings;
    _val = clamp(_val, 0, 1);
    if (_idx == 0) _s.master_volume = _val;
    else if (_idx == 1) _s.sfx_volume = _val;
    else if (_idx == 2) _s.music_volume = _val;
    scr_settings_apply_audio();
}