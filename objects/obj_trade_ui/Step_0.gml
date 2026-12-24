// ============================================================================
// obj_trade_ui :: Step
// ============================================================================
if (!variable_global_exists("trade") || !global.trade.active) {
    instance_destroy();
    exit;
}

var _g = instance_find(obj_gawain, 0);
if (!instance_exists(_g)) { instance_destroy(); exit; }

var _gw = display_get_gui_width();
var _gh = display_get_gui_height();
var _cx = _gw * 0.5;
var _cy = _gh * 0.5;

var _mx = device_mouse_x_to_gui(0);
var _my = device_mouse_y_to_gui(0);

// --- Панель ---
var _pw = 720;
var _ph = 480;
var _px = _cx - _pw * 0.5;
var _py = _cy - _ph * 0.5;

// --- Вкладки ---
var _tab_w = 200;
var _tab_h = 40;
var _tab_y = _py + 40;
var _tab1_x = _cx - _tab_w - 10;
var _tab2_x = _cx + 10;

// Клик по вкладкам
if (mouse_check_button_pressed(mb_left)) {
    if (point_in_rectangle(_mx, _my, _tab1_x, _tab_y, _tab1_x + _tab_w, _tab_y + _tab_h)) tab = 0;
    if (point_in_rectangle(_mx, _my, _tab2_x, _tab_y, _tab2_x + _tab_w, _tab_y + _tab_h)) tab = 1;
}

// --- Закрытие по Esc ---
if (keyboard_check_pressed(vk_escape)) {
    scr_trade_close();
    instance_destroy();
    exit;
}

// --- Содержимое вкладки ---
if (tab == 0) {
    // Купить: stock
    stock = global.trade.stock;
    var _n = array_length(stock);
    if (_n > 0) {
        if (keyboard_check_pressed(vk_up))   selected = max(0, selected - 1);
        if (keyboard_check_pressed(vk_down)) selected = min(_n - 1, selected + 1);

        // Клик по строке
        var _row_h = 44;
        var _list_x = _px + 40;
        var _list_y = _py + 110;
        var _list_w = _pw - 80;

        if (mouse_check_button_pressed(mb_left)) {
            for (var i = 0; i < _n; i++) {
                var _ry = _list_y + i * (_row_h + 4);
                if (point_in_rectangle(_mx, _my, _list_x, _ry, _list_x + _list_w, _ry + _row_h)) {
                    selected = i;
                }
            }
        }

        // Кнопка "Купить"
        var _btn_w = 160;
        var _btn_h = 40;
        var _btn_x = _cx - _btn_w * 0.5;
        var _btn_y = _py + _ph - 60;
        var _hover_btn = point_in_rectangle(_mx, _my, _btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h);

        if ((keyboard_check_pressed(vk_enter) || (mouse_check_button_pressed(mb_left) && _hover_btn))
            && selected >= 0 && selected < _n) {
            scr_trade_buy(selected);
        }
    }
} else {
    // Продать: инвентарь игрока
    var _inv = variable_instance_exists(_g, "inventory") ? _g.inventory : [];
    var _n = array_length(_inv);
    if (_n > 0) {
        if (keyboard_check_pressed(vk_up))   sell_selected = max(0, sell_selected - 1);
        if (keyboard_check_pressed(vk_down)) sell_selected = min(_n - 1, sell_selected + 1);

        var _row_h = 44;
        var _list_x = _px + 40;
        var _list_y = _py + 110;
        var _list_w = _pw - 80;

        if (mouse_check_button_pressed(mb_left)) {
            for (var i = 0; i < _n; i++) {
                var _ry = _list_y + i * (_row_h + 4);
                if (point_in_rectangle(_mx, _my, _list_x, _ry, _list_x + _list_w, _ry + _row_h)) {
                    sell_selected = i;
                }
            }
        }

        // Кнопка "Продать"
        var _btn_w = 160;
        var _btn_h = 40;
        var _btn_x = _cx - _btn_w * 0.5;
        var _btn_y = _py + _ph - 60;
        var _hover_btn = point_in_rectangle(_mx, _my, _btn_x, _btn_y, _btn_x + _btn_w, _btn_y + _btn_h);

        if ((keyboard_check_pressed(vk_enter) || (mouse_check_button_pressed(mb_left) && _hover_btn))
            && sell_selected >= 0 && sell_selected < _n) {
            scr_trade_sell(sell_selected);
        }
    }
}