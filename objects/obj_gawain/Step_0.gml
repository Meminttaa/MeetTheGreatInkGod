scr_player_name_init();

if (!variable_global_exists("tutorial")) scr_tutorial_init();

if (string_length(global.player_name) == 0) {
    if (!variable_global_exists("name_input") || !global.name_input.active) {
        scr_name_input_open();
    }

    var _name_confirmed = scr_name_input_step();

    if (_name_confirmed) {
        if (global.tutorial.step == 0) {
            global.tutorial.step          = 1;
            global.tutorial.active        = true;
            global.tutorial.walk_distance = 0;
            global.tutorial.popup_alpha   = 0;
            global.tutorial.popup_text    = "W A S D — ходьба";
            global.tutorial.popup_icon    = 0;
            global.tutorial.lock_attack   = true;
            global.tutorial.lock_pickup   = true;
        }
    } else {
        vx = 0;
        vy = 0;
        is_attacking = false;
        sprite_index = spr_gawain_idle;
        image_speed = 1;
        image_xscale = facing;
        exit;
    }
}
// --- Автоинициализация (страховка, если Create неполный) --------------------
if (!variable_instance_exists(id, "ground_info_t")) ground_info_t = 0;
if (!variable_instance_exists(id, "ground_info_data")) ground_info_data = undefined;
if (!variable_instance_exists(id, "ground_info_source")) ground_info_source = noone;

if (!variable_instance_exists(id, "dev_panel_open")) {
    dev_panel_open = false;
    dev_unlocked = false;
    debug_god = false;
    debug_ui_hovered = false;
    debug_spawn_hp = 30;
}

if (!variable_instance_exists(id, "cam_zoom_cur")) {
    cam_zoom_cur = 1.0;
    cam_zoom_target = 1.0;
    cam_zoom_out_mult = 1.35;
    var _cam0 = view_camera[0];
    if (view_enabled && _cam0 != -1) {
        cam_base_w = camera_get_view_width(_cam0);
        cam_base_h = camera_get_view_height(_cam0);
    } else {
        cam_base_w = display_get_gui_width();
        cam_base_h = display_get_gui_height();
    }
}

if (!variable_instance_exists(id, "vx")) { vx = 0; vy = 0; }
if (!variable_instance_exists(id, "attack_cooldown")) attack_cooldown = 0;
if (!variable_instance_exists(id, "inventory_open")) inventory_open = false;

if (attack_cooldown > 0) attack_cooldown--;

// --- Dev Mode (секретная панель) --------------------------------------------
scr_debug_step();

