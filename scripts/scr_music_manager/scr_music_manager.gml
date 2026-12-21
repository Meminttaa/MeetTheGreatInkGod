/// @function scr_music_init()
function scr_music_init() {
    // Защита от повторной инициализации и потери ID играющих треков
    if (variable_global_exists("music")) return;

    // На всякий случай глушим все музыкальные ресурсы при старте
    audio_stop_sound(MainMenu);
    audio_stop_sound(BackGroundMusic_Chulky);
    audio_stop_sound(BackGroundMusic_CinderAndAshes);
    audio_stop_sound(FightBackSound_KnightDuty);

    global.music = {
        menu_track: MainMenu,
        bg_tracks: [
            BackGroundMusic_Chulky,
            BackGroundMusic_CinderAndAshes
        ],
        fight_track: FightBackSound_KnightDuty,

        menu_inst: -1,
        bg_idx: 0,
        bg_inst: -1,
        fight_inst: -1,

        menu_vol: 0.0,
        bg_vol: 0.0,
        fight_vol: 0.0,

        menu_gain_mult: 0.85,
        bg_gain_mult: 1.0,
        fight_gain_mult: 0.9,

        in_combat: false,
        combat_hold: 0
    };
}

/// @function scr_music_is_combat()
function scr_music_is_combat() {
    var _combat = false;

    if (instance_exists(obj_demon)) {
        with (obj_demon) {
            if (!is_dying && hp > 0) {
                if (variable_instance_exists(id, "is_aggro") && is_aggro) _combat = true;
                if (variable_instance_exists(id, "aggro") && aggro) _combat = true;
                if (variable_instance_exists(id, "is_alerted") && is_alerted) _combat = true;
                if (variable_instance_exists(id, "alerted") && alerted) _combat = true;
                if (variable_instance_exists(id, "chasing") && chasing) _combat = true;
                if (variable_instance_exists(id, "is_chasing") && is_chasing) _combat = true;
                if (variable_instance_exists(id, "can_see_player") && can_see_player) _combat = true;

                if (variable_instance_exists(id, "target") && target != noone && target != undefined) {
                    _combat = true;
                }
                if (variable_instance_exists(id, "state") && state >= 1) {
                    _combat = true;
                }
            }
        }
    }
    return _combat;
}

