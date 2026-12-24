// ============================================================================
// obj_thief :: Create
// ============================================================================
hp           = 40;
max_hp       = 40;
hp_display   = hp;
hp_bar_timer = 0;
hp_bar_alpha = 0;

is_dying     = false;
dying_timer  = 0;

stolen_total    = 0;
steal_base      = 5;
gold_lost_timer = 0;

state           = 0;
facing          = 1;
attack_cooldown = 0;
attack_range    = 42;
attack_damage   = 8;
attack_timer    = 0;
aggro           = false;
aggro_timer     = 0;
wander_home_x   = x;
wander_home_y   = y;
wander_radius   = 160;
wander_tx       = x;
wander_ty       = y;
wander_wait     = irandom_range(40, 120);
move_speed      = 1.6;

xp_reward = 15;

scale        = 1.5;
image_xscale = scale;
image_yscale = scale;

sprite_index = spr_thief_idle;
image_speed  = 0;

sound_cooldown = 0;

collision_layers = [];
var _l1 = layer_tilemap_get_id("Tiles_Collision");
var _l2 = layer_tilemap_get_id("Tiles_Collision_8x8");
if (_l1 != -1) array_push(collision_layers, _l1);
if (_l2 != -1) array_push(collision_layers, _l2);