// ============================================================================
// СМЕРТЬ
// =========================================================================
if (is_dead) {
    vx = 0;
    vy = 0;

    // Анимация defeat проигрывается один раз и останавливается на последнем кадре
    if (sprite_index != spr_gawain_defeat) {
        sprite_index = spr_gawain_defeat;
        image_index = 0;
        image_speed = 1;
    }

    if (image_index >= sprite_get_number(sprite_index) - 1) {
        image_speed = 0;
        image_index = sprite_get_number(sprite_index) - 1;

        // Открываем экран смерти ровно один раз
        if (!death_screen_shown) {
            death_screen_shown = true;
            scr_death_screen_open();
        }
    }

    // Обработка выбора на экране смерти (с проверкой существования global)
    if (variable_global_exists("death_screen") && global.death_screen.active) {
        var _choice = scr_death_screen_step();

        if (_choice == 1) {
            // --- ВОЗРОЖДЕНИЕ ---
            scr_death_screen_close();

            is_dead = false;
            death_screen_shown = false;

            // Возврат на точку спавна
            x = spawn_x;
            y = spawn_y;
            vx = 0;
            vy = 0;

            // Полное HP
            hp = max_hp;

            // Состояние «мерцающего появления»
            is_respawning = true;
            respawn_timer = 0;
            image_alpha = 0;

            sprite_index = spr_gawain_idle;
            image_index = 0;
            image_speed = 1;
            facing = 1;

            // Туториал не перезапускаем — global.tutorial уже хранит прогресс
            exit;
        }
        else if (_choice == 2) {
            // --- ЗАГЛУШКА ГЛАВНОГО МЕНЮ ---
            scr_death_screen_close();
            death_screen_shown = false;

            // TODO: заменить на room_goto(rm_main_menu), когда меню будет готово
            game_end();
            exit;
        }
    }

    exit;
}
// ============================================================================
// МЕРЦАЮЩЕЕ ПОЯВЛЕНИЕ ПОСЛЕ ВОЗРОЖДЕНИЯ
// ============================================================================
if (is_respawning) {
    vx = 0;
    vy = 0;

    // Длительность появления: 90 кадров (~1.5 сек при 60 FPS)
    var _respawn_duration = 90;
    respawn_timer++;

    // Прогресс 0..1
    var _t = clamp(respawn_timer / _respawn_duration, 0, 1);

    // Мерцание: альфа растёт в целом, но пульсирует
    // Базовая альфа = _t, модуляция = sin с частотой ~12 циклов/сек
    var _flicker = 0.5 + 0.5 * sin(respawn_timer * 0.9);
    image_alpha = _t * (0.4 + 0.6 * _flicker);

    // Спрайт idle, чтобы герой стоял на месте
    sprite_index = spr_gawain_idle;
    image_speed = 1;
    image_xscale = facing;

    // Неуязвимость на время появления + короткий хвост после
    invincibility_timer = max(invincibility_timer, 30);

    // Завершение появления
    if (respawn_timer >= _respawn_duration) {
        is_respawning = false;
        respawn_timer = 0;
        image_alpha = 1;
        invincibility_timer = 60; // 1 сек неуязвимости после полного проявления
    }

    exit;
}

// ============================================================================
// ПОЛУЧЕНИЕ УРОНА
// ============================================================================
if (is_hurt) {
    vx = 0;
    vy = 0;
    hurt_timer--;
    sprite_index = spr_gawain_hurt;
    image_speed = 1;
    image_xscale = facing;
    if (hurt_timer <= 0) is_hurt = false;
    exit;
}

// ============================================================================
// НЕУЯЗВИМОСТЬ (мигание)
// ============================================================================
if (invincibility_timer > 0) {
    invincibility_timer--;
    image_alpha = (invincibility_timer mod 10 < 5) ? 0.5 : 1;
} else {
    image_alpha = 1;
}

// ============================================================================
// ПРОВЕРКА HP
// ============================================================================
if (hp <= 0 && !is_dead) {
    is_dead = true;
    is_attacking = false;
    vx = 0;
    vy = 0;
    sprite_index = spr_gawain_defeat;
    image_index = 0;
    image_speed = 1;
    exit;
}

// ============================================================================
// АТАКА (ЛКМ)
// Блокируется: открытым инвентарём, наведением на UI/предмет, кулдауном,
// а также туториалом (global.tutorial.lock_attack).
// ============================================================================
// Страховка: если is_attacking, но спрайт уже не атакующий — сбросить
if (is_attacking && sprite_index != attack_sprites[0] && sprite_index != attack_sprites[1] && sprite_index != attack_sprites[2]) {
    is_attacking = false;
}
var _can_attack = !inventory_open
              && !debug_ui_hovered
              && !scr_any_ground_item_hovered()
              && !is_attacking
              && attack_cooldown <= 0
              && !global.tutorial.lock_attack;

if (_can_attack && mouse_check_button_pressed(mb_left)) {
    is_attacking = true;
    attack_cooldown = 12;

    var _atk = irandom(array_length(attack_sprites) - 1);
    sprite_index = attack_sprites[_atk];
    image_index = 0;
    image_speed = 0.65;
    image_xscale = facing;
    ds_list_clear(hit_by_attack);

    audio_play_sound(sfx_hit[_atk], 1, false);

    // Туториал: шаг 2 засчитывается по факту нажатия атаки
    scr_tutorial_notify_attack();
}

