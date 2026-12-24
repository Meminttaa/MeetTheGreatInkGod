function scr_item_database_init() {
    // Освобождаем старую карту, если она уже есть
    if (variable_global_exists("item_db") && ds_exists(global.item_db, ds_type_map)) {
        ds_map_destroy(global.item_db);
    }
    global.item_db = ds_map_create();

    // ============================================================
    // ОБЫЧНЫЕ ПРОДУКТЫ (Империя людей, повсеместно)
    // ============================================================
    global.item_db[? "spr_apple"] = {
        name: "Яблоко",
        description: "Хрустящее, но ты почему-то совершенно не чувствуешь вкуса. В любом случае, это лучше, чем ничего.",
        effect_text: "Восстанавливает 5 ОЗ.",
        stats: { hp: 5, damage: 0, speed: 0 },
        price: 3,
        edible: true
    };

    global.item_db[? "spr_apple_worm"] = {
        name: "Червивое яблоко",
        description: "Внутри кто-то уже пообедал до тебя. Ты не брезгуешь: в походе и не такое едят. Червяк, кстати, на вкус как... впрочем, это не так важно, правда?",
        effect_text: "Восстанавливает 3 ОЗ, но слегка замедляет на 0.05.",
        stats: { hp: 3, damage: 0, speed: -0.05 },
        price: 2,
        edible: true
    };

    global.item_db[? "spr_avocado"] = {
        name: "Авокадо",
        description: "Маслянистый плод с зелёной мякотью. Говорят, его любят эльфийские особы с островов. Тебе он кажется странным, но сытным.",
        effect_text: "Восстанавливает 8 ОЗ.",
        stats: { hp: 8, damage: 0, speed: 0 },
        price: 5,
        edible: true
    };

    global.item_db[? "spr_bread"] = {
        name: "Хлеб",
        description: "Запах этого ломтя странно знаком, как будто из детства. Ты не можешь вспомнить, где его пекли, но рука сама тянется к корке. Простой, но честный хлеб.",
        effect_text: "Восстанавливает 7 ОЗ.",
        stats: { hp: 7, damage: 0, speed: 0 },
        price: 4,
        edible: true
    };

    global.item_db[? "spr_brownie"] = {
        name: "Брауни",
        description: "Тёмный, плотный и слишком сладкий - эльфы бы назвали это пошлостью, но ты бы всё равно съел. Вкус слишком навязчивый.",
        effect_text: "Восстанавливает 6 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 6, damage: 0, speed: 0.05 },
        price: 6,
        edible: true
    };

    global.item_db[? "spr_cheese"] = {
        name: "Сыр",
        description: "Кусок жёлтого сыра с плесенью по краю. Имперские сыровары гордятся такими.",
        effect_text: "Восстанавливает 6 ОЗ.",
        stats: { hp: 6, damage: 0, speed: 0 },
        price: 5,
        edible: true
    };

    global.item_db[? "spr_cherry"] = {
        name: "Вишня",
        description: "Цвет этих ягод напоминает чьи-то глаза, но ты не помнишь чьи. Кажется, это было давно, и, возможно, тогда ты был счастлив. Сладкая, по крайней мере, на вид.",
        effect_text: "Восстанавливает 10 ОЗ.",
        stats: { hp: 10, damage: 0, speed: 0 },
        price: 8,
        edible: true
    };

    global.item_db[? "spr_chicken"] = {
        name: "Курица",
        description: "Целая тушка, обжаренная до румяной корки. Похоже, её готовили наспех, но для путника это пир. Ты не помнишь, когда в последний раз ел так.",
        effect_text: "Восстанавливает 9 ОЗ.",
        stats: { hp: 9, damage: 0, speed: 0 },
        price: 7,
        edible: true
    };

    global.item_db[? "spr_chickenLeg"] = {
        name: "Куриная ножка",
        description: "Удобно держать в руке, пока идёшь по дороге. Когда-то, какой-то орк на рынке уверял, что это лучшая еда для воина. Ты не уверен, но спорить не стал.",
        effect_text: "Восстанавливает 6 ОЗ и даёт +1 к урону на время.",
        stats: { hp: 6, damage: 1, speed: 0 },
        price: 6,
        edible: true
    };

    global.item_db[? "spr_cookie"] = {
        name: "Печенье",
        description: "Маленькое круглое печенье с шоколадной крошкой. Феи, если верить слухам, пекут такие размером с колесо. Наверняка это не так, но всё же забавно.",
        effect_text: "Восстанавливает 4 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 4, damage: 0, speed: 0.05 },
        price: 4,
        edible: true
    };

    global.item_db[? "spr_dragon_fruit"] = {
        name: "Драконий фрукт",
        description: "Ярко-розовый плод с чешуйчатой кожурой. Ра'аки с южных берегов выращивают его с гордостью, но ты видел его лишь на картинках. Внутри - белая мякоть с чёрными зёрнами.",
        effect_text: "Восстанавливает 12 ОЗ и даёт +2 к урону.",
        stats: { hp: 12, damage: 2, speed: 0 },
        price: 15,
        edible: true
    };

    global.item_db[? "spr_eggplant"] = {
        name: "Баклажан",
        description: "Тёмно-фиолетовый, гладкий, как полированный камень. В империи его тушат с травами, но у тебя нет ни котелка, ни трав. Придётся есть так.",
        effect_text: "Восстанавливает 5 ОЗ.",
        stats: { hp: 5, damage: 0, speed: 0 },
        price: 3,
        edible: true
    };

    global.item_db[? "spr_eggs"] = {
        name: "Яйца",
        description: "Пара свежих яиц. Ты не уверен, чьи они, но в походе это не главное. Главное - не сырые и есть можно.",
        effect_text: "Восстанавливает 5 ОЗ.",
        stats: { hp: 5, damage: 0, speed: 0 },
        price: 3,
        edible: true
    };

    global.item_db[? "spr_fish"] = {
        name: "Рыба",
        description: "Целая рыба, ещё пахнет рекой. В империи её любят запекать на углях, а змеелюды - есть сырой. Ты предпочёл бы первое, но выбирать не приходится.",
        effect_text: "Восстанавливает 6 ОЗ.",
        stats: { hp: 6, damage: 0, speed: 0 },
        price: 5,
        edible: true
    };

    global.item_db[? "spr_fish_fillet"] = {
        name: "Рыбное филе",
        description: "Аккуратно нарезанные куски рыбы без костей. Кто-то потрудился на славу - возможно, повар из империи. Ты ценишь такую заботу своих сограждан.",
        effect_text: "Восстанавливает 8 ОЗ.",
        stats: { hp: 8, damage: 0, speed: 0 },
        price: 7,
        edible: true
    };

    global.item_db[? "spr_fish_steak"] = {
        name: "Рыбный стейк",
        description: "Толстый кусок красной рыбы, словно нарезанный для знатного стола. Пахнет дымом и специями. Ты не помнишь, когда ел такую роскошь.",
        effect_text: "Восстанавливает 12 ОЗ.",
        stats: { hp: 12, damage: 0, speed: 0 },
        price: 12,
        edible: true
    };

    global.item_db[? "spr_grub"] = {
        name: "Личинка",
        description: "Жирная белая личинка, ещё шевелится. Орки считают её деликатесом и уверяют, что она придаёт сил. Ты сомневаешься, но голод не тётка.",
        effect_text: "Восстанавливает 4 ОЗ и даёт +1 к урону.",
        stats: { hp: 4, damage: 1, speed: 0 },
        price: 4,
        edible: true
    };

    global.item_db[? "spr_grubs"] = {
        name: "Личинки",
        description: "Горсть личинок, упакованных в сыром виде. Орки бы обрадовались такому улову, а ты бы предпочёл что-то менее шевелящееся. Но выбора нет.",
        effect_text: "Восстанавливает 7 ОЗ и даёт +2 к урону.",
        stats: { hp: 7, damage: 2, speed: 0 },
        price: 7,
        edible: true
    };

    global.item_db[? "spr_honey"] = {
        name: "Мёд",
        description: "Густой золотистый мёд в маленьком горшочке. Феи, говорят, собирают такой с диких пчёл, а ты просто рад сладкому. Руки липнут, но это терпимо.",
        effect_text: "Восстанавливает 8 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 8, damage: 0, speed: 0.05 },
        price: 8,
        edible: true
    };

    global.item_db[? "spr_honeycomb"] = {
        name: "Соты",
        description: "Кусок восковых сот, полных мёда. Пахнет цветами, которых ты не помнишь, но это не мешает наслаждаться. Феи бы одобрили.",
        effect_text: "Восстанавливает 10 ОЗ и даёт +1 к урону.",
        stats: { hp: 10, damage: 1, speed: 0 },
        price: 10,
        edible: true
    };

    global.item_db[? "spr_jam"] = {
        name: "Варенье",
        description: "Банка густого варенья без этикетки. Вкус ягод не разобрать, но кто-то варил это с любовью. Эльфы бы назвали это простоватым, но ты не эльф.",
        effect_text: "Восстанавливает 6 ОЗ.",
        stats: { hp: 6, damage: 0, speed: 0 },
        price: 5,
        edible: true
    };

    global.item_db[? "spr_lemon"] = {
        name: "Лимон",
        description: "Жёлтый, как солнце, и такой же кислый. Ра'аки добавляют его в рыбу, чтобы отбить запах. Ты морщишься, но съешь.",
        effect_text: "Восстанавливает 3 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 3, damage: 0, speed: 0.05 },
        price: 3,
        edible: true
    };

    global.item_db[? "spr_marmalade"] = {
        name: "Мармелад",
        description: "Плотные кусочки фруктов в сахаре. Эльфы готовят такое к чаю. Сладко.",
        effect_text: "Восстанавливает 7 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 7, damage: 0, speed: 0.05 },
        price: 7,
        edible: true
    };

    global.item_db[? "spr_melon_cantaloupe"] = {
        name: "Дыня Канталупа",
        description: "Оранжевая дыня с ароматной мякотью. В империи её подают на летних пирах, но ты не помнишь ни одного. Сладкая и сочная.",
        effect_text: "Восстанавливает 8 ОЗ.",
        stats: { hp: 8, damage: 0, speed: 0 },
        price: 6,
        edible: true
    };

    global.item_db[? "spr_melon_honeydew"] = {
        name: "Медовая дыня",
        description: "Бледно-зелёная дыня, сладкая, как мёд. Говорят, её выращивают в теплицах эльфов круглый год. Ты бы не отказался от такой теплицы.",
        effect_text: "Восстанавливает 9 ОЗ.",
        stats: { hp: 9, damage: 0, speed: 0 },
        price: 7,
        edible: true
    };

    global.item_db[? "spr_melon_water"] = {
        name: "Арбуз",
        description: "Огромная полосатая ягода, сочная до неприличия. В землях ра'аков её едят прямо на солнце. Ты бы тоже, если бы там был.",
        effect_text: "Восстанавливает 10 ОЗ.",
        stats: { hp: 10, damage: 0, speed: 0 },
        price: 8,
        edible: true
    };

    global.item_db[? "spr_olive"] = {
        name: "Оливка",
        description: "Маленькая и тёмная с горьковатым вкусом. Змеелюды считают её основой своей кухни, но ты не доверяешь их вкусам. Тем не менее, съедобно.",
        effect_text: "Восстанавливает 3 ОЗ.",
        stats: { hp: 3, damage: 0, speed: 0 },
        price: 2,
        edible: true
    };

    global.item_db[? "spr_onion"] = {
        name: "Лук",
        description: "Крупная луковица, от которой щиплет глаза. В империи без неё не варят ни одного супа, а орки едят сырой. Ты предпочёл бы суп, но сегодня ты орк.",
        effect_text: "Восстанавливает 4 ОЗ.",
        stats: { hp: 4, damage: 0, speed: 0 },
        price: 2,
        edible: true
    };

    global.item_db[? "spr_peach"] = {
        name: "Персик",
        description: "Бархатистый плод с нежной мякотью. Пахнет так, что на миг ты вспоминаешь солнечный сад, но тут же теряешь образ. Вкусно, хотя и неясно, почему.",
        effect_text: "Восстанавливает 7 ОЗ.",
        stats: { hp: 7, damage: 0, speed: 0 },
        price: 5,
        edible: true
    };

    global.item_db[? "spr_pepper_green"] = {
        name: "Зелёный перец",
        description: "Хрустящий стручок с травянистым вкусом. В империи его добавляют в жаркое, а ра'аки - в свои острые соусы. Ты не уверен, что осилишь второй вариант.",
        effect_text: "Восстанавливает 4 ОЗ и даёт +1 к урону.",
        stats: { hp: 4, damage: 1, speed: 0 },
        price: 3,
        edible: true
    };

    global.item_db[? "spr_pepper_red"] = {
        name: "Красный перец",
        description: "Ярко-красный и жгучий, как дыхание дракона. Орки любят добавлять его в мясо, чтобы показать свою удаль. Ты не орк, но попробовать стоит.",
        effect_text: "Восстанавливает 5 ОЗ и даёт +2 к урону.",
        stats: { hp: 5, damage: 2, speed: 0 },
        price: 5,
        edible: true
    };

    global.item_db[? "spr_pepperoni"] = {
        name: "Пепперони",
        description: "Острые колбасные кружочки с перцем. Орки бы одобрили такую закуску к пиву.",
        effect_text: "Восстанавливает 7 ОЗ и даёт +1 к урону.",
        stats: { hp: 7, damage: 1, speed: 0 },
        price: 6,
        edible: true
    };

    global.item_db[? "spr_pickle"] = {
        name: "Солёный огурец",
        description: "Хрустящий огурец в рассоле. Простая закуска, которую уважают и люди, и орки.",
        effect_text: "Восстанавливает 5 ОЗ.",
        stats: { hp: 5, damage: 0, speed: 0 },
        price: 3,
        edible: true
    };

    global.item_db[? "spr_pickled_eggs"] = {
        name: "Маринованные яйца",
        description: "Яйца, залитые мутным рассолом. Орки считают это лучшей закуской, а ты смотришь с опаской. Но голод сильнее брезгливости.",
        effect_text: "Восстанавливает 6 ОЗ и даёт +1 к урону.",
        stats: { hp: 6, damage: 1, speed: 0 },
        price: 5,
        edible: true
    };

    global.item_db[? "spr_pie_apple"] = {
        name: "Яблочный пирог",
        description: "Румяный пирог с яблочной начинкой, ещё тёплый. Пахнет домом, которого ты не помнишь, но это не мешает наслаждаться.",
        effect_text: "Восстанавливает 12 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 12, damage: 0, speed: 0.05 },
        price: 10,
        edible: true
    };

    global.item_db[? "spr_pie_lemon"] = {
        name: "Лимонный пирог",
        description: "Кисло-сладкий пирог с тонкой корочкой. Имперские пекари гордятся такими, а ты просто рад, что он не рассыпался в дороге.",
        effect_text: "Восстанавливает 11 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 11, damage: 0, speed: 0.05 },
        price: 10,
        edible: true
    };

    global.item_db[? "spr_pie_pumpkin"] = {
        name: "Тыквенный пирог",
        description: "Плотный пирог с пряной тыквой. Пахнет осенью и корицей... Кажется, мой знакомый эльф любил его. Мой знакомый...",
        effect_text: "Восстанавливает 13 ОЗ.",
        stats: { hp: 13, damage: 0, speed: 0 },
        price: 11,
        edible: true
    };

    global.item_db[? "spr_pineapple"] = {
        name: "Ананас",
        description: "Колючий снаружи и сладкий внутри. Ра'аки с юга уверяют, что он лучший на свете, но ты не спешишь верить их речам.",
        effect_text: "Восстанавливает 9 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 9, damage: 0, speed: 0.05 },
        price: 9,
        edible: true
    };

    global.item_db[? "spr_potato"] = {
        name: "Картофель",
        description: "Клубень, который в империи едят варёным, жареным и печёным. Ты не помнишь, что именно любил, но картошка всегда выручает. Сырая - не лучший вариант, но сойдёт.",
        effect_text: "Восстанавливает 6 ОЗ.",
        stats: { hp: 6, damage: 0, speed: 0 },
        price: 3,
        edible: true
    };

    global.item_db[? "spr_potato_red"] = {
        name: "Красный картофель",
        description: "Клубень с красной кожурой и плотной мякотью. Говорят, его выращивают в северных провинциях империи. На вкус - всё та же картошка, но ты не жалуешься.",
        effect_text: "Восстанавливает 7 ОЗ.",
        stats: { hp: 7, damage: 0, speed: 0 },
        price: 4,
        edible: true
    };

    global.item_db[? "spr_pretzel"] = {
        name: "Крендель",
        description: "Солёный крендель в форме узла. В империи его продают на каждом углу, даже в мелких поселениях. Соль на зубах приятно хрустит.",
        effect_text: "Восстанавливает 6 ОЗ.",
        stats: { hp: 6, damage: 0, speed: 0 },
        price: 4,
        edible: true
    };

    global.item_db[? "spr_roll"] = {
        name: "Булочка",
        description: "Мягкая булочка, ещё тёплая. Пахнет так, что на миг ты вспоминаешь пекарню, но образ тут же тает. Вкусно...",
        effect_text: "Восстанавливает 5 ОЗ.",
        stats: { hp: 5, damage: 0, speed: 0 },
        price: 3,
        edible: true
    };

    global.item_db[? "spr_strawberry"] = {
        name: "Клубника",
        description: "Красная ягода с мелкими семечками. В империи её подают к десертам, а феи, говорят, выращивают размером с кулак. Это явно не фейская, но сладкая.",
        effect_text: "Восстанавливает 5 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 5, damage: 0, speed: 0.05 },
        price: 4,
        edible: true
    };

    global.item_db[? "spr_tomato"] = {
        name: "Помидор",
        description: "Красный, сочный, с тонкой кожурой. В империи его добавляют в салаты, а орки едят прямо с грядки. Я видел!",
        effect_text: "Восстанавливает 5 ОЗ.",
        stats: { hp: 5, damage: 0, speed: 0 },
        price: 3,
        edible: true
    };

    global.item_db[? "spr_turnip"] = {
        name: "Репа",
        description: "Бело-фиолетовый корнеплод с горьковатым вкусом. Простая еда, которую уважают на всем материке.",
        effect_text: "Восстанавливает 4 ОЗ.",
        stats: { hp: 4, damage: 0, speed: 0 },
        price: 2,
        edible: true
    };

    global.item_db[? "spr_waffles"] = {
        name: "Вафли",
        description: "Хрустящие вафли с сетчатым узором. Эльфы подают их с ягодами и мёдом, но ты ешь так. Сладко, хрустко, и на миг кажется, что ты дома.",
        effect_text: "Восстанавливает 8 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 8, damage: 0, speed: 0.05 },
        price: 8,
        edible: true
    };

    // ============================================================
    // АЛКОГОЛЬ (урон +, скорость −)
    // ============================================================
    global.item_db[? "spr_beer"] = {
        name: "Пиво",
        description: "Хмельной напиток, мутный и горьковатый. Орки пьют его бочками и уверяют, что оно придаёт сил. Ты не уверен, но после пары глотков кулаки чешутся.",
        effect_text: "Увеличивает урон на 2, но замедляет на 0.1.",
        stats: { hp: 0, damage: 2, speed: -0.1 },
        price: 4,
        edible: true
    };

    global.item_db[? "spr_moonshine"] = {
        name: "Самогон",
        description: "Прозрачная жидкость, от которой слезятся глаза. Орки гонят её в пещерах и называют лекарством от всех хворей. Ты сомневаешься, но пьёшь.",
        effect_text: "Увеличивает урон на 3, но замедляет на 0.15.",
        stats: { hp: 0, damage: 3, speed: -0.15 },
        price: 7,
        edible: true
    };

    global.item_db[? "spr_saki"] = {
        name: "Саке",
        description: "Рисовое вино, которое змеелюды пьют из маленьких чашек. Ты недолюбливаешь их народ, напиток признаёшь с неохотой. Он странно согревает.",
        effect_text: "Увеличивает урон на 2, но замедляет на 0.05.",
        stats: { hp: 0, damage: 2, speed: -0.05 },
        price: 9,
        edible: true
    };

    global.item_db[? "spr_stein"] = {
        name: "Кружка эля",
        description: "Большая кружка тёмного эля с пеной. Орки бы осушили её одним глотком, а ты пьёшь медленно. После половины кружки мир кажется чуть проще.",
        effect_text: "Увеличивает урон на 2, но замедляет на 0.1.",
        stats: { hp: 0, damage: 2, speed: -0.1 },
        price: 6,
        edible: true
    };

    global.item_db[? "spr_whiskey"] = {
        name: "Виски",
        description: "Крепкий напиток с дымным запахом. Имперские офицеры пьют его после битв... Глоток обжигает горло, но придаёт решимости.",
        effect_text: "Увеличивает урон на 3, но замедляет на 0.1.",
        stats: { hp: 0, damage: 3, speed: -0.1 },
        price: 10,
        edible: true
    };

    global.item_db[? "spr_wine"] = {
        name: "Вино",
        description: "Тёмно-красное вино в бутылке без этикетки. Скорее всего оно эльфийское, но это не важно. Пахнет так, будто ты это уже пил, но когда?",
        effect_text: "Увеличивает урон на 1 и слегка замедляет на 0.05.",
        stats: { hp: 0, damage: 1, speed: -0.05 },
        price: 8,
        edible: true
    };

    // ============================================================
    // ЭКЗОТИКА (змеелюды, ра'аки, редкие)
    // ============================================================
    global.item_db[? "spr_sashimi"] = {
        name: "Сашими",
        description: "Тонко нарезанная сырая рыба. Змеелюды считают это вершиной кухни, но ты смотришь с опаской. Впрочем, рыба свежая, а голод сильнее.",
        effect_text: "Восстанавливает 10 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 10, damage: 0, speed: 0.05 },
        price: 12,
        edible: true
    };

    global.item_db[? "spr_sushi"] = {
        name: "Суши",
        description: "Рис с рыбой, свёрнутый в аккуратный рулет. Змеелюды едят это палочками, но ты обходишься руками. Неожиданно вкусно.",
        effect_text: "Восстанавливает 11 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 11, damage: 0, speed: 0.05 },
        price: 14,
        edible: true
    };

    global.item_db[? "spr_sardines"] = {
        name: "Сардины",
        description: "Маленькие рыбки, солёные и маслянистые. В империи их едят бедняки, а змеелюды - как закуску к алкоголю.",
        effect_text: "Восстанавливает 6 ОЗ.",
        stats: { hp: 6, damage: 0, speed: 0 },
        price: 5,
        edible: true
    };

    global.item_db[? "spr_sausages"] = {
        name: "Колбаски",
        description: "Связка поджаренных колбасок. Орки бы за такое душу продали, а ты просто рад, что они не сырые. Пахнет так, что слюнки текут.",
        effect_text: "Восстанавливает 9 ОЗ и даёт +1 к урону.",
        stats: { hp: 9, damage: 1, speed: 0 },
        price: 8,
        edible: true
    };

    global.item_db[? "spr_shrimp"] = {
        name: "Креветка",
        description: "Согнутая дугой креветка с хрустящим панцирем. Змеелюды готовят их с чесноком и травами, но ты просто очищаешь и ешь. Мясо сладковатое.",
        effect_text: "Восстанавливает 5 ОЗ и слегка ускоряет на 0.05.",
        stats: { hp: 5, damage: 0, speed: 0.05 },
        price: 7,
        edible: true
    };

    global.item_db[? "spr_steak"] = {
        name: "Стейк",
        description: "Толстый кусок мяса, обжаренный до румяной корки. Орки бы назвали это достойным ужином воина, а ты рад, что мясо хотя бы не сырое.",
        effect_text: "Восстанавливает 14 ОЗ и даёт +2 к урону.",
        stats: { hp: 14, damage: 2, speed: 0 },
        price: 15,
        edible: true
    };
    
        // ============================================================
    // НЕСЪЕДОБНОЕ (только продажа)
    // ============================================================
    global.item_db[? "spr_flesh"] = {
        name: "Плоть демона",
        description: "Кусок тёмной плоти, всё ещё источающий слабый запах серы. В империи такое не едят, но алхимики и торговцы дадут за него монету.",
        effect_text: "Нельзя съесть. Можно продать.",
        stats: { hp: 0, damage: 0, speed: 0 },
        price: 12,
        edible: false
    };

    global.item_db[? "spr_tooth"] = {
        name: "Зуб демона",
        description: "Острый, как кинжал, и твёрдый, как камень. Говорят, орки носят такие на шее как трофей.",
        effect_text: "Нельзя съесть. Можно продать.",
        stats: { hp: 0, damage: 0, speed: 0 },
        price: 8,
        edible: false
    };

    // ============================================================
    // ОРУЖИЕ И ЦЕННОСТИ (лут из сундуков)
    // ============================================================

    // --- Мечи ---
    global.item_db[? "spr_sword_wooden"] = {
        name: "Деревянный меч",
        description: "Тренировочный клинок из плотного дерева. Им не убьёшь, но научиться держать удар можно. Пахнет стружкой и детством, которого ты не помнишь.",
        effect_text: "Оружие. Урон +2.",
        stats: { hp: 0, damage: 2, speed: 0 },
        price: 5,
        edible: false
    };

    global.item_db[? "spr_sword_rusty"] = {
        name: "Ржавый клинок стража",
        description: "Когда-то он защищал ворота. Теперь ржавчина съела гравировку, но рукоять ещё помнит хватку.",
        effect_text: "Оружие. Урон +4.",
        stats: { hp: 0, damage: 4, speed: 0 },
        price: 12,
        edible: false
    };

    global.item_db[? "spr_sword_old"] = {
        name: "Старый меч",
        description: "Потемневшее лезвие с зазубринами. Возможно, он пережил не одну битву, но всё ещё держит баланс.",
        effect_text: "Оружие. Урон +5.",
        stats: { hp: 0, damage: 5, speed: 0 },
        price: 18,
        edible: false
    };

    global.item_db[? "spr_sword_fallen_knight"] = {
        name: "Клинок павшего рыцаря",
        description: "На лезвии — след от копья. Владелец не дожил до рассвета, но клинок всё ещё остёр. Спи спокойно.",
        effect_text: "Оружие. Урон +7.",
        stats: { hp: 0, damage: 7, speed: 0 },
        price: 30,
        edible: false
    };

    global.item_db[? "spr_sword_elf"] = {
        name: "Эльфийский меч",
        description: "Лёгкий, как песня. Эльфы те еще любители повоевать и этот клинок, должно быть, видел немало сражений.",
        effect_text: "Оружие. Урон +8, скорость +0.05.",
        stats: { hp: 0, damage: 8, speed: 0.05 },
        price: 40,
        edible: false
    };

    global.item_db[? "spr_sword_elf_2"] = {
        name: "Эльфийский полумесяц",
        description: "Изогнутый клинок с тонкой гравировкой. Говорят, такие дарят лишь тем, кого эльфы считают равными.",
        effect_text: "Оружие. Урон +9, скорость +0.05.",
        stats: { hp: 0, damage: 9, speed: 0.05 },
        price: 55,
        edible: false
    };

    global.item_db[? "spr_sword_snake"] = {
        name: "Змеиные саи",
        description: "Крайне необычное оружие, даже странное. Возможно, он был не оружием, а ритуальным предметом.",
        effect_text: "Оружие. Урон +8.",
        stats: { hp: 0, damage: 8, speed: 0 },
        price: 35,
        edible: false
    };

    global.item_db[? "spr_sword_snake_2"] = {
        name: "Клинок с другого континента",
        description: "Лезвие с изгибом, словно повторяет движение змеи. Ты не уверен, что хочешь знать, чем его смазывали.",
        effect_text: "Оружие. Урон +10.",
        stats: { hp: 0, damage: 10, speed: 0 },
        price: 50,
        edible: false
    };

    global.item_db[? "spr_sword_assasin"] = {
        name: "Клинок убийцы",
        description: "Тонкий, тёмный, почти без блеска. Его владелец не любил шумных боёв — и, возможно, не любил свидетелей.",
        effect_text: "Оружие. Урон +11, скорость +0.1.",
        stats: { hp: 0, damage: 11, speed: 0.1 },
        price: 65,
        edible: false
    };

    // --- Топоры ---
    global.item_db[? "spr_axe_ork"] = {
        name: "Орочий топор",
        description: "Грубая работа, тяжеловат... Самое главное - не уронить его себе на ноги.",
        effect_text: "Оружие. Урон +9.",
        stats: { hp: 0, damage: 9, speed: 0 },
        price: 40,
        edible: false
    };

    global.item_db[? "spr_axe_elite_ork"] = {
        name: "Топор вождя",
        description: "Украшен резьбой... Что даже неожиданно от орков. Кажется, таким бы мог пользоваться великий вождь.",
        effect_text: "Оружие. Урон +12, скорость −0.05.",
        stats: { hp: 0, damage: 12, speed: -0.05 },
        price: 70,
        edible: false
    };

    // --- Луки / арбалеты / праща ---
    global.item_db[? "spr_bow"] = {
        name: "Охотничий лук",
        description: "Простой, надёжный. Пахнет смолой и лесом.",
        effect_text: "Оружие. Урон +6.",
        stats: { hp: 0, damage: 6, speed: 0 },
        price: 25,
        edible: false
    };

    global.item_db[? "spr_arbalet"] = {
        name: "Арбалет",
        description: "Тяжёлый механизм с натянутой тетивой. Заряжается долго, но бьёт точно и сильно.",
        effect_text: "Оружие. Урон +10, скорость −0.05.",
        stats: { hp: 0, damage: 10, speed: -0.05 },
        price: 60,
        edible: false
    };

    global.item_db[? "spr_slingshot"] = {
        name: "Праща",
        description: "Кожаный ремешок с карманом для камня. Простая вещь, с которой начинают все пастухи и разбойники.",
        effect_text: "Оружие. Урон +3, скорость +0.05.",
        stats: { hp: 0, damage: 3, speed: 0.05 },
        price: 10,
        edible: false
    };

    // --- Ценности / валюта ---
    global.item_db[? "spr_money"] = {
        name: "Горсть монет",
        description: "Горстка звонких монет. Кто-то забыл их в сундуке — а может, оставил намеренно.",
        effect_text: "Ценность. Можно продать.",
        stats: { hp: 0, damage: 0, speed: 0 },
        price: 15,
        edible: false
    };

    global.item_db[? "spr_money_more"] = {
        name: "Мешок монет",
        description: "Тяжёлый мешок, набитый золотом и серебром. Руки сами к нему тянутся.",
        effect_text: "Ценность. Можно продать.",
        stats: { hp: 0, damage: 0, speed: 0 },
        price: 50,
        edible: false
    };
}