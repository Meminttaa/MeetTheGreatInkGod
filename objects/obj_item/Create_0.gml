item_sprite = spr_apple;
item_name = "";
item_description = "";
effect_text = "";
stats = { hp: 0, damage: 0, speed: 0 };
price = 0;
edible = false;
quantity = 1;
stack_key = "";

image_xscale = 0.75;
image_yscale = 0.75;

if (!variable_global_exists("item_db")) {
    scr_item_database_init();
}

if (sprite_index != -1) {
    scr_item_init(id, sprite_index);
}

hovered = false;

// --- Плавное выпадение предмета ---
drop_vx = 0;
drop_vy = 0;
drop_z = 0;          // высота над землёй (для визуального подлёта/падения)
drop_vz = 0;         // вертикальная скорость
drop_gravity = 0.065;
drop_friction = 0.89;
drop_landed = false;

// Задаём начальный разлёт
var _ang = random(360);
var _other = instance_nearest(x, y, obj_item);

// Если рядом уже есть предмет (например, выпал второй из монстра),
// разлетаемся в противоположную от него сторону
if (_other != noone && point_distance(x, y, _other.x, _other.y) < 10) {
    _ang = point_direction(_other.x, _other.y, x, y) + random_range(120, 240);
}

_ang = _ang mod 360;
var _spd = random_range(2.5, 3.8);

drop_vx = lengthdir_x(_spd, _ang);
drop_vy = lengthdir_y(_spd, _ang);

// Начальная высота и падение вниз
drop_z = random_range(10, 15);
drop_vz = 0;

is_dimmed = false;
is_highlighted = false;
label_visible = false;
label_offset_y = 14;