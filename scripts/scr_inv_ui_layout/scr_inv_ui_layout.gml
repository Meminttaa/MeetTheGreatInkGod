/// @function scr_inv_ui_layout()
/// Возвращает структуру с координатами и размерами окна инвентаря
function scr_inv_ui_layout() {
    var _gui_w = display_get_gui_width();
    var _gui_h = display_get_gui_height();

    var _cols = 5;
    var _slot_w = 58;
    var _slot_h = 58;
    var _gap = 8;

    var _inv_len = instance_exists(obj_gawain) ? array_length(obj_gawain.inventory) : 0;
    var _rows = max(4, ceil(max(1, _inv_len) / _cols));

    var _grid_w = _cols * _slot_w + (_cols - 1) * _gap;
    var _grid_h = _rows * _slot_h + (_rows - 1) * _gap;

    var _detail_w = 300;
    var _pad = 24;
    var _header_h = 44;

    var _panel_w = _pad + _grid_w + _pad + _detail_w + _pad;
    var _panel_h = _header_h + _grid_h + _pad + 28;

    var _px = (_gui_w - _panel_w) * 0.5;
    var _py = (_gui_h - _panel_h) * 0.5;

    var _gx = _px + _pad;
    var _gy = _py + _header_h + 8;

    var _dx = _gx + _grid_w + _pad;
    var _dy = _py + _header_h + 8;

    return {
        gui_w: _gui_w, gui_h: _gui_h,
        cols: _cols, slot_w: _slot_w, slot_h: _slot_h, gap: _gap,
        rows: _rows, grid_w: _grid_w, grid_h: _grid_h,
        detail_w: _detail_w, pad: _pad, header_h: _header_h,
        panel_w: _panel_w, panel_h: _panel_h,
        px: _px, py: _py, gx: _gx, gy: _gy, dx: _dx, dy: _dy
    };
}

/// @function scr_inv_slot_at_gui(mx, my)
/// Возвращает индекс слота под курсором (в GUI-координатах) или -1
function scr_inv_slot_at_gui(_mx, _my) {
    var _L = scr_inv_ui_layout();

    for (var i = 0; i < _L.rows * _L.cols; i++) {
        var _col = i mod _L.cols;
        var _row = i div _L.cols;

        var _sx = _L.gx + _col * (_L.slot_w + _L.gap);
        var _sy = _L.gy + _row * (_L.slot_h + _L.gap);

        if (point_in_rectangle(_mx, _my, _sx, _sy, _sx + _L.slot_w, _sy + _L.slot_h)) {
            return i;
        }
    }
    return -1;
}

/// @function scr_inv_point_in_panel(mx, my)
/// Находится ли курсор внутри всей панели инвентаря
function scr_inv_point_in_panel(_mx, _my) {
    var _L = scr_inv_ui_layout();
    return point_in_rectangle(_mx, _my, _L.px, _L.py, _L.px + _L.panel_w, _L.py + _L.panel_h);
}

/// @function scr_any_ground_item_hovered()
/// true, если курсор наведён хотя бы на один предмет на земле
function scr_any_ground_item_hovered() {
    var _res = false;
    with (obj_item) {
        if (hovered) _res = true;
    }
    return _res;
}