/// @function scr_music_step()
function scr_music_step() {
    if (!variable_global_exists("music")) scr_music_init();
    var _m = global.music;

    // Настройки громкости
    var _mute     = variable_global_exists("settings") ? global.settings.mute_all : false;
    var _music_v  = variable_global_exists("settings") ? global.settings.music_volume : 1.0;
    var _base_vol = _mute ? 0 : clamp(_music_v, 0, 1);

    // Определяем комнату
    var _in_menu  = (room == rm_main_menu);
    var _in_intro = (room == rm_intro);
    var _in_game  = (!_in_menu && !_in_intro);

    // Боевая музыка только в игре
    if (_in_game) {
        var _now_combat = scr_music_is_combat();
        if (_now_combat) {
            _m.combat_hold = 90;
        } else if (_m.combat_hold > 0) {
            _m.combat_hold--;
        }
        _m.in_combat = _now_combat || (_m.combat_hold > 0);
    } else {
        _m.in_combat = false;
        _m.combat_hold = 0;
    }

    var _target_menu  = _in_menu ? 1.0 : 0.0;
    var _target_bg    = (_in_game && !_m.in_combat) ? 1.0 : 0.0;
    var _target_fight = (_in_game && _m.in_combat)  ? 1.0 : 0.0;

    // ========================================================================
    // 1. МУЗЫКА МЕНЮ
    // ========================================================================
    if (_m.menu_inst != -1 && !audio_is_playing(_m.menu_inst)) {
        _m.menu_inst = -1;
    }

    // Страховка: если ID потерян, но MainMenu всё ещё где-то играет при выходе из меню — глушим
    if (_target_menu == 0 && _m.menu_inst == -1 && audio_is_playing(MainMenu)) {
        audio_stop_sound(MainMenu);
    }

    if (_target_menu > 0) {
        if (_m.menu_inst == -1 && _m.menu_track != -1) {
            _m.menu_inst = audio_play_sound(_m.menu_track, 10, true);
            audio_sound_gain(_m.menu_inst, 0, 0);
            _m.menu_vol = 0;
        }
        _m.menu_vol = lerp(_m.menu_vol, 1.0, 0.10);
        audio_sound_gain(_m.menu_inst, _m.menu_vol * _base_vol * _m.menu_gain_mult, 0);
    } else {
        if (_m.menu_inst != -1) {
            _m.menu_vol = lerp(_m.menu_vol, 0.0, 0.18);
            audio_sound_gain(_m.menu_inst, _m.menu_vol * _base_vol * _m.menu_gain_mult, 0);
            if (_m.menu_vol <= 0.01) {
                audio_stop_sound(_m.menu_inst);
                _m.menu_inst = -1;
                _m.menu_vol = 0;
            }
        }
    }

    // ========================================================================
    // 2. БОЕВАЯ МУЗЫКА
    // ========================================================================
    if (_m.fight_inst != -1 && !audio_is_playing(_m.fight_inst)) {
        _m.fight_inst = -1;
    }

    if (_target_fight == 0 && _m.fight_inst == -1 && audio_is_playing(FightBackSound_KnightDuty)) {
        audio_stop_sound(FightBackSound_KnightDuty);
    }

    if (_target_fight > 0) {
        if (_m.fight_inst == -1 && _m.fight_track != -1) {
            _m.fight_inst = audio_play_sound(_m.fight_track, 8, true);
            audio_sound_gain(_m.fight_inst, 0, 0);
            _m.fight_vol = 0;
        }
        _m.fight_vol = lerp(_m.fight_vol, 1.0, 0.10);
        audio_sound_gain(_m.fight_inst, _m.fight_vol * _base_vol * _m.fight_gain_mult, 0);
    } else {
        if (_m.fight_inst != -1) {
            _m.fight_vol = lerp(_m.fight_vol, 0.0, 0.14);
            audio_sound_gain(_m.fight_inst, _m.fight_vol * _base_vol * _m.fight_gain_mult, 0);
            if (_m.fight_vol <= 0.01) {
                audio_stop_sound(_m.fight_inst);
                _m.fight_inst = -1;
                _m.fight_vol = 0;
            }
        }
    }

    // ========================================================================
    // 3. ФОНОВАЯ МУЗЫКА (чередование треков)
    // ========================================================================
    var _bg_count = array_length(_m.bg_tracks);

    // Если трек закончился сам — переключаем индекс на следующий
    if (_m.bg_inst != -1 && !audio_is_playing(_m.bg_inst)) {
        _m.bg_inst = -1;
        if (_bg_count > 1) {
            _m.bg_idx = (_m.bg_idx + 1) mod _bg_count;
        }
    }

    // Страховка от застрявших фоновых треков вне игры
    if (_target_bg == 0 && _m.bg_inst == -1) {
        if (audio_is_playing(BackGroundMusic_Chulky)) audio_stop_sound(BackGroundMusic_Chulky);
        if (audio_is_playing(BackGroundMusic_CinderAndAshes)) audio_stop_sound(BackGroundMusic_CinderAndAshes);
    }

    if (_target_bg > 0) {
        if (_m.bg_inst == -1 && _bg_count > 0) {
            var _bg_snd = _m.bg_tracks[_m.bg_idx];
            if (_bg_snd != -1) {
                _m.bg_inst = audio_play_sound(_bg_snd, 4, false);
                audio_sound_gain(_m.bg_inst, 0, 0);
                _m.bg_vol = 0;
            }
        }
        if (_m.bg_inst != -1 && audio_is_playing(_m.bg_inst)) {
            _m.bg_vol = lerp(_m.bg_vol, 1.0, 0.08);
            audio_sound_gain(_m.bg_inst, _m.bg_vol * _base_vol * _m.bg_gain_mult, 0);
        }
    } else {
        if (_m.bg_inst != -1) {
            _m.bg_vol = lerp(_m.bg_vol, 0.0, 0.14);
            audio_sound_gain(_m.bg_inst, _m.bg_vol * _base_vol * _m.bg_gain_mult, 0);
            if (_m.bg_vol <= 0.01) {
                audio_stop_sound(_m.bg_inst);
                _m.bg_inst = -1;
                _m.bg_vol = 0;
            }
        }
    }
}