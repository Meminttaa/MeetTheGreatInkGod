/// @description Нанести урон NPC
function scr_npc_take_damage(_inst, _dmg) {
    if (!instance_exists(_inst)) return;
    if (_inst.is_dead) return;
    if (variable_instance_exists(_inst, "invincible_t") && _inst.invincible_t > 0) return;
    if (variable_instance_exists(_inst, "invulnerable") && _inst.invulnerable) return;

    _inst.hp -= _dmg;
    _inst.invincible_t = 20;
    _inst.hp_bar_timer = 60;

    // Всплывающая цифра урона (если есть)
    if (asset_get_index("scr_spawn_damage_number") != -1) {
        script_execute(asset_get_index("scr_spawn_damage_number"),
            _inst.x, _inst.y - sprite_get_height(_inst.sprite_index) * 1.5 - 12, _dmg, false);
    }

    if (_inst.hp <= 0) {
        _inst.hp = 0;
        _inst.is_dead = true;
        _inst.state = NPC_STATE.DEAD;
        _inst.dead_timer = _inst.corpse_time;
        _inst.image_speed = 0;
        if (_inst.spr_dead != -1) _inst.sprite_index = _inst.spr_dead;
        _inst.is_hurt = false;
        _inst.hurt_timer = 0;
        return;
    }

    _inst.is_hurt = true;
    _inst.hurt_timer = 15;
    _inst.state = NPC_STATE.HURT;
    if (_inst.spr_hurt != -1) _inst.sprite_index = _inst.spr_hurt;
}