if (is_attacking) {
    // Во время замаха мягко гасим скорость
    vx = lerp(vx, 0, 0.25);
    vy = lerp(vy, 0, 0.25);
    if (abs(vx) < 0.03) vx = 0;
    if (abs(vy) < 0.03) vy = 0;

    // Активные кадры удара
    if (image_index >= 2 && image_index <= 4) {
        var _x1 = x;
        var _y1 = y - 16;
        var _x2 = x + (30 * facing);
        var _y2 = y + 16;

        var _hit_list = ds_list_create();
        collision_rectangle_list(_x1, _y1, _x2, _y2, all, false, true, _hit_list, false);

        for (var i = 0; i < ds_list_size(_hit_list); i++) {
            var _target = _hit_list[| i];
            if (_target == id) continue;

            if (_target.object_index == obj_demon
             || _target.object_index == obj_barrel
             || _target.object_index == obj_box) {
                if (ds_list_find_index(hit_by_attack, _target) == -1) {
                    ds_list_add(hit_by_attack, _target);
                    _target.hp -= damage;
                    if (_target.object_index == obj_demon) _target.hp_bar_timer = 60;
                    scr_spawn_damage_number(
                        _target.x,
                        _target.y - ((_target.object_index == obj_demon) ? 20 : 16),
                        damage,
                        false
                    );
                }
            }
        }
        ds_list_destroy(_hit_list);
    }

    // Завершение анимации
    if (image_index >= sprite_get_number(sprite_index) - 1) {
        is_attacking = false;
        if (attack_cooldown < 5) attack_cooldown = 5;
    }
}
// ============================================================================
// ПЛАВНОЕ ДВИЖЕНИЕ (WASD)
// ============================================================================
else {
    var _hor = keyboard_check(ord("D")) - keyboard_check(ord("A"));
    var _ver = keyboard_check(ord("S")) - keyboard_check(ord("W"));

    if (inventory_open) {
        _hor = 0;
        _ver = 0;
    }

    if (_hor > 0) facing = 1;
    if (_hor < 0) facing = -1;

    // Нормализация диагонали
    if (_hor != 0 && _ver != 0) {
        _hor *= 0.70710678;
        _ver *= 0.70710678;
    }

    var _target_vx = _hor * move_speed;
    var _target_vy = _ver * move_speed;

    var _accel_k = 0.24;
    var _decel_k = 0.34;

    vx = lerp(vx, _target_vx, (_hor != 0) ? _accel_k : _decel_k);
    vy = lerp(vy, _target_vy, (_ver != 0) ? _accel_k : _decel_k);

    if (abs(vx) < 0.03 && _hor == 0) vx = 0;
    if (abs(vy) < 0.03 && _ver == 0) vy = 0;

    move_and_collide(vx, vy, collision_layers);

    var _is_moving = (abs(vx) > 0.06 || abs(vy) > 0.06);

    if (_is_moving) {
        sprite_index = spr_gawain_walk;
        image_xscale = facing;
        image_speed = 1;
    } else {
        sprite_index = spr_gawain_idle;
        image_xscale = facing;
        image_speed = 1;
    }
}

// ============================================================================
// ИНВЕНТАРЬ
// ============================================================================
if (keyboard_check_pressed(ord("I"))) {
    inventory_open = !inventory_open;
    if (!inventory_open) {
        drag_active = false;
        drag_index = -1;
        drag_item = undefined;
    } else {
        // Туториал: шаг 4 засчитывается при открытии инвентаря
        scr_tutorial_notify_inventory_opened();
    }
}

if (inventory_open && keyboard_check_pressed(vk_escape)) {
    inventory_open = false;
    drag_active = false;
    drag_index = -1;
    drag_item = undefined;
}

