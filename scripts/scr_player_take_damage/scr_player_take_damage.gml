/// @function scr_player_take_damage(amount)
/// @description Наносит урон игроку. Вызывается из obj_demon (и других врагов).
/// @param {Real} amount - количество урона
function scr_player_take_damage(amount) {
    if (!instance_exists(obj_gawain)) return;
    var _g = instance_find(obj_gawain, 0);
    if (!instance_exists(_g)) return;

    var _inv = variable_instance_exists(_g, "invincibility_timer") ? _g.invincibility_timer : 0;
    var _dead = variable_instance_exists(_g, "is_dead") ? _g.is_dead : false;
    if (_inv > 0 || _dead) return;

    _g.hp -= amount;
    _g.is_hurt = true;
    _g.hurt_timer = 20;
    _g.invincibility_timer = 60;

    // Звук получения урона (через scr_play_sfx для учёта громкости/выкл.)
    if (variable_instance_exists(_g, "sfx_hurt") && _g.sfx_hurt != -1) {
        scr_play_sfx(_g.sfx_hurt, 1, 1);
    }

    // Красная всплывающая цифра урона над игроком
    scr_spawn_damage_number(_g.x, _g.y - 22, amount, true);
}