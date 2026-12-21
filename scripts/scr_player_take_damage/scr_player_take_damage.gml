/// @function scr_player_take_damage(amount)
/// @description Наносит урон игроку. Вызывается из obj_demon (и других врагов).
/// @param {Real} amount - количество урона
function scr_player_take_damage(amount) {
    if (!instance_exists(obj_gawain)) return;
    if (obj_gawain.invincibility_timer > 0 || obj_gawain.is_dead) return;

    obj_gawain.hp -= amount;
    obj_gawain.is_hurt = true;
    obj_gawain.hurt_timer = 20;
    obj_gawain.invincibility_timer = 60;

    // звук получения урона
    audio_play_sound(obj_gawain.sfx_hurt, 1, false);

    // красная всплывающая цифра урона над игроком
    scr_spawn_damage_number(obj_gawain.x, obj_gawain.y - 22, amount, true);
}