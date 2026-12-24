/// @function scr_dialogue_db_init()
/// @description Инициализация базы диалогов (global.dialogue_db).
///              Ключ — dialog_id из global.npc_db. Значение — структура:
///              { lines: [...], food_once: bool, hire: bool, hire_cost: number, hire_free: bool, special: "..." }
function scr_dialogue_db_init() {
    if (variable_global_exists("dialogue_db") && is_struct(global.dialogue_db)) return;

    global.dialogue_db = {};

    // --- Folk: короткие фразы, некоторые дают еду один раз ---
    global.dialogue_db[$ "peasant_greet"] = {
        lines: [
            "Доброго дня, странник. Что тебя привело в наши края?",
            "Туман всё гуще... Говорят, демоны снова у моста.",
            "Береги себя, рыцарь. И спасибо, что не забываешь простых людей."
        ],
        food_once: true
    };
    global.dialogue_db[$ "villager_m_greet"] = {
        lines: [
            "Здравствуй. Ты не здешний, верно?",
            "В деревне сейчас неспокойно — держись настороже."
        ],
        food_once: true
    };
    global.dialogue_db[$ "villager_w_greet"] = {
        lines: [
            "Ох, рыцарь... Слышала, ты память потерял?",
            "Держи хлеб, тебе он нужнее."
        ],
        food_once: true
    };
    global.dialogue_db[$ "gatherer_greet"] = {
        lines: [
            "Собираю травы. В лесу теперь опасно.",
            "Если увидишь демона — беги, а не геройствуй."
        ],
        food_once: false
    };
    global.dialogue_db[$ "miner_greet"] = {
        lines: [
            "В шахте опять что-то шевелится...",
            "Крепись, рыцарь."
        ],
        food_once: false
    };
    global.dialogue_db[$ "noble_man_greet"] = {
        lines: [
            "Гм. Ещё один бродяга с мечом.",
            "Не задерживайся."
        ],
        food_once: false
    };
    global.dialogue_db[$ "noble_woman_greet"] = {
        lines: [
            "О, рыцарь. Не соблаговолите ли... нет, забудьте."
        ],
        food_once: false
    };
    global.dialogue_db[$ "old_man_greet"] = {
        lines: [
            "Помню времена, когда туман был реже...",
            "Ты береги голову, сынок. Она тебе ещё пригодится."
        ],
        food_once: true
    };
    global.dialogue_db[$ "old_woman_greet"] = {
        lines: [
            "Ой, милок. Подходи, коли голоден.",
            "Вот тебе кусочек хлеба, не откажись."
        ],
        food_once: true
    };
    global.dialogue_db[$ "worker_greet"] = {
        lines: [
            "Работа не ждёт. И туман тоже.",
            "Будь здоров, рыцарь."
        ],
        food_once: false
    };

    // --- Special: торговцы, король/королева/принцесса ---
    global.dialogue_db[$ "blacksmith_greet"] = {
        lines: [
            "Мой молот всегда готов. Принеси мне руду — будет тебе клинок.",
            "Пока просто держись подальше от тумана."
        ]
    };
    global.dialogue_db[$ "grave_digger_greet"] = {
        lines: [
            "Работы всё больше... Демоны не спят.",
            "Ты бы поберёг себя, рыцарь."
        ]
    };
    global.dialogue_db[$ "hunter_greet"] = {
        lines: [
            "Следы свежие. Кто-то большой прошёл здесь недавно.",
            "Если что — я прикрою."
        ]
    };
    global.dialogue_db[$ "king_greet"] = {
        lines: [
            "Я защищаю свою семью. Ты — либо с нами, либо не мешай.",
            "Королева и принцесса должны быть в безопасности."
        ]
    };
    global.dialogue_db[$ "lumberjack_greet"] = {
        lines: [
            "Лес шумит не по-доброму.",
            "Берегись, рыцарь."
        ]
    };
    global.dialogue_db[$ "merchant_greet"] = {
        lines: [
            "Добро пожаловать! Товары разные — и дешёвые, и не очень.",
            "Если что приглянется — зови."
        ],
        special: "merchant"
    };
    global.dialogue_db[$ "nun_greet"] = {
        lines: [
            "Да будут боги к тебе милостивы.",
            "Ты многое потерял, но не потерял себя."
        ]
    };
    global.dialogue_db[$ "princess_greet"] = {
        lines: [
            "Отец... Он где-то здесь. Помогите найти его!",
            "Я не отойду от короля, пока он не успокоится."
        ]
    };
    global.dialogue_db[$ "queen_greet"] = {
        lines: [
            "Где король? Мы должны быть вместе.",
            "Прошу, рыцарь, помоги нам."
        ]
    };
    global.dialogue_db[$ "suspicious_merchant_greet"] = {
        lines: [
            "Товар... особый. Плата — не золотом.",
            "Готов ли ты заплатить частью себя?"
        ],
        special: "suspicious_merchant"
    };

    // --- Followers (наёмники) ---
    global.dialogue_db[$ "arch_mage_greet"] = {
        lines: [
            "Я Архимаг. Мои услуги стоят дорого — 120 золотых.",
            "Решайся, рыцарь."
        ],
        hire: true, hire_cost: 120
    };
    global.dialogue_db[$ "archer_greet"] = {
        lines: [
            "Лучник готов служить. 60 золотых — и я твой.",
            "Что скажешь?"
        ],
        hire: true, hire_cost: 60
    };
    global.dialogue_db[$ "cavalier_greet"] = {
        lines: [
            "Кавалерист. 90 золотых — и я рядом.",
            "Согласен?"
        ],
        hire: true, hire_cost: 90
    };
    global.dialogue_db[$ "crossbow_greet"] = {
        lines: [
            "Арбалетчик. 70 золотых — и я прикрою.",
            "Берёшь?"
        ],
        hire: true, hire_cost: 70
    };
    global.dialogue_db[$ "halberd_greet"] = {
        lines: [
            "Алебардщик. 80 золотых — и я в строю.",
            "Идём?"
        ],
        hire: true, hire_cost: 80
    };
    global.dialogue_db[$ "horse_man_greet"] = {
        lines: [
            "Всадник. 100 золотых — и я на коне рядом.",
            "Согласен?"
        ],
        hire: true, hire_cost: 100
    };
    global.dialogue_db[$ "mage_greet"] = {
        lines: [
            "Маг. 80 золотых — и я поддержу заклинаниями.",
            "Что скажешь?"
        ],
        hire: true, hire_cost: 80
    };
    global.dialogue_db[$ "prince_greet"] = {
        lines: [
            "Принц... Я пойду с тобой не за золото.",
            "Просто... я чувствую, что должен. Идём?"
        ],
        hire: true, hire_free: true, hire_cost: 0
    };
    global.dialogue_db[$ "shield_greet"] = {
        lines: [
            "Щитоносец. 90 золотых — и я прикрою тебя.",
            "Берёшь?"
        ],
        hire: true, hire_cost: 90
    };
    global.dialogue_db[$ "spear_greet"] = {
        lines: [
            "Копейщик. 80 золотых — и я рядом.",
            "Согласен?"
        ],
        hire: true, hire_cost: 80
    };
    global.dialogue_db[$ "sword_greet"] = {
        lines: [
            "Мечник. 85 золотых — и я твой.",
            "Что скажешь?"
        ],
        hire: true, hire_cost: 85
    };
}

/// @function scr_dialogue_get(dialog_id)
/// @description Возвращает структуру диалога из базы или undefined.
function scr_dialogue_get(_dialog_id) {
    if (!variable_global_exists("dialogue_db") || !is_struct(global.dialogue_db)) {
        scr_dialogue_db_init();
    }
    if (variable_struct_exists(global.dialogue_db, _dialog_id)) {
        return global.dialogue_db[$ _dialog_id];
    }
    return undefined;
}