if (inventory_open) {
    var _inv_len = array_length(inventory);
    var _mx = device_mouse_x_to_gui(0);
    var _my = device_mouse_y_to_gui(0);
    var _hover_slot = scr_inv_slot_at_gui(_mx, _my);

    if (!drag_active && _hover_slot >= 0 && _hover_slot < _inv_len) {
        selected_slot = _hover_slot;
    }

    if (!drag_active && _inv_len > 0) {
        if (keyboard_check_pressed(vk_left))  selected_slot = max(0, selected_slot - 1);
        if (keyboard_check_pressed(vk_right)) selected_slot = min(_inv_len - 1, selected_slot + 1);
        if (keyboard_check_pressed(vk_up))    selected_slot = max(0, selected_slot - 5);
        if (keyboard_check_pressed(vk_down))  selected_slot = min(_inv_len - 1, selected_slot + 5);

        if (keyboard_check_pressed(ord("E"))) {
            scr_use_inventory_item(selected_slot);
        }

        if (keyboard_check_pressed(ord("R"))) {
            var _slot = inventory[selected_slot];
            scr_drop_item(_slot.sprite, _slot.quantity, x, y);
            array_delete(inventory, selected_slot, 1);
            selected_slot = max(0, selected_slot - 1);
        }
    }

    if (!drag_active && mouse_check_button_pressed(mb_left)) {
        if (_hover_slot >= 0 && _hover_slot < _inv_len) {
            drag_active = true;
            drag_index = _hover_slot;
            drag_item = inventory[drag_index];
            selected_slot = drag_index;
        }
    }

    if (drag_active && (!mouse_check_button(mb_left) || keyboard_check_pressed(vk_escape))) {
        if (drag_item != undefined && drag_index >= 0 && drag_index < array_length(inventory)) {
            var _target_slot = scr_inv_slot_at_gui(_mx, _my);
            var _in_panel = scr_inv_point_in_panel(_mx, _my);
            var _cancel = keyboard_check_pressed(vk_escape);

            if (!_cancel && _target_slot >= 0 && _target_slot < array_length(inventory) && _target_slot != drag_index) {
                var _target = inventory[_target_slot];

                if (_target.stack_key == drag_item.stack_key) {
                    _target.quantity += drag_item.quantity;
                    array_delete(inventory, drag_index, 1);
                    selected_slot = clamp(_target_slot, 0, max(0, array_length(inventory) - 1));
                } else {
                    inventory[drag_index] = _target;
                    inventory[_target_slot] = drag_item;
                    selected_slot = _target_slot;
                }
            } else if (!_cancel && !_in_panel) {
                scr_drop_item(drag_item.sprite, drag_item.quantity, x, y);
                array_delete(inventory, drag_index, 1);
                selected_slot = clamp(selected_slot, 0, max(0, array_length(inventory) - 1));
            }
        }

        drag_active = false;
        drag_index = -1;
        drag_item = undefined;
    }
}

// ============================================================================
// ЭФФЕКТЫ И ЦИФРЫ УРОНА
// ============================================================================
scr_ink_fx_update();
scr_damage_numbers_update();

// ============================================================================
// ПОДСКАЗКА ПРЕДМЕТА НА ЗЕМЛЕ (для Draw GUI)
// ============================================================================
var _hi = noone;
with (obj_item) {
    if (hovered && drop_landed) {
        _hi = id;
    }
}

if (_hi != noone) {
    // Обновляем данные только при смене наведённого предмета
    if (ground_info_source != _hi) {
        ground_info_source = _hi;
        ground_info_data = {
            name:     _hi.item_name,
            desc:     _hi.item_description,
            effect:   _hi.effect_text,
            stats:    {
                hp:     _hi.stats.hp,
                damage: _hi.stats.damage,
                speed:  _hi.stats.speed
            },
            price:    _hi.price,
            edible:   _hi.edible,
            quantity: _hi.quantity
        };
    }
} else {
    ground_info_source = noone;
}

if (!inventory_open && _hi != noone) {
    ground_info_t = lerp(ground_info_t, 1, 0.16);
} else {
    ground_info_t = lerp(ground_info_t, 0, 0.18);
    if (ground_info_t < 0.01) ground_info_t = 0;
}

// ============================================================================
// ТУТОРИАЛ (в самом конце: шаг видит уже обновлённые vx/vy, inventory_open и т.д.)
// ============================================================================
scr_tutorial_step(id);