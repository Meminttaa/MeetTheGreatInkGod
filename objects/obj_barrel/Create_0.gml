// ============================================================================
// obj_barrel :: Create
// ============================================================================
hp         = 1;
is_opened  = false;
has_loot   = true;
gui_open   = false;
gui_item_idx = 0;

// Спрайт один — spr_barrel
sprite_index = spr_barrel;

// Содержимое: 1–3 предмета (только еда)
loot_items = [];

// Таблица еды (как в старом варианте)
loot_table = [
    spr_apple, spr_apple_worm, spr_avocado, spr_bacon, spr_beer,
    spr_bread, spr_brownie, spr_bug, spr_cheese, spr_cherry,
    spr_chicken, spr_chickenLeg, spr_cookie, spr_dragon_fruit,
    spr_eggplant, spr_eggs, spr_fish, spr_fish_fillet, spr_fish_steak,
    spr_flesh, spr_grub, spr_grubs, spr_honey, spr_honeycomb,
    spr_jam, spr_lemon, spr_marmalade, spr_melon_cantaloupe,
    spr_melon_honeydew, spr_melon_water, spr_moonshine, spr_olive,
    spr_onion, spr_peach, spr_pepper_green, spr_pepper_red,
    spr_pepperoni, spr_pickle, spr_pickled_eggs, spr_pie_apple,
    spr_pie_lemon, spr_pie_pumpkin, spr_pineapple, spr_potato,
    spr_potato_red, spr_pretzel, spr_roll, spr_saki, spr_sardines,
    spr_sashimi, spr_sausages, spr_shrimp, spr_steak, spr_stein,
    spr_strawberry, spr_sushi, spr_tart, spr_tomato,
    spr_turnip, spr_waffles, spr_whiskey, spr_wine
];

// Генерируем 1–3 предмета
var _count = irandom_range(1, 3);
for (var i = 0; i < _count; i++) {
    var _spr = loot_table[irandom(array_length(loot_table) - 1)];
    array_push(loot_items, { sprite: _spr, taken: false });
}

show_hint = false;