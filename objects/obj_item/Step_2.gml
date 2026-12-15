// Считает только первый экземпляр obj_item
if (instance_number(obj_item) == 0 || id != instance_find(obj_item, 0)) {
    exit;
}

var _count = instance_number(obj_item);
var _items = array_create(_count);

for (var i = 0; i < _count; i++) {
    var _it = instance_find(obj_item, i);
    _items[i] = _it;

    _it.hovered = false;
    _it.is_dimmed = false;
    _it.is_highlighted = false;
    _it.label_visible = false;
    _it.label_offset_y = 14;

    // --- ОБНОВЛЕНИЕ ПАДЕНИЯ / ВЫПАДЕНИЯ ---
    if (!_it.drop_landed) {
        // Горизонтальный разлёт с затуханием
        _it.x += _it.drop_vx;
        _it.y += _it.drop_vy;
        _it.drop_vx *= _it.drop_friction;
        _it.drop_vy *= _it.drop_friction;

        // Падение вниз под гравитацией
        _it.drop_vz += _it.drop_gravity;
        _it.drop_z -= _it.drop_vz;

        if (_it.drop_z <= 0) {
            _it.drop_z = 0;

            if (_it.drop_vz > 1.1) {
                // Небольшой отскок при приземлении
                _it.drop_vz *= -0.35;
                _it.drop_vx *= 0.5;
                _it.drop_vy *= 0.5;
            } else {
                _it.drop_vz = 0;
                _it.drop_vx = 0;
                _it.drop_vy = 0;
                _it.drop_landed = true;
            }
        }

        _it.x = clamp(_it.x, 16, room_width - 16);
        _it.y = clamp(_it.y, 16, room_height - 16);
    }
}

// --- МЯГКОЕ РАСТАЛКИВАНИЕ ПРИЗЕМЛИВШИХСЯ ПРЕДМЕТОВ ---
var _min_dist = 34;

for (var i = 0; i < _count; i++) {
    for (var j = i + 1; j < _count; j++) {
        var _a = _items[i];
        var _b = _items[j];

        if (!_a.drop_landed || !_b.drop_landed) continue;

        var _dist = point_distance(_a.x, _a.y, _b.x, _b.y);

        var _overlap = !(_a.bbox_right + 4 <= _b.bbox_left ||
                         _a.bbox_left >= _b.bbox_right + 4 ||
                         _a.bbox_bottom + 4 <= _b.bbox_top ||
                         _a.bbox_top >= _b.bbox_bottom + 4);

        if (_overlap || _dist < _min_dist) {
            var _angle;
            if (_dist > 0.01) {
                _angle = point_direction(_b.x, _b.y, _a.x, _a.y);
            } else {
                _angle = ((_a.id * 47 + _b.id * 97) mod 360);
            }

            // Плавный сдвиг за несколько кадров, а не рывком
            var _push = (_min_dist - _dist) * 0.15;
            if (_push < 0.4) _push = 0.4;
            if (_push > 1.5) _push = 1.5;

            var _px = lengthdir_x(_push, _angle);
            var _py = lengthdir_y(_push, _angle);

            _a.x += _px;
            _a.y += _py;
            _b.x -= _px;
            _b.y -= _py;

            _a.x = clamp(_a.x, 16, room_width - 16);
            _a.y = clamp(_a.y, 16, room_height - 16);
            _b.x = clamp(_b.x, 16, room_width - 16);
            _b.y = clamp(_b.y, 16, room_height - 16);
        }
    }
}

// --- ВЫБОР ПРЕДМЕТА ПОД КУРСОРОМ МЫШИ (только приземлившиеся) ---
var _hovered = noone;
var _best_dist = 999999;

for (var i = 0; i < _count; i++) {
    var _it = _items[i];
    if (_it.drop_z > 1) continue;

    var _in_mouse = point_in_rectangle(
        mouse_x, mouse_y,
        _it.bbox_left - 3, _it.bbox_top - 3,
        _it.bbox_right + 3, _it.bbox_bottom + 3
    );

    if (_in_mouse) {
        var _cx = (_it.bbox_left + _it.bbox_right) * 0.5;
        var _cy = (_it.bbox_top + _it.bbox_bottom) * 0.5;
        var _dist = point_distance(mouse_x, mouse_y, _cx, _cy);

        if (_hovered == noone) {
            _hovered = _it;
            _best_dist = _dist;
        } else {
            var _cur_cx = (_hovered.bbox_left + _hovered.bbox_right) * 0.5;
            var _cur_cy = (_hovered.bbox_top + _hovered.bbox_bottom) * 0.5;
            var _cur_dist = point_distance(mouse_x, mouse_y, _cur_cx, _cur_cy);

            var _it_on_top = (_it.depth < _hovered.depth) ||
                             (_it.depth == _hovered.depth && _it.id > _hovered.id);

            if (_dist + 3 < _cur_dist || (abs(_dist - _cur_dist) <= 3 && _it_on_top)) {
                _hovered = _it;
                _best_dist = _dist;
            }
        }
    }
}

if (_hovered != noone) {
    _hovered.hovered = true;
    _hovered.is_highlighted = true;

    for (var i = 0; i < _count; i++) {
        var _it = _items[i];
        if (_it == _hovered) continue;

        var _overlap = !(_it.bbox_right <= _hovered.bbox_left ||
                         _it.bbox_left >= _hovered.bbox_right ||
                         _it.bbox_bottom <= _hovered.bbox_top ||
                         _it.bbox_top >= _hovered.bbox_bottom);

        if (_overlap) {
            _it.is_dimmed = true;
        }
    }
} else {
    for (var i = 0; i < _count; i++) {
        var _a = _items[i];
        var _under = false;

        for (var j = 0; j < _count; j++) {
            if (i == j) continue;
            var _b = _items[j];

            var _overlap = !(_a.bbox_right <= _b.bbox_left ||
                             _a.bbox_left >= _b.bbox_right ||
                             _a.bbox_bottom <= _b.bbox_top ||
                             _a.bbox_top >= _b.bbox_bottom);

            if (_overlap) {
                var _b_on_top = (_b.depth < _a.depth) ||
                                (_b.depth == _a.depth && _b.id > _a.id);
                if (_b_on_top) {
                    _under = true;
                    break;
                }
            }
        }

        if (_under) {
            _a.is_dimmed = true;
        }
    }
}

// --- ПОДПИСЬ ТОЛЬКО ПРИ НАВЕДЕНИИ МЫШИ (без реакции на подход игрока) ---
for (var i = 0; i < _count; i++) {
    var _it = _items[i];
    _it.label_visible = (_it.hovered || _it.is_highlighted) && _it.drop_z <= 1;
    _it.label_offset_y = 14;
}