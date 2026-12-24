/// @description Инициализация базы NPC (имена спрайтов — реальные из проекта)
function scr_npc_db_init() {
    if (variable_global_exists("npc_db") && is_struct(global.npc_db)
        && variable_struct_exists(global.npc_db, "peasant")) {
        return;
    }

    global.npc_db = {};

    var _add = function(_id, _name, _folder, _spr_idle, _spr_walk, _spr_hurt, _spr_dead,
                        _weight, _unique, _can_flee, _hp, _speed, _wander_r, _dialog_id, _corpse_time) {
        global.npc_db[$ _id] = {
            id:            _id,
            display_name:  _name,
            folder:        _folder,       // "Folk" / "Follower" / "Special"
            spr_idle:      _spr_idle,
            spr_walk:      _spr_walk,
            spr_hurt:      _spr_hurt,
            spr_dead:      _spr_dead,
            spawn_weight:  _weight,
            is_unique:     _unique,
            can_flee:      _can_flee,
            max_hp:        _hp,
            move_speed:    _speed,
            wander_radius: _wander_r,
            dialog_id:     _dialog_id,
            corpse_time:   _corpse_time,
            // задел:
            is_mercenary:  false,
            hire_cost:     0,
            is_threat:     false,
            protect_king:  false,  // королева/принцесса держатся короля
            seeks_king:    false,
            can_fight:     false   // может сам дать отпор
        };
    };

    // ================= FOLK (простые) =================
    _add("gatherer",    "Сборщик",   "Folk", "spr_gatherer_idle",    "spr_gatherer_walk",    "spr_gatherer_hurt",    "spr_gatherer_dead",    80, false, true, 22, 1.4, 120, "gatherer_greet",    180);
    _add("miner",       "Шахтёр",    "Folk", "spr_miner_idle",       "spr_miner_walk",       "spr_miner_hurt",       "spr_miner_dead",       80, false, true, 28, 1.1,  90, "miner_greet",       180);
    _add("noble_man",   "Дворянин",  "Folk", "spr_noble_man_idle",   "spr_noble_man_walk",   "spr_noble_man_hurt",   "spr_noble_man_dead",   30, false, true, 30, 1.1,  80, "noble_man_greet",   180);
    _add("noble_woman", "Дворянка",  "Folk", "spr_noble_woman_idle", "spr_noble_woman_walk", "spr_noble_woman_hurt", "spr_noble_woman_dead", 30, false, true, 25, 1.0,  80, "noble_woman_greet", 180);
    _add("old_man",     "Старик",    "Folk", "spr_old_man_idle",     "spr_old_man_walk",     "spr_old_man_hurt",     "spr_old_man_dead",     60, false, true, 15, 0.8,  70, "old_man_greet",     180);
    _add("old_woman",   "Старуха",   "Folk", "spr_old_woman_idle",   "spr_old_woman_walk",   "spr_old_woman_hurt",   "spr_old_woman_dead",   60, false, true, 15, 0.8,  70, "old_woman_greet",   180);
    _add("peasant",     "Крестьянин","Folk", "spr_peasant_idle",     "spr_peasant_walk",     "spr_peasant_hurt",     "spr_peasant_dead",    100, false, true, 20, 1.2,  96, "peasant_greet",     180);
    _add("villager_m",  "Селянин",   "Folk", "spr_villager_man_idle","spr_villager_man_walk","spr_villager_man_hurt","spr_villager_man_dead",90, false, true, 25, 1.3, 110, "villager_m_greet",  180);
    _add("villager_w",  "Селянка",   "Folk", "spr_villager_woman_idle","spr_villager_woman_walk","spr_villager_woman_hurt","spr_villager_woman_dead",90,false,true,22,1.2,100,"villager_w_greet", 180);
    _add("worker",      "Рабочий",   "Folk", "spr_worker_idle",      "spr_worker_walk",      "spr_worker_hurt",      "spr_worker_dead",      80, false, true, 26, 1.2, 100, "worker_greet",      180);

    // ================= SPECIAL =================
    _add("blacksmith",  "Кузнец",    "Special", "spr_blacksmith_idle",  "spr_blacksmith_walk",  "spr_blacksmith_hurt",  "spr_blacksmith_dead",  25, true, true, 45, 1.1,  80, "blacksmith_greet",  240);
    _add("grave_digger","Копатель",  "Special", "spr_grave_digger_idle_1","spr_grave_digger_walk","spr_grave_digger_hurt","spr_grave_digger_dead",20,true, true, 30, 1.0,  80, "grave_digger_greet",240);
    _add("hunter",      "Охотник",   "Special", "spr_hunter_idle",      "spr_hunter_walk",      "spr_hunter_hurt",      "spr_hunter_dead",      25, false, false, 40, 1.4, 100, "hunter_greet",      240);
    _add("king",        "Король",    "Special", "spr_king_idle",        "spr_king_walk",        "spr_king_hurt",        "spr_king_dead",         5, true,  true,  60, 0.9,  60, "king_greet",        240);
    _add("lumberjack",  "Лесоруб",   "Special", "spr_lumberjack_idle",  "spr_lumberjack_walk",  "spr_lumberjack_hurt",  "spr_lumberjack_dead",  25, false, true,  35, 1.1,  80, "lumberjack_greet",  240);
    _add("merchant",    "Торговец",  "Special", "spr_merchant_idle",    "spr_merchant_walk",    "spr_merchant_hurt",    "spr_merchant_dead",    25, true,  true,  30, 1.1,  90, "merchant_greet",    240);
    _add("nun",         "Монахиня",  "Special", "spr_nun_idle",         "spr_nun_walk",         "spr_nun_hurt",         "spr_nun_dead",         20, false, true,  25, 1.0,  80, "nun_greet",         240);
    _add("princess",    "Принцесса", "Special", "spr_princess_idle",    "spr_princess_walk",    "spr_princess_hurt",    "spr_princess_dead",    10, true,  true,  30, 1.2,  80, "princess_greet",    240);
    _add("queen",       "Королева",  "Special", "spr_queen_idle",       "spr_queen_walk",       "spr_queen_hurt",       "spr_queen_dead",       10, true,  true,  35, 1.0,  80, "queen_greet",       240);
    _add("suspicious_merchant","Подозрительный торговец","Special","spr_suspicious_merchant_idle","spr_suspicious_merchant_walk","spr_suspicious_merchant_hurt","spr_suspicious_merchant_dead",12,true,true,30,1.1,90,"suspicious_merchant_greet",240);

    // ================= FOLLOWERS (наёмники) =================
    _add("arch_mage",    "Архимаг",    "Follower", "spr_arch_mage_idle",    "spr_arch_mage_walk",    "spr_arch_mage_hurt",    "spr_arch_mage_dead",    15, true,  false, 70, 1.3, 70, "arch_mage_greet",    200);
    _add("archer_man",   "Лучник",     "Follower", "spr_archer_man_idle",   "spr_archer_man_walk",   "spr_archer_man_hurt",   "spr_archer_man_dead",   40, false, false, 35, 1.5, 80, "archer_greet",       200);
    _add("cavalier_man", "Кавалерист", "Follower", "spr_cavalier_man_idle", "spr_cavalier_man_walk", "spr_cavalier_man_hurt", "spr_cavalier_man_dead", 30, false, false, 55, 1.6, 80, "cavalier_greet",     200);
    _add("crossbow_man", "Арбалетчик", "Follower", "spr_crossbow_man_idle", "spr_crossbow_man_walk", "spr_crossbow_man_hurt", "spr_crossbow_man_dead", 35, false, false, 40, 1.4, 80, "crossbow_greet",     200);
    _add("halberd_man",  "Алебардщик", "Follower", "spr_halberd_man_idle",  "spr_halberd_man_walk",  "spr_halberd_man_hurt",  "spr_halberd_man_dead",  35, false, false, 50, 1.4, 80, "halberd_greet",      200);
    _add("horse_man",    "Всадник",    "Follower", "spr_horse_man_idle",    "spr_horse_man_walk",    "spr_horse_man_hurt",    "spr_horse_man_dead",    30, false, false, 60, 1.7, 80, "horse_man_greet",    200);
    _add("mage",         "Маг",        "Follower", "spr_mage_idle",         "spr_mage_walk",         "spr_mage_hurt",         "spr_mage_dead",         40, false, false, 35, 1.4, 80, "mage_greet",         200);
    _add("prince",       "Принц",      "Follower", "spr_prince_idle",       "spr_prince_walk",       "spr_prince_hurt",       "spr_prince_dead",       25, true,  false, 45, 1.5, 80, "prince_greet",       200);
    _add("shield_man",   "Щитоносец",  "Follower", "spr_shield_man_idle",   "spr_shield_man_walk",   "spr_shield_man_hurt",   "spr_shield_man_dead",   40, false, false, 60, 1.3, 80, "shield_greet",       200);
    _add("spear_man",    "Копейщик",   "Follower", "spr_spear_man_idle",    "spr_spear_man_walk",    "spr_spear_man_hurt",    "spr_spear_man_dead",    40, false, false, 45, 1.4, 80, "spear_greet",        200);
    _add("sword_man",    "Мечник",     "Follower", "spr_sword_man_idle",    "spr_sword_man_walk",    "spr_sword_man_hurt",    "spr_sword_man_dead",    40, false, false, 50, 1.5, 80, "sword_greet",        200);

    // Наёмники
    var _fnames = ["arch_mage","archer_man","cavalier_man","crossbow_man","halberd_man",
                   "horse_man","mage","prince","shield_man","spear_man","sword_man"];
    var _costs  = [120, 60, 90, 70, 80, 100, 80, 150, 90, 80, 85];
    for (var _i = 0; _i < array_length(_fnames); _i++) {
        var _id = _fnames[_i];
        if (variable_struct_exists(global.npc_db, _id)) {
            global.npc_db[$ _id].is_mercenary = true;
            global.npc_db[$ _id].hire_cost    = _costs[_i];
        }
    }

    // Особые флаги поведения
    if (variable_struct_exists(global.npc_db, "king"))       { global.npc_db.king.can_fight = true; }
    if (variable_struct_exists(global.npc_db, "queen"))      { global.npc_db.queen.protect_king = true; global.npc_db.queen.seeks_king = true; }
    if (variable_struct_exists(global.npc_db, "princess"))   { global.npc_db.princess.protect_king = true; global.npc_db.princess.seeks_king = true; }
    if (variable_struct_exists(global.npc_db, "hunter"))     { global.npc_db.hunter.can_fight = true; }
    if (variable_struct_exists(global.npc_db, "blacksmith")) { global.npc_db.blacksmith.can_fight = true; }
    if (variable_struct_exists(global.npc_db, "lumberjack")) { global.npc_db.lumberjack.can_fight = true; }
    if (variable_struct_exists(global.npc_db, "nun"))        { global.npc_db.nun.can_fight = false; }

    if (!variable_global_exists("npc_alive_unique")) {
        global.npc_alive_unique = {};
    }
}