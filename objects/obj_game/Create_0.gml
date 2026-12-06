/// @description Initialize Pocket Companion

// ---------------------------------------------------------------------------
// Display: everything is drawn in GUI space on a fixed 1280 x 720 canvas.
// ---------------------------------------------------------------------------
gui_width  = 1280;
gui_height = 720;
display_set_gui_size(gui_width, gui_height);

// Different falling-toy positions each time the game is run
randomize();

// ---------------------------------------------------------------------------
// Screen state: "title", "instructions", "credits", "profiles", "care",
// "toy_choose", "toy_ready", "toy_play" or "toy_results". The three toy_
// screens after the chooser are shared by Toy Catch and Toy Dodge (toy_game).
// ---------------------------------------------------------------------------
game_state = "title";

// ---------------------------------------------------------------------------
// Pet state (kept for the whole session, including trips to the title menu)
// ---------------------------------------------------------------------------
pet_name  = "Mochi";
pet_stage = "Baby";         // derived from growth_seconds in Step

// ---------------------------------------------------------------------------
// Growth: Baby -> Juvenile -> Adult
// ---------------------------------------------------------------------------
// Qualifying care time only counts on the care screen while every need is at
// least growth_min_stat. Low needs pause growth; nothing is ever taken away.
// The stage itself is saved too (growth_stage), so changing these targets
// never moves a saved Mochi to another stage.
growth_seconds          = 0;        // saved
growth_stage            = 0;        // saved: 0 Baby, 1 Juvenile, 2 Adult
// Baby needs 38 s (was 30, about 25% more). Juvenile keeps its 45 s stretch,
// so the bar is full at 83 s; Adult also needs every Growth Goal.
growth_juvenile_seconds = 38;
growth_adult_seconds    = growth_juvenile_seconds + 45;
// Targets before this update, only used to read the stage of an old save
growth_legacy_juvenile_seconds = 30;
growth_legacy_adult_seconds    = 75;
growth_min_stat         = 30;
growth_blocked_need     = "";       // lowest need below the minimum, or ""
growth_stage_names      = ["Baby", "Juvenile", "Adult"];
growth_stage_size       = [1, 1.08, 1.16];   // drawing size outside Toy Catch

adult_celebration_dismissed = false;   // saved; the celebration shows once
celebration_open            = false;   // set in Step while it is showing
celebration_hover_index     = -1;
celebration_buttons = [
    { label: "Keep Playing", action: "grow_dismiss", x1: 520, y1: 440, x2: 760, y2: 494 }
];

// Stage of a save from before stages were saved (version 3 or older), from
// its growth time and the targets it was played with
growth_legacy_stage = function(_seconds)
{
    if (_seconds >= growth_legacy_adult_seconds)
    {
        return 2;
    }
    if (_seconds >= growth_legacy_juvenile_seconds)
    {
        return 1;
    }
    return 0;
};

// ---------------------------------------------------------------------------
// Growth Goals: all five are needed (with a full growth bar) to reach Adult.
// Progress is saved per profile; the rug goal is read from the rugs owned,
// so a paid rug bought before this update counts straight away.
// ---------------------------------------------------------------------------
goal_catch_target  = 2;     // finished Toy Catch rounds with at least one catch
goal_dodge_target  = 2;     // finished Toy Dodge rounds lasting goal_dodge_seconds
goal_dodge_seconds = 12;
goal_moon_target   = 1;     // Moon Feasts eaten
goal_rest_target   = 3;     // Rests that restored Energy
goal_catch_rounds  = 0;     // saved
goal_dodge_rounds  = 0;     // saved
goal_moon_feasts   = 0;     // saved
goal_rest_count    = 0;     // saved

// Paid rugs owned (the free Classic Rug does not count)
goal_paid_rugs = function()
{
    var _n = 0;
    for (var _gi = 0; _gi < array_length(rugs); _gi++)
    {
        if (rug_owned[_gi] && rugs[_gi].cost > 0)
        {
            _n += 1;
        }
    }
    return _n;
};

// The five goals for the checklist: name, requirement, progress and target
goals_list = function()
{
    return [
        { name: "Play Toy Catch", need: "Finish 2 rounds, catching at least one toy in each",
          have: goal_catch_rounds, target: goal_catch_target },
        { name: "Play Toy Dodge", need: "Survive " + string(goal_dodge_seconds) + " seconds in 2 finished rounds",
          have: goal_dodge_rounds, target: goal_dodge_target },
        { name: "Decorate the room", need: "Own 1 paid rug from the Decor Shop",
          have: min(goal_paid_rugs(), 1), target: 1 },
        { name: "Try Moon Feast", need: "Feed " + pet_name + " a Moon Feast once",
          have: goal_moon_feasts, target: goal_moon_target },
        { name: "Rest together", need: "Use Rest 3 times when it restores Energy",
          have: goal_rest_count, target: goal_rest_target }
    ];
};

goals_all_done = function()
{
    var _list = goals_list();
    for (var _gd = 0; _gd < array_length(_list); _gd++)
    {
        if (_list[_gd].have < _list[_gd].target)
        {
            return false;
        }
    }
    return true;
};

goals_done_count = function()
{
    var _list = goals_list();
    var _n = 0;
    for (var _gc = 0; _gc < array_length(_list); _gc++)
    {
        if (_list[_gc].have >= _list[_gc].target)
        {
            _n += 1;
        }
    }
    return _n;
};

// Growth Goals checklist and the Adopt Another Pal teaser (care screen modals)
goals_open        = false;
goals_close_hover = false;
goals_panel       = { x1: 340, y1: 60, x2: 940, y2: 640 };
goals_row_y       = 172;    // top of the first goal card
goals_row_h       = 70;
goals_row_gap     = 8;
goals_close       = { x1: 560, y1: 580, x2: 720, y2: 624 };
adopt_open        = false;
adopt_close_hover = false;
adopt_panel       = { x1: 420, y1: 230, x2: 860, y2: 470 };
adopt_close       = { x1: 560, y1: 404, x2: 720, y2: 448 };

// ---------------------------------------------------------------------------
// Rest Mode: a successful Rest puts Mochi to sleep for a short nap. Feeding,
// Pet, Play and Rest wait until it ends. The time left is saved.
// ---------------------------------------------------------------------------
rest_nap_seconds = 5;
rest_nap_timer   = 0;
// Starting values for a new game (also used by Reset Debug Save)
start_coins = 20;
start_stat  = 60;           // new profiles start a little lower (was 75)

coins     = start_coins;

stat_min  = 0;
stat_max  = 100;
fullness  = start_stat;
happiness = start_stat;
energy    = start_stat;

// Care action values. Paid food is Chicken Bites; the free meal offered when
// coins run short is Plain Kibble.
food_paid_name   = "Chicken Bites";
food_free_name   = "Plain Kibble";
feed_cost        = 2;
feed_amount      = 20;
free_meal_amount = 10;      // offered instead of Feed when coins < feed_cost
free_meal_cooldown_seconds = 60;
free_meal_cooldown_timer   = 0;     // seconds left; counts down on every screen
pet_amount       = 10;
rest_amount      = 20;

// Short wait after paid food, Pet or Rest, started only when the action
// actually raised a stat. feed_cooldown_timer is one timer shared by every
// paid food (quick feed and the Food Menu). Plain Kibble keeps its own
// free_meal_cooldown_timer. Not saved: these short timers start at 0 on
// every launch.
care_cooldown_seconds = 4;
feed_cooldown_timer   = 0;
pet_cooldown_timer    = 0;
rest_cooldown_timer   = 0;

// ---------------------------------------------------------------------------
// Foods. Index 0 is Plain Kibble (free, only with fewer than feed_cost coins)
// and index 1 is Chicken Bites; quick feed uses these two.
// ---------------------------------------------------------------------------
foods = [
    { name: food_free_name, cost: 0, free: true, mythic: false,
      fullness: free_meal_amount, happiness: 0, energy: 0,
      text: "%s crunches some " + food_free_name + ". (+" + string(free_meal_amount) + " Fullness)" },
    { name: food_paid_name, cost: feed_cost, free: false, mythic: false,
      fullness: feed_amount, happiness: 0, energy: 0,
      text: "Nom nom! %s munches the " + food_paid_name + "." },
    { name: "Salmon Morsels", cost: 8, free: false, mythic: false,
      fullness: 30, happiness: 15, energy: 0,
      text: "Yum! %s savors the Salmon Morsels." },
    { name: "Moon Feast", cost: 15, free: false, mythic: true,
      fullness: 55, happiness: 30, energy: 25,
      text: "%s feasts on the Moon Feast! What a treat!" }
];

// True if eating the food would raise at least one stat (stats stop at 100)
food_can_help = function(_food)
{
    return (_food.fullness  > 0 && fullness  < stat_max)
        || (_food.happiness > 0 && happiness < stat_max)
        || (_food.energy    > 0 && energy    < stat_max);
};

// Why a food cannot be eaten right now, or "" if it can
food_block_reason = function(_food)
{
    if (rest_nap_timer > 0)
    {
        return pet_name + " is resting";
    }
    if (_food.free)
    {
        if (coins >= feed_cost)
        {
            return "Only under " + string(feed_cost) + " coins";
        }
        if (free_meal_cooldown_timer > 0)
        {
            return "Cooldown: " + string(ceil(free_meal_cooldown_timer)) + "s";
        }
    }
    else
    {
        // Coins first: a food you cannot afford says so even during the wait
        if (coins < _food.cost)
        {
            return "Not enough coins";
        }
        if (feed_cooldown_timer > 0)
        {
            return "Cooldown: " + string(ceil(feed_cooldown_timer)) + "s";
        }
    }
    if (!food_can_help(_food))
    {
        return "Stats already full";
    }
    return "";
};

// Eat a food: pay (or start the Plain Kibble wait), raise its stats up to
// 100, start the shared paid-food wait and show the eating reaction. The
// caller checks food_block_reason first and saves afterwards.
food_eat = function(_food)
{
    fullness  = clamp(fullness  + _food.fullness,  stat_min, stat_max);
    happiness = clamp(happiness + _food.happiness, stat_min, stat_max);
    energy    = clamp(energy    + _food.energy,    stat_min, stat_max);
    if (_food.free)
    {
        free_meal_cooldown_timer = free_meal_cooldown_seconds;
    }
    else
    {
        coins -= _food.cost;
        feed_cooldown_timer = care_cooldown_seconds;
    }
    set_reaction(string_replace(_food.text, "%s", pet_name), "eating", true);
    play_sfx(snd_feed_crunch, sfx_gain_crunch, 0.05);
    if (_food.name == "Moon Feast")
    {
        goal_moon_feasts = min(goal_moon_feasts + 1, goal_moon_target);
    }
};

// Food Menu panel (a modal on the care screen)
food_menu_open        = false;
food_menu_hover       = -1;     // row under the mouse (available rows only), or -1
food_menu_close_hover = false;
// Cards have three lines: name and badge | price, stat boosts, status.
// Step uses these same bounds for hover and clicks.
food_menu_panel       = { x1: 360, y1: 60, x2: 920, y2: 614 };
food_menu_row_x1      = 384;
food_menu_row_x2      = 896;
food_menu_row_y       = 178;    // top of the first card
food_menu_row_h       = 84;
food_menu_row_gap     = 8;
food_menu_close       = { x1: 560, y1: 552, x2: 720, y2: 596 };

// Gentle decline while the care screen is open, in points per second
fullness_decay  = 0.25;
happiness_decay = 0.20;
energy_decay    = 0.15;

// Below this a need counts as low: Mochi's face and idle message show it
low_need_threshold = 30;

// At 0 Fullness Mochi is starving and Happiness drops this many times faster
is_starving = false;
starving_happiness_multiplier = 3;

// Longest time step applied in one frame, so a stall (for example while the
// window is being dragged) cannot drain the stats in one big jump
max_step_seconds = 0.25;

// ---------------------------------------------------------------------------
// Reactions shown in the message area on the care screen
// ---------------------------------------------------------------------------
reaction_text     = "";
reaction_mood     = "happy";
reaction_timer    = 0;      // seconds left to show the current reaction
reaction_duration = 3;
idle_text         = "";

// Show a reaction for a few seconds and optionally make Mochi hop
set_reaction = function(_text, _mood, _hop)
{
    reaction_text  = _text;
    reaction_mood  = _mood;
    reaction_timer = reaction_duration;
    if (_hop)
    {
        hop_timer = hop_duration;
    }
};

// ---------------------------------------------------------------------------
// Pet animation
// ---------------------------------------------------------------------------
// Idle moods:     "happy", "okay", "hungry" (low Fullness), "starving"
//                 (0 Fullness), "tired" (low Energy), "lonely" (low Happiness)
// Action moods:   "eating" (food), "loved" (Pet), "resting" (Rest)
pet_mood     = "happy";
anim_time    = 0;           // seconds, drives idle breathing and blinking
hop_timer    = 0;           // seconds left in the current hop
hop_duration = 0.4;

// Where Mochi is drawn this frame. Step fills these in with update_pet_layout()
// and Draw GUI uses them as-is, so Toy Catch collisions match what is drawn.
pet_x        = 430;
pet_scale    = 1.1;
pet_ground   = 450 + 74 * 1.1;   // y of Mochi's feet
pet_rx       = 90 * 1.1;         // body ellipse radii
pet_ry       = 74 * 1.1;
pet_cy       = 450;              // body ellipse centre
pet_show_rug = true;
pet_lean     = 0;                // sideways face offset while being petted

// ---------------------------------------------------------------------------
// Care room idle animations (cosmetic and silent; never saved, never touch
// stats, coins, growth or input)
//   "glance":  look toward the window, hold, look forward again
//   "stretch": once when a nap ends by itself in the care room
//   "knead":   alternate front paws on the rug (Happiness 75 or more)
// Glance and knead start by themselves after a random 12-25 s idle wait.
// Care reactions, Rest Mode and the celebration always win: any of them, a
// menu, or leaving the care room clears the animation at once.
// ---------------------------------------------------------------------------
idle_anim          = "";        // "", "glance", "stretch" or "knead"
idle_anim_time     = 0;         // seconds into the current animation
idle_anim_last     = "";        // last glance or knead, so it is not repeated
idle_anim_wait_min = 12;
idle_anim_wait_max = 25;
idle_anim_wait     = random_range(idle_anim_wait_min, idle_anim_wait_max);
idle_anim_length   = { glance: 2.6, stretch: 1.8, knead: 2.1 };
idle_knead_press   = 0.35;      // one paw press; 6 presses = 3 per paw
idle_knead_min_happiness = 75;
idle_stretch_pending = false;   // the nap just ended in the care room

// Pose values for Draw GUI, filled in by update_pet_layout() (0 = normal)
pet_glance  = 0;    // 0..1 eyes and head turned toward the window
pet_stretch = 0;    // 0..1 front paws reaching forward
pet_knead_l = 0;    // 0..1 left front paw lifted
pet_knead_r = 0;    // 0..1 right front paw lifted

// Stop any idle animation and start a fresh wait (menus, leaving the room,
// switching profiles)
idle_anim_clear = function()
{
    idle_anim = "";
    idle_anim_time = 0;
    idle_stretch_pending = false;
    idle_anim_wait = random_range(idle_anim_wait_min, idle_anim_wait_max);
};

// 0 -> 1 -> 0 envelope: eases in over _in s, holds, eases out over _out s
idle_anim_envelope = function(_t, _len, _in, _out)
{
    var _a = min(1, _t / _in, (_len - _t) / _out);
    _a = clamp(_a, 0, 1);
    return _a * _a * (3 - 2 * _a);   // smoothstep
};

update_pet_layout = function()
{
    pet_x        = 430;
    pet_scale    = 1.1;
    pet_ground   = 450 + 74 * pet_scale;
    pet_show_rug = true;

    if (game_state == "title" || game_state == "toy_choose" || game_state == "toy_ready" || game_state == "toy_results")
    {
        pet_x      = 1080;
        pet_scale  = 0.9;
        pet_ground = 540 + 74 * pet_scale;
    }
    else if (game_state == "toy_play" && toy_game == "dodge")
    {
        pet_x        = dodge_x;
        pet_scale    = dodge_mochi_scale;
        pet_ground   = dodge_y;
        pet_show_rug = false;
    }
    else if (game_state == "toy_play")
    {
        pet_x        = toy_mochi_x;
        pet_scale    = toy_mochi_scale;
        pet_ground   = toy_ground_y;
        pet_show_rug = false;
    }

    // Older stages are drawn a little bigger, with the feet staying on the
    // same ground line. Toy Catch keeps its original size so its difficulty
    // does not change; its hit area still follows whatever is drawn.
    if (game_state != "toy_play")
    {
        pet_scale *= growth_stage_size[growth_stage];
    }

    // Idle breathing (squash and stretch) and a hop after care actions
    var _breathe = sin(anim_time * 2.5) * 2 * pet_scale;
    var _hop = 0;
    if (hop_timer > 0)
    {
        _hop = sin((1 - hop_timer / hop_duration) * pi) * 24 * pet_scale;
    }
    // Care reactions on the care screen only: Rest settles Mochi a little
    // lower and wider, Pet leans the face toward the hand. Both ease in and
    // out over the reaction, and the feet stay on the ground line.
    var _settle = 0;
    pet_lean = 0;
    pet_glance  = 0;
    pet_stretch = 0;
    pet_knead_l = 0;
    pet_knead_r = 0;
    var _stretch_up = 0;
    var _knead_bob  = 0;
    if (game_state == "care" && idle_anim != "")
    {
        var _ilen = idle_anim_length[$ idle_anim];
        if (idle_anim == "glance")
        {
            // Look up toward the window (to Mochi's left on screen)
            pet_glance = idle_anim_envelope(idle_anim_time, _ilen, 0.4, 0.4);
            pet_lean   = -8 * pet_scale * pet_glance;
        }
        else if (idle_anim == "stretch")
        {
            // Paws reach forward and the body lengthens, then settles back
            pet_stretch = idle_anim_envelope(idle_anim_time, _ilen, 0.45, 0.5);
            _stretch_up = pet_stretch;
        }
        else if (idle_anim == "knead")
        {
            // Paws take turns pressing the rug; the body bobs with each press
            var _press = floor(idle_anim_time / idle_knead_press);
            var _lift  = sin(frac(idle_anim_time / idle_knead_press) * pi);
            if (_press mod 2 == 0)
            {
                pet_knead_l = _lift;
            }
            else
            {
                pet_knead_r = _lift;
            }
            _knead_bob = 1 - _lift;
        }
    }
    if (game_state == "care" && reaction_timer > 0)
    {
        var _t = clamp(1 - reaction_timer / reaction_duration, 0, 1);   // 0 -> 1 over the reaction
        if (reaction_mood == "resting")
        {
            _settle = min(1, _t / 0.15) * min(1, reaction_timer / 0.4);
        }
        else if (reaction_mood == "loved")
        {
            pet_lean = sin(min(1, _t / 0.25) * pi * 0.5) * min(1, reaction_timer / 0.4) * 10 * pet_scale;
        }
    }

    pet_rx = (90 * pet_scale - _breathe * 0.5) * (1 + 0.05 * _settle) * (1 - 0.04 * _stretch_up);
    pet_ry = (74 * pet_scale + _breathe) * (1 - 0.08 * _settle) * (1 + 0.07 * _stretch_up) * (1 - 0.025 * _knead_bob);
    pet_cy = pet_ground - pet_ry - _hop;
};

// ---------------------------------------------------------------------------
// Toy Catch minigame: settings
// ---------------------------------------------------------------------------
toy_round_seconds     = 20;
toy_cooldown_seconds  = 20;     // after a round that earned a reward
toy_coins_per_toy     = 1;
toy_coin_cap          = 10;
toy_happiness_per_toy = 2;
toy_happiness_cap     = 20;

toy_mochi_speed = 560;          // pixels per second
toy_mochi_scale = 0.75;         // Mochi's drawing scale during the round
toy_ground_y    = 660;          // where Mochi's feet rest during the round
toy_field_min   = 100;          // left and right limits for Mochi and toys
toy_field_max   = 1180;
toy_radius      = 22;
toy_spawn_y     = 110;          // just below the round's top bar

// The first few toys fall slowly and close to Mochi
toy_easy_count    = 3;
toy_easy_speed    = 150;
toy_easy_interval = 1.5;
toy_easy_offset   = 120;

// After that the pace rises slightly over the round
toy_speed_start    = 190;
toy_speed_end      = 300;
toy_interval_start = 1.2;
toy_interval_end   = 0.75;

// ---------------------------------------------------------------------------
// Toy Catch minigame: session and round state
// ---------------------------------------------------------------------------
toy_cooldown_timer = 0;         // seconds left; counts down on every screen

toy_is_practice      = false;   // fixed when Start is pressed
toy_score            = 0;
toy_time_left        = 0;
toy_elapsed          = 0;
toy_spawn_timer      = 0;
toy_spawned          = 0;
toys                 = [];      // structs: { tx, ty, speed, kind, spin }
toy_mochi_x          = 640;
toy_rewards_applied  = false;   // guards the end-of-round reward
toy_reward_coins     = 0;       // the one capped payout for the last round
toy_reward_happiness = 0;       // actual Happiness increase (stops at 100)
toy_coins_before     = 0;       // balance just before and after the payout,
toy_coins_after      = 0;       // shown on the results screen

// True when a toy (a circle of toy_radius at _tx, _ty) overlaps Mochi's drawn
// body ellipse with its centre at _body_x. The test point on the ellipse
// edge is always a real point of the body, so it never counts a near miss.
toy_hits_pet = function(_tx, _ty, _body_x)
{
    var _nx  = (_tx - _body_x) / pet_rx;
    var _ny  = (_ty - pet_cy) / pet_ry;
    var _len = sqrt(_nx * _nx + _ny * _ny);
    if (_len <= 1)
    {
        return true;    // toy centre is inside the body
    }
    var _edge_x = _body_x + (_nx / _len) * pet_rx;
    var _edge_y = pet_cy  + (_ny / _len) * pet_ry;
    return point_distance(_tx, _ty, _edge_x, _edge_y) <= toy_radius;
};

// ---------------------------------------------------------------------------
// Minigame chooser: which game, what it costs, and when it unlocks
// ---------------------------------------------------------------------------
toy_game = "catch";             // "catch" or "dodge"; set when a card is chosen
toy_games = [
    { id: "catch", name: "Toy Catch", energy: 10, unlock_stage: 0,
      blurb: "Catch falling toys for 20 seconds." },
    { id: "dodge", name: "Toy Dodge", energy: 20, unlock_stage: 1,
      blurb: "Dodge bouncing toys. One bump ends it!" }
];
toy_choose_hover = -1;          // card under the mouse on the chooser, or -1
toy_choose_card_y1 = 190;       // two cards side by side
toy_choose_card_y2 = 430;
toy_choose_card_x  = [340, 640];
toy_choose_card_w  = 280;

toy_game_info = function(_id)
{
    return (_id == "dodge") ? toy_games[1] : toy_games[0];
};
toy_game_unlocked = function(_info)
{
    return growth_stage >= _info.unlock_stage;
};
// Energy is compared as it is shown (rounded), so "10 / 100" on the bar
// always means a 10-Energy game can start
toy_game_affordable = function(_info)
{
    return round(energy) >= _info.energy;
};

// ---------------------------------------------------------------------------
// Toy Dodge: settings
// ---------------------------------------------------------------------------
dodge_arena = { x1: 120, y1: 112, x2: 1160, y2: 700 };    // outer edge of the walls
dodge_wall  = 14;                                          // wall thickness
dodge_inner = { x1: 134, y1: 126, x2: 1146, y2: 686 };    // where Mochi and toys move
dodge_mochi_scale  = 0.55;      // Mochi's drawing size in the arena (all stages)
dodge_mochi_speed  = 380;       // pixels per second, the same on diagonals
dodge_toy_radius   = 20;        // drawn size of each toy
dodge_hit_radius   = 18;        // collision radius: a touch inside the drawn edge
dodge_toy_speed    = 250;       // starting speed, pixels per second (every toy alike)
// Speed ramp, the same every round: the starting speed until ramp_start
// seconds, then a straight rise to ramp_peak times the start by ramp_end
// seconds, then held there for the rest of the round (past the reward cap too)
dodge_ramp_start   = 10;
dodge_ramp_end     = 22;
dodge_ramp_peak    = 1.15;
dodge_bounce_jitter = 12;       // degrees of random change on each wall bounce
dodge_min_axis     = 0.34;      // each axis keeps >= 34% of the speed (about 20
                                // degrees off a wall), so no toy slides along one
// One toy is in play from the start. Each later toy enters at one of these
// round times (seconds survived): toys 2-5 build up to the reward cap, and
// toys 6-10 keep raising the challenge after it.
dodge_spawn_times  = [10, 14, 18, 22, 34, 38, 42, 46, 50];
dodge_max_toys     = 1 + array_length(dodge_spawn_times);   // 10
dodge_warn_seconds = 1.2;       // entry marker shows this long before a toy enters
dodge_entry_clear  = 170;       // a toy waits at its marker while Mochi is this close
dodge_reward_step  = 6;         // seconds per reward step
dodge_coins_per_step     = 4;
dodge_happiness_per_step = 8;
dodge_reward_steps_max   = 5;   // 20 coins and 40 Happiness at 30 seconds

// ---------------------------------------------------------------------------
// Toy Dodge: round state
// ---------------------------------------------------------------------------
dodge_x       = 640;            // Mochi's centre line
dodge_y       = 640;            // Mochi's feet
dodge_toys    = [];             // structs: { x, y, vx, vy, kind, spin }
dodge_pending = undefined;      // the next toy while its entry marker shows
dodge_spawn_index = 0;          // next entry in dodge_spawn_times
dodge_speed_now   = 250;        // every toy's speed this frame (from the ramp)

// Toy speed after _seconds survived (see dodge_ramp_*)
dodge_speed_at = function(_seconds)
{
    var _t = clamp((_seconds - dodge_ramp_start) / (dodge_ramp_end - dodge_ramp_start), 0, 1);
    return dodge_toy_speed * lerp(1, dodge_ramp_peak, _t);
};
dodge_next_kind   = 0;          // each new toy gets the next shape
dodge_elapsed     = 0;          // seconds survived this round

// Mochi's feet stay where the whole drawing (ears and shadow included) fits
// inside the walls. The ears reach 179 * scale above the feet.
dodge_mochi_bounds = function()
{
    var _s = dodge_mochi_scale;
    return {
        x1: dodge_inner.x1 + 92 * _s, x2: dodge_inner.x2 - 92 * _s,
        y1: dodge_inner.y1 + 180 * _s, y2: dodge_inner.y2 - 12 * _s
    };
};

// Reward steps reached after _seconds survived (0 to 5)
dodge_steps_for = function(_seconds)
{
    return min(floor(_seconds / dodge_reward_step), dodge_reward_steps_max);
};

// True when a circle (_tx, _ty, _r) overlaps Mochi's body ellipse centred at
// (_body_x, _body_cy), using this frame's drawn radii
dodge_hits_pet = function(_tx, _ty, _r, _body_x, _body_cy)
{
    var _nx  = (_tx - _body_x) / pet_rx;
    var _ny  = (_ty - _body_cy) / pet_ry;
    var _len = sqrt(_nx * _nx + _ny * _ny);
    if (_len <= 1)
    {
        return true;
    }
    var _edge_x = _body_x  + (_nx / _len) * pet_rx;
    var _edge_y = _body_cy + (_ny / _len) * pet_ry;
    return point_distance(_tx, _ty, _edge_x, _edge_y) <= _r;
};

// Set a toy's velocity from an angle at the fixed speed. _dir_x / _dir_y
// force a direction (+1 or -1) after a wall, 0 leaves it. Neither axis is
// allowed to get too small, so a toy never skims along a wall or gets stuck
// bouncing in a corner.
dodge_set_velocity = function(_toy, _angle, _dir_x, _dir_y)
{
    var _vx = lengthdir_x(dodge_speed_now, _angle);
    var _vy = lengthdir_y(dodge_speed_now, _angle);
    var _sx = (_dir_x != 0) ? _dir_x : ((_vx >= 0) ? 1 : -1);
    var _sy = (_dir_y != 0) ? _dir_y : ((_vy >= 0) ? 1 : -1);
    var _ax = abs(_vx);
    var _ay = abs(_vy);
    var _min_c = dodge_speed_now * dodge_min_axis;
    if (_ax < _min_c)
    {
        _ax = _min_c;
        _ay = sqrt(sqr(dodge_speed_now) - sqr(_ax));
    }
    else if (_ay < _min_c)
    {
        _ay = _min_c;
        _ax = sqrt(sqr(dodge_speed_now) - sqr(_ay));
    }
    _toy.vx = _ax * _sx;
    _toy.vy = _ay * _sy;
};

// Two toys touching: push them apart, then, only while they are moving
// toward each other, bounce them off along the line between their centres
// (equal-mass elastic bounce: they swap their speeds along that line). A
// head-on hit sends both back the way they came; a glancing hit turns each
// one a little. Afterwards both go back to the fixed toy speed with the same
// shallow-angle guard as the walls, so repeated bumps can never add speed.
// Called once per pair per sub-step. Because the bounce needs them to be
// approaching, toys squeezed together in a corner are only pushed apart,
// never flipped back and forth.
dodge_toys_collide = function(_a, _b)
{
    var _dx = _b.x - _a.x;
    var _dy = _b.y - _a.y;
    var _dist = sqrt(_dx * _dx + _dy * _dy);
    var _min_dist = dodge_toy_radius * 2;
    if (_dist >= _min_dist)
    {
        return;
    }
    // Contact direction from a to b (any direction if exactly on top)
    var _nx = 1;
    var _ny = 0;
    if (_dist > 0.001)
    {
        _nx = _dx / _dist;
        _ny = _dy / _dist;
    }

    // Separate: each moves half the overlap, then stays inside the walls
    var _push = (_min_dist - _dist) / 2 + 0.01;
    var _in = dodge_inner;
    var _r  = dodge_toy_radius;
    _a.x = clamp(_a.x - _nx * _push, _in.x1 + _r, _in.x2 - _r);
    _a.y = clamp(_a.y - _ny * _push, _in.y1 + _r, _in.y2 - _r);
    _b.x = clamp(_b.x + _nx * _push, _in.x1 + _r, _in.x2 - _r);
    _b.y = clamp(_b.y + _ny * _push, _in.y1 + _r, _in.y2 - _r);

    // Speed of b relative to a along the contact line; below zero means
    // they are closing in on each other
    var _closing = (_b.vx - _a.vx) * _nx + (_b.vy - _a.vy) * _ny;
    if (_closing >= 0)
    {
        return;
    }
    var _avx = _a.vx + _closing * _nx;
    var _avy = _a.vy + _closing * _ny;
    var _bvx = _b.vx - _closing * _nx;
    var _bvy = _b.vy - _closing * _ny;
    // Fixed speed again (direction kept); a zero vector cannot happen for
    // two toys at the same speed, but falls back to straight apart anyway
    dodge_set_velocity(_a, (_avx == 0 && _avy == 0) ? point_direction(0, 0, -_nx, -_ny) : point_direction(0, 0, _avx, _avy), 0, 0);
    dodge_set_velocity(_b, (_bvx == 0 && _bvy == 0) ? point_direction(0, 0, _nx, _ny) : point_direction(0, 0, _bvx, _bvy), 0, 0);
};

// Pick where the next toy enters: just inside a wall, the farthest of several
// random spots from Mochi, heading inward. Returns the toy (not yet active).
dodge_make_toy = function()
{
    var _r  = dodge_toy_radius;
    var _in = dodge_inner;
    var _mochi_cy = dodge_y - 74 * dodge_mochi_scale;   // about Mochi's middle
    var _best = undefined;
    var _best_d = -1;
    repeat (16)
    {
        var _side = irandom(3);     // 0 left, 1 right, 2 top, 3 bottom
        var _cx, _cy;
        if (_side <= 1)
        {
            _cx = (_side == 0) ? _in.x1 + _r + 2 : _in.x2 - _r - 2;
            _cy = random_range(_in.y1 + _r + 40, _in.y2 - _r - 40);
        }
        else
        {
            _cx = random_range(_in.x1 + _r + 40, _in.x2 - _r - 40);
            _cy = (_side == 2) ? _in.y1 + _r + 2 : _in.y2 - _r - 2;
        }
        var _d = point_distance(_cx, _cy, dodge_x, _mochi_cy);
        if (_d > _best_d)
        {
            _best_d = _d;
            _best = { x: _cx, y: _cy, side: _side };
        }
    }
    // Head away from the wall it enters at, up to 50 degrees off straight in
    var _inward = [0, 180, 270, 90];    // GameMaker angles: 0 right, 90 up
    var _toy = { x: _best.x, y: _best.y, vx: 0, vy: 0, kind: dodge_next_kind, spin: random(360) };
    dodge_set_velocity(_toy, _inward[_best.side] + random_range(-50, 50),
                       (_best.side == 0) ? 1 : ((_best.side == 1) ? -1 : 0),
                       (_best.side == 2) ? 1 : ((_best.side == 3) ? -1 : 0));
    dodge_next_kind = (dodge_next_kind + 1) mod 5;
    return _toy;
};

// Fresh Toy Dodge round: Mochi near the bottom middle, one toy already in play
dodge_reset_round = function()
{
    var _bounds = dodge_mochi_bounds();
    dodge_x = (dodge_inner.x1 + dodge_inner.x2) / 2;
    dodge_y = _bounds.y2 - 20;
    dodge_toys = [];
    dodge_pending = undefined;
    dodge_next_kind = 0;
    dodge_elapsed = 0;
    dodge_spawn_index = 0;
    dodge_speed_now = dodge_speed_at(0);
    array_push(dodge_toys, dodge_make_toy());
};

// ---------------------------------------------------------------------------
// Input
// ---------------------------------------------------------------------------
hover_action   = "";        // action of the button under the mouse, or ""
cursor_is_hand = false;

// ---------------------------------------------------------------------------
// Buttons for each screen (rectangles in GUI coordinates)
// ---------------------------------------------------------------------------
screen_buttons = {
    title: [
        { label: "Play",         action: "start",        x1: 510, y1: 200, x2: 770, y2: 254 },
        { label: "Instructions", action: "instructions", x1: 510, y1: 270, x2: 770, y2: 324 },
        { label: "Credits",      action: "credits",      x1: 510, y1: 340, x2: 770, y2: 394 },
        { label: "Audio",        action: "audio_open",   x1: 510, y1: 410, x2: 770, y2: 464 },
        { label: "Quit",         action: "quit",         x1: 510, y1: 480, x2: 770, y2: 534 }
    ],
    instructions: [
        { label: "Back", action: "back", x1: 540, y1: 580, x2: 740, y2: 634 }
    ],
    credits: [
        { label: "Back", action: "back", x1: 540, y1: 580, x2: 740, y2: 634 }
    ],
    // Feed (0), Pet (1), Rest (2) and Play (3) labels are updated in Step
    care: [
        { label: food_paid_name + " (" + string(feed_cost) + " coins)", action: "feed", x1: 890, y1: 370, x2: 1160, y2: 418 },
        { label: "Pet",  action: "pet",  x1: 890, y1: 428, x2: 1220, y2: 476 },
        { label: "Rest", action: "rest", x1: 890, y1: 486, x2: 1220, y2: 534 },
        { label: "Play", action: "play", x1: 890, y1: 544, x2: 1220, y2: 592 },
        { label: "Profiles", action: "profiles", x1: 1060, y1: 610, x2: 1220, y2: 658 },
        // Save Game and Quit, top left of the room, with the save status beside them
        { label: "Save Game", action: "save_game", x1: 40, y1: 16, x2: 200, y2: 56 },
        { label: "Quit", action: "care_quit", x1: 210, y1: 16, x2: 310, y2: 56 },
        // Decor Shop, sharing the bottom row with Menu
        { label: "Decor", action: "decor_open", x1: 890, y1: 610, x2: 1050, y2: 658 },
        // Food Menu: small square to the right of quick feed, drawn as a
        // three-line icon with a "Menu" tooltip
        { label: "", action: "food_menu", icon: "menu", x1: 1172, y1: 370, x2: 1220, y2: 418 },
        // Mute Music / Unmute Music (label set in Step from music_enabled)
        { label: "Mute Music", action: "music_toggle", x1: 1076, y1: 42, x2: 1236, y2: 78 },
        // Growth Goals, next to the growth bar and its status line
        { label: "Growth Goals", action: "goals_open", x1: 1090, y1: 122, x2: 1220, y2: 148 },
        // Adopt Another Pal teaser: only visible at Adult (set in Step)
        { label: "Adopt Another Pal", action: "adopt_open", visible: false, x1: 210, y1: 66, x2: 430, y2: 106 }
    ],
    // Minigame chooser: the game cards are handled separately (see toy_games)
    toy_choose: [
        { label: "Back to Mochi", action: "toy_cancel", x1: 510, y1: 480, x2: 750, y2: 534 }
    ],
    // Start is disabled in Step when Energy is below the game's cost
    toy_ready: [
        { label: "Start", action: "toy_start", x1: 380, y1: 480, x2: 620, y2: 534 },
        { label: "Back",  action: "toy_back",  x1: 640, y1: 480, x2: 880, y2: 534 }
    ],
    toy_play: [],
    profiles: [],
    toy_results: [
        { label: "Back to Mochi", action: "toy_done", x1: 510, y1: 480, x2: 750, y2: 534 }
    ]
};
// A button can also have "enabled: false" (set in Step); it then ignores
// hover and clicks and is drawn greyed out.

// ---------------------------------------------------------------------------
// Test Stats panel (debug runs only)
// ---------------------------------------------------------------------------
// The care screen gets a "Test Stats" button only when debug_mode is true.
// It is added at the end of the list, so the Feed (0) and Play (3) indexes
// used in Step do not change.
if (debug_mode)
{
    array_push(screen_buttons.care,
        { label: "Test Stats", action: "dbg_open", x1: 40, y1: 66, x2: 200, y2: 106 });
}

debug_panel_open  = false;
debug_stat_names  = ["Fullness", "Happiness", "Energy"];
debug_values      = [75, 75, 75];   // working copy; real stats change on Apply
debug_drag_row    = -1;             // slider being dragged, or -1
debug_hover_index = -1;             // index into debug_buttons, or -1
// More working copies, also only applied by Apply (Cancel drops them)
debug_stage          = 0;       // 0 Baby, 1 Juvenile, 2 Adult
debug_coins_text     = "0";     // exactly what is typed in the Coins box
debug_coins_focus    = false;   // the Coins box takes typing while true
debug_coins_max      = 999999;  // the largest balance a save accepts
debug_clear_cooldown = false;   // clear the shared minigame reward cooldown

// Layout: a wide panel in two columns. Left: the three needs, each with a
// label row (name left, "67 / 100" right) and a separate control row below
// (-, slider, +). Right: Stage, Coins and the minigame cooldown, each with a
// label row and its control below. Apply and Cancel share the footer; Reset
// Debug Save sits apart in a quieter style at the bottom left.
debug_panel     = { x1: 160, y1: 40, x2: 1120, y2: 660 };
debug_left_x1   = 200;          // left column (needs)
debug_left_x2   = 620;
debug_right_x1  = 680;          // right column (stage, coins, cooldown)
debug_right_x2  = 1080;
debug_column_y  = 112;          // small column titles
debug_footer_y  = 460;          // line above Apply / Cancel
debug_reset_line_y = 572;       // line above Reset Debug Save
debug_track_x1  = 256;          // slider track, between the - and + buttons
debug_track_x2  = 564;
debug_label_y   = [148, 256, 364];  // need label rows
debug_track_dy  = 50;           // control row centre, below its label row
debug_stage_label_y = 148;      // right column label rows, level with the needs
debug_coins_label_y = 256;
debug_cool_label_y  = 364;

debug_buttons = [];
for (var _r = 0; _r < 3; _r++)
{
    var _track_y = debug_label_y[_r] + debug_track_dy;
    array_push(debug_buttons, { label: "-", action: "dbg_minus", row: _r,
                                x1: debug_left_x1, y1: _track_y - 18, x2: debug_left_x1 + 36, y2: _track_y + 18 });
    array_push(debug_buttons, { label: "+", action: "dbg_plus",  row: _r,
                                x1: debug_left_x2 - 36, y1: _track_y - 18, x2: debug_left_x2, y2: _track_y + 18 });
}
// Stage: one of three, shown selected
var _stage_w = (debug_right_x2 - debug_right_x1 - 2 * 11) / 3;
for (var _st = 0; _st < 3; _st++)
{
    var _stage_x1 = debug_right_x1 + _st * (_stage_w + 11);
    array_push(debug_buttons, { label: growth_stage_names[_st], action: "dbg_stage", row: _st, kind: "stage",
                                x1: _stage_x1, y1: debug_stage_label_y + 30, x2: _stage_x1 + _stage_w, y2: debug_stage_label_y + 72 });
}
// Coins: a number box (click it, then type digits)
array_push(debug_buttons, { label: "", action: "dbg_coins", row: -1, kind: "field",
                            x1: debug_right_x1, y1: debug_coins_label_y + 30, x2: debug_right_x2, y2: debug_coins_label_y + 72 });
// Clear Minigame Cooldown: a tick box
array_push(debug_buttons, { label: "Clear Minigame Cooldown", action: "dbg_cooldown", row: -1, kind: "toggle",
                            x1: debug_right_x1, y1: debug_cool_label_y + 30, x2: debug_right_x2, y2: debug_cool_label_y + 70 });
// Footer: Apply (disabled while the Coins box is empty, set in Step) and Cancel
array_push(debug_buttons, { label: "Apply",  action: "dbg_apply",  row: -1, x1: 440, y1: 480, x2: 630, y2: 526 });
array_push(debug_buttons, { label: "Cancel", action: "dbg_cancel", row: -1, x1: 650, y1: 480, x2: 840, y2: 526 });

// Reset Debug Save: only added in debug runs, small and quiet at the bottom
// left, away from Apply. It opens a confirmation view inside the panel; the
// confirm buttons sit in the footer, far from the Reset button, so a double
// click on Reset cannot confirm by accident.
debug_reset_confirm = false;
debug_confirm_buttons = [];
if (debug_mode)
{
    array_push(debug_buttons,
        { label: "Reset Debug Save", action: "dbg_reset", row: -1, danger: true, kind: "quiet",
          x1: debug_left_x1, y1: 594, x2: debug_left_x1 + 210, y2: 630 });
    debug_confirm_buttons = [
        { label: "Yes, Reset", action: "dbg_reset_yes", row: -1, danger: true, x1: 440, y1: 480, x2: 630, y2: 526 },
        { label: "Keep Save",  action: "dbg_reset_no",  row: -1, x1: 650, y1: 480, x2: 840, y2: 526 }
    ];
}

// ---------------------------------------------------------------------------
// Heading font
// ---------------------------------------------------------------------------
// Headings use the fnt_heading asset (Comic Sans MS Bold, 28 pt) at native
// size, so they stay sharp. Body text keeps the default font. The direct
// reference also makes sure the asset is always included in the build.
heading_font = fnt_heading;

// Draw a heading with the current colour and alignment, then restore the
// body font. Falls back to the scaled default font if the asset is unusable.
draw_heading = function(_x, _y, _text, _fallback_scale)
{
    if (font_exists(heading_font))
    {
        draw_set_font(heading_font);
        draw_text(_x, _y, _text);
        draw_set_font(-1);
    }
    else
    {
        draw_text_transformed(_x, _y, _text, _fallback_scale, _fallback_scale, 0);
    }
};

// ---------------------------------------------------------------------------
// Audio: three looping music themes and short sound effects
// ---------------------------------------------------------------------------
// Sound assets (created in the GameMaker IDE from audio_source/*.wav):
// snd_music_loop (room theme), snd_music_toy_catch (Toy Catch theme),
// snd_music_toy_dodge (Toy Dodge theme), snd_feed_crunch, snd_pet_chime,
// snd_rest_tone, snd_toy_pop, snd_reward_chime, snd_grow_sting,
// snd_dodge_wall_bounce, snd_dodge_player_hit.
music_enabled  = true;      // saved in the settings file, not the pet save
sounds_enabled = true;      // Music controls all themes; Sounds the effects

// Room theme: title, menus, care, and the Toy Catch ready and results
// screens. It keeps playing (silently) during a round, so it fades back in
// where it left off instead of restarting.
music_room_instance = -1;   // the one room theme instance, or -1
music_room_target   = -1;   // gain the room theme is fading toward
music_gain_room     = 0.5;

// Minigame theme: only while a round is running (practice or reward). Toy
// Catch and Toy Dodge each have their own theme, played in this one slot, so
// there is never more than one minigame theme. A new instance starts at the
// top of each round so its melody begins right away.
music_toy_instance   = -1;  // the one minigame theme instance, or -1
music_toy_active     = false;
music_toy_stop_timer = 0;   // seconds until a faded-out theme is stopped
music_gain_toy_theme   = 0.38;  // Toy Catch, under the catch pops and reward chime
music_gain_dodge_theme = 0.25;  // Toy Dodge: its mix is about 4 dB denser, so it
                                // is turned down to sit at the same level

music_fade_in_ms   = 1000;  // room theme start: launch, or Music turned back on
music_fade_down_ms = 400;   // room theme out as a round starts
music_fade_back_ms = 1200;  // room theme back after a round
music_toy_in_ms    = 250;   // Toy Catch theme in, quickly
music_toy_out_ms   = 800;   // Toy Catch theme out after a round

sfx_gain_crunch = 0.7;
sfx_gain_chime  = 0.6;
sfx_gain_rest   = 0.55;
sfx_gain_pop    = 0.3;      // quiet: catches can come quickly
sfx_gain_reward = 0.7;
sfx_gain_sting  = 0.8;
sfx_gain_bounce = 0.22;     // quiet: several toys can bounce at once
sfx_gain_hit    = 0.75;
// Wall bounces share one short limit: at most one bounce sound per
// sfx_bounce_gap seconds, whichever toy bounced (a corner counts once too)
sfx_bounce_gap   = 0.07;
sfx_bounce_timer = 0;

// Play a sound effect once, if Sounds is on. A small random pitch change
// keeps repeated sounds (like quick catches) from sounding identical.
play_sfx = function(_sound, _gain, _pitch_jitter)
{
    if (!sounds_enabled)
    {
        return -1;
    }
    var _inst = audio_play_sound(_sound, 5, false);
    if (_inst >= 0)
    {
        audio_sound_gain(_inst, _gain, 0);
        if (_pitch_jitter > 0)
        {
            audio_sound_pitch(_inst, 1 + random_range(-_pitch_jitter, _pitch_jitter));
        }
    }
    return _inst;
};

// Stop both themes and forget their instances (Music switched off)
stop_music = function()
{
    if (music_room_instance >= 0)
    {
        audio_stop_sound(music_room_instance);
    }
    if (music_toy_instance >= 0)
    {
        audio_stop_sound(music_toy_instance);
    }
    music_room_instance  = -1;
    music_room_target    = -1;
    music_toy_instance   = -1;
    music_toy_active     = false;
    music_toy_stop_timer = 0;
};

// Called every Step. While Music is on there is at most one instance of each
// theme: the room theme plays everywhere and fades out while a Toy Catch
// round runs; the Toy Catch theme starts fresh with each round and fades out
// and stops when the round ends (time up or Escape).
update_music = function(_dt)
{
    if (!music_enabled)
    {
        stop_music();
        return;
    }

    var _in_round = (game_state == "toy_play");

    // Room theme: (re)start if needed, then fade toward its target
    var _room_target = _in_round ? 0 : music_gain_room;
    if (music_room_instance < 0 || !audio_is_playing(music_room_instance))
    {
        // Start at zero gain from the very first sample (the gain argument of
        // audio_play_sound applies before any audio is heard), then fade up.
        // This one gain command is not repeated on later frames, so the fade
        // runs to the end on its own; stop_music cuts it off at once.
        music_room_instance = audio_play_sound(snd_music_loop, 10, true, 0);
        if (music_room_instance >= 0)
        {
            audio_sound_gain(music_room_instance, _room_target, music_fade_in_ms);
        }
        music_room_target = _room_target;
    }
    else if (_room_target != music_room_target)
    {
        audio_sound_gain(music_room_instance, _room_target, _in_round ? music_fade_down_ms : music_fade_back_ms);
        music_room_target = _room_target;
    }

    // Minigame theme (Toy Catch or Toy Dodge, whichever round is running)
    if (_in_round && !music_toy_active)
    {
        // A round just started. Stop any theme still fading out from the
        // last round first, so there is never more than one instance.
        if (music_toy_instance >= 0)
        {
            audio_stop_sound(music_toy_instance);
        }
        var _round_dodge = (toy_game == "dodge");
        music_toy_instance = audio_play_sound(_round_dodge ? snd_music_toy_dodge : snd_music_toy_catch, 10, true);
        if (music_toy_instance >= 0)
        {
            audio_sound_gain(music_toy_instance, 0, 0);
            audio_sound_gain(music_toy_instance, _round_dodge ? music_gain_dodge_theme : music_gain_toy_theme, music_toy_in_ms);
        }
        music_toy_active = true;
        music_toy_stop_timer = 0;
    }
    else if (!_in_round && music_toy_active)
    {
        // The round ended: fade the theme out, then stop it
        if (music_toy_instance >= 0)
        {
            audio_sound_gain(music_toy_instance, 0, music_toy_out_ms);
        }
        music_toy_active = false;
        music_toy_stop_timer = music_toy_out_ms / 1000 + 0.1;
    }

    if (music_toy_stop_timer > 0)
    {
        music_toy_stop_timer -= _dt;
        if (music_toy_stop_timer <= 0)
        {
            if (music_toy_instance >= 0)
            {
                audio_stop_sound(music_toy_instance);
            }
            music_toy_instance = -1;
            music_toy_stop_timer = 0;
        }
    }
};

// Audio preferences live in their own small file, shared by normal and debug
// runs, so Reset Debug Save (which only touches the debug pet save) keeps them.
settings_file_name = "pocket_companion_settings.json";
settings_temp_name = "pocket_companion_settings.tmp";

settings_save = function()
{
    var _saved = false;
    try
    {
        var _json = json_stringify({ version: 1, music: music_enabled, sounds: sounds_enabled });
        var _buffer = buffer_create(string_byte_length(_json) + 1, buffer_fixed, 1);
        buffer_write(_buffer, buffer_string, _json);
        buffer_save(_buffer, settings_temp_name);
        buffer_delete(_buffer);
        if (file_exists(settings_temp_name))
        {
            if (file_exists(settings_file_name))
            {
                file_delete(settings_file_name);
            }
            _saved = file_rename(settings_temp_name, settings_file_name);
        }
    }
    catch (_error)
    {
        show_debug_message("Pocket Companion: settings save failed: " + string(_error));
    }
    return _saved;
};

// Missing or unreadable settings leave both toggles on
settings_load = function()
{
    var _file = file_exists(settings_file_name) ? settings_file_name : settings_temp_name;
    if (!file_exists(_file))
    {
        return;
    }
    try
    {
        var _buffer = buffer_load(_file);
        if (buffer_exists(_buffer))
        {
            var _json = "";
            if (buffer_get_size(_buffer) > 0)
            {
                _json = buffer_read(_buffer, buffer_string);
            }
            buffer_delete(_buffer);
            var _data = json_parse(_json);
            if (is_struct(_data))
            {
                var _music  = _data[$ "music"];
                var _sounds = _data[$ "sounds"];
                if (!is_undefined(_music) && is_numeric(_music))
                {
                    music_enabled = (_music >= 0.5);
                }
                if (!is_undefined(_sounds) && is_numeric(_sounds))
                {
                    sounds_enabled = (_sounds >= 0.5);
                }
            }
        }
    }
    catch (_error)
    {
        show_debug_message("Pocket Companion: settings could not be read: " + string(_error));
    }
};

// Audio panel (a small modal on the title screen)
audio_panel_open   = false;
audio_hover_row    = -1;    // 0 = Music, 1 = Sounds, -1 = none
audio_close_hover  = false;
audio_panel        = { x1: 460, y1: 196, x2: 820, y2: 476 };
audio_row_x1       = 484;
audio_row_x2       = 796;
audio_row_y        = [296, 360];   // centre of each toggle row
audio_row_half_h   = 26;
audio_close        = { x1: 560, y1: 412, x2: 720, y2: 456 };

// ---------------------------------------------------------------------------
// Decor Shop: rugs (the only decoration slot for now). Cosmetic only.
// ---------------------------------------------------------------------------
// Index 0 is the original rug, free and always owned. Saves store rug ids,
// so the order of this list can change later without breaking saves.
rugs = [
    { id: "classic", name: "Classic Rug",      cost: 0,  style: 0, about: "The cozy teal rug Mochi started with" },
    { id: "paw",     name: "Paw Print Rug",    cost: 10, style: 1, about: "Sage green with paw prints" },
    { id: "checker", name: "Checkerboard Rug", cost: 20, style: 2, about: "Peach and cream checks" },
    { id: "star",    name: "Starlight Rug",    cost: 30, style: 3, about: "Deep blue with gold stars" }
];
rug_owned    = [true, false, false, false];   // set again in new_game_state
rug_equipped = 0;

// Index of a rug id, or -1
rug_index_of = function(_id)
{
    for (var _ri = 0; _ri < array_length(rugs); _ri++)
    {
        if (rugs[_ri].id == _id)
        {
            return _ri;
        }
    }
    return -1;
};

// What a shop card shows and whether it can be clicked:
// "equipped", "equip", "buy" or "short" (not enough coins)
rug_shop_state = function(_index)
{
    if (_index == rug_equipped)
    {
        return "equipped";
    }
    if (rug_owned[_index])
    {
        return "equip";
    }
    return (coins >= rugs[_index].cost) ? "buy" : "short";
};

// Draw a rug as a floor ellipse: outer border ring, inner field and the
// pattern, which stays inside the inner field. Used for the room and for the
// small previews in the shop, so both always match. Sizes follow the inner
// field's height, so patterns stay readable at both sizes.
draw_rug = function(_style, _cx, _cy, _rx, _ry)
{
    var _ix = _rx * 0.82;      // inner field radii (same as the original rug)
    var _iy = _ry * 0.69;
    var _outer = make_color_rgb(150, 190, 180);
    var _inner = make_color_rgb(190, 220, 210);
    if (_style == 1)
    {
        _outer = make_color_rgb(156, 190, 140);
        _inner = make_color_rgb(188, 214, 168);
    }
    else if (_style == 2)
    {
        _outer = make_color_rgb(236, 160, 120);
        _inner = make_color_rgb(255, 243, 225);
    }
    else if (_style == 3)
    {
        _outer = make_color_rgb(32, 40, 88);
        _inner = make_color_rgb(48, 62, 124);
    }
    draw_set_color(_outer);
    draw_ellipse(_cx - _rx, _cy - _ry, _cx + _rx, _cy + _ry, false);
    draw_set_color(_inner);
    draw_ellipse(_cx - _ix, _cy - _iy, _cx + _ix, _cy + _iy, false);

    if (_style == 1)
    {
        // Paw prints on a staggered grid: a pad and four toes each
        var _ps = _iy * 0.30;
        var _gx = _iy * 1.5;
        var _gy = _iy * 0.55;
        draw_set_color(make_color_rgb(92, 128, 88));
        for (var _row = -2; _row <= 2; _row++)
        {
            var _py = _cy + _row * _gy;
            var _shift = ((_row + 2) mod 2) * _gx * 0.5;
            for (var _col = -8; _col <= 8; _col++)
            {
                var _px = _cx + _col * _gx + _shift;
                var _u = (abs(_px - _cx) + _ps) / _ix;
                var _v = (abs(_py - _cy) + _ps * 0.8) / _iy;
                if (_u * _u + _v * _v <= 1)
                {
                    draw_ellipse(_px - _ps * 0.45, _py - _ps * 0.15, _px + _ps * 0.45, _py + _ps * 0.5, false);
                    draw_circle(_px - _ps * 0.55, _py - _ps * 0.35, _ps * 0.17, false);
                    draw_circle(_px - _ps * 0.2,  _py - _ps * 0.6,  _ps * 0.17, false);
                    draw_circle(_px + _ps * 0.2,  _py - _ps * 0.6,  _ps * 0.17, false);
                    draw_circle(_px + _ps * 0.55, _py - _ps * 0.35, _ps * 0.17, false);
                }
            }
        }
    }
    else if (_style == 2)
    {
        // Checkerboard: peach squares on the cream field. Each row of squares
        // is trimmed to the field's width at that row, so none spill out.
        var _ch = _iy * 0.5;
        var _cw = _ch * 1.6;
        draw_set_color(make_color_rgb(242, 176, 132));
        for (var _cr = -2; _cr < 2; _cr++)
        {
            var _y1 = _cy + _cr * _ch;
            var _y2 = _y1 + _ch;
            var _edge = max(abs(_y1 - _cy), abs(_y2 - _cy)) / _iy;   // widest |v| in the row
            var _half = _ix * sqrt(max(0, 1 - _edge * _edge));
            for (var _cc = -12; _cc < 12; _cc++)
            {
                if (((_cr + _cc) mod 2 + 2) mod 2 != 0)
                {
                    continue;
                }
                var _x1 = max(_cx + _cc * _cw, _cx - _half);
                var _x2 = min(_cx + (_cc + 1) * _cw, _cx + _half);
                if (_x2 > _x1)
                {
                    draw_rectangle(_x1, _y1, _x2, _y2, false);
                }
            }
        }
    }
    else if (_style == 3)
    {
        // Gold stars at fixed spots (u, v inside the field, and size)
        var _stars = [
            [-0.78, -0.05, 1.0], [-0.55, -0.55, 0.7], [-0.45, 0.45, 0.9], [-0.25, -0.1, 0.6],
            [ 0.0,  -0.6, 0.8],  [ 0.05,  0.55, 0.7], [ 0.28,  0.05, 0.6], [ 0.48, -0.5, 0.9],
            [ 0.55,  0.45, 0.75],[ 0.8,  -0.02, 1.0]
        ];
        draw_set_color(make_color_rgb(250, 205, 80));
        for (var _sn = 0; _sn < array_length(_stars); _sn++)
        {
            var _sz = _stars[_sn][2] * _iy * 0.28;
            var _sx = _cx + _stars[_sn][0] * _ix;
            var _sy = _cy + _stars[_sn][1] * _iy;
            for (var _sp = 0; _sp < 5; _sp++)
            {
                var _sa = 90 + _sp * 72;
                var _ox = _sx + lengthdir_x(_sz, _sa);
                var _oy = _sy + lengthdir_y(_sz, _sa);
                draw_triangle(_sx, _sy, _ox, _oy, _sx + lengthdir_x(_sz * 0.42, _sa - 36), _sy + lengthdir_y(_sz * 0.42, _sa - 36), false);
                draw_triangle(_sx, _sy, _ox, _oy, _sx + lengthdir_x(_sz * 0.42, _sa + 36), _sy + lengthdir_y(_sz * 0.42, _sa + 36), false);
            }
        }
        // A few tiny sparkles
        draw_circle(_cx - 0.65 * _ix, _cy + 0.1 * _iy, max(1, _iy * 0.05), false);
        draw_circle(_cx + 0.15 * _ix, _cy - 0.35 * _iy, max(1, _iy * 0.05), false);
        draw_circle(_cx + 0.68 * _ix, _cy + 0.2 * _iy, max(1, _iy * 0.05), false);
    }
};

// Decor Shop panel: same size, cards and close button as the Food Menu, so
// it looks the same and the same hover and click bounds apply
decor_open        = false;
decor_hover       = -1;     // card under the mouse (clickable cards only), or -1
decor_close_hover = false;
// ---------------------------------------------------------------------------
// Local profiles and manual saves (GameMaker's normal save area)
// ---------------------------------------------------------------------------
// Each profile has a stable id ("p1", "p2", ...) that names its save file.
// The display name lives only inside the profile list, never in a file name.
// Gameplay changes stay in memory until the player chooses Save Game (or Save
// & Quit / Save & Return). Debug runs (F6) use their own list and files.
save_version = 4;           // 2 adds growth, 3 adds rugs, 4 adds stage, goals and nap; 1-3 still load
save_prefix  = debug_mode ? "pocket_companion_debug_" : "pocket_companion_";
profile_index_file = save_prefix + "profiles.json";
profile_index_temp = save_prefix + "profiles.tmp";
profile_max        = 5;     // fits the Choose Profile screen
profile_name_max   = 16;
profile_index      = { version: 1, next_id: 1, legacy_imported: false, profiles: [] };
profile_rows       = [];    // what the Choose Profile screen lists (name, stage, coins)

// The single save from before profiles. It is imported once as
// "Original Mochi"; the file itself is never changed, and a backup copy is
// made before importing.
legacy_file_name   = debug_mode ? "pocket_companion_save_debug.json" : "pocket_companion_save.json";
legacy_temp_name   = debug_mode ? "pocket_companion_save_debug.tmp"  : "pocket_companion_save.tmp";
legacy_backup_name = debug_mode ? "pocket_companion_save_debug_backup.json" : "pocket_companion_save_backup.json";

// The profile being played; save_game and load_game use these file names
profile_active = false;
profile_id     = "";
profile_name   = "";
save_file_name = "";
save_temp_name = "";

// Unsaved changes: set by gameplay changes, cleared by a successful save
unsaved_changes    = false;
saved_signature    = "";    // state_signature() at the last save or load
save_message       = "";    // "Game saved" or a save error, shown briefly
save_message_ok    = true;
save_message_timer = 0;

profile_file_for = function(_id)
{
    return save_prefix + "profile_" + _id + ".json";
};
profile_temp_for = function(_id)
{
    return save_prefix + "profile_" + _id + ".tmp";
};

// Write a struct as JSON. The data goes to the temporary file first and is
// read back and compared before it replaces the real file, so a failed write
// always leaves the previous file (the last checkpoint) as it was.
json_write_file = function(_data, _file, _temp)
{
    var _ok = false;
    try
    {
        var _json = json_stringify(_data);
        var _buffer = buffer_create(string_byte_length(_json) + 1, buffer_fixed, 1);
        buffer_write(_buffer, buffer_string, _json);
        buffer_save(_buffer, _temp);
        buffer_delete(_buffer);

        var _back = "";
        if (file_exists(_temp))
        {
            var _check = buffer_load(_temp);
            if (buffer_exists(_check))
            {
                if (buffer_get_size(_check) > 0)
                {
                    _back = buffer_read(_check, buffer_string);
                }
                buffer_delete(_check);
            }
        }

        if (_back == _json)
        {
            if (file_exists(_file))
            {
                file_delete(_file);
            }
            _ok = file_rename(_temp, _file);
            if (!_ok && !file_exists(_file))
            {
                // The rename failed after the old file was removed: the
                // checked copy is still in the temporary file, so copy it
                _ok = file_copy(_temp, _file);
            }
        }
        else if (file_exists(_temp) && file_exists(_file))
        {
            file_delete(_temp);     // a bad copy; the real file is untouched
        }
    }
    catch (_error)
    {
        show_debug_message("Pocket Companion: write failed for " + _file + ": " + string(_error));
        _ok = false;
    }
    return _ok;
};

// Read a JSON struct, falling back to the temporary file when only that one
// exists (a write interrupted between removing and renaming). Returns
// undefined when there is nothing valid to read.
json_read_file = function(_file, _temp)
{
    var _path = file_exists(_file) ? _file : _temp;
    if (!file_exists(_path))
    {
        return undefined;
    }
    var _data = undefined;
    try
    {
        var _buffer = buffer_load(_path);
        if (buffer_exists(_buffer))
        {
            var _json = "";
            if (buffer_get_size(_buffer) > 0)
            {
                _json = buffer_read(_buffer, buffer_string);
            }
            buffer_delete(_buffer);
            _data = json_parse(_json);
        }
    }
    catch (_error)
    {
        show_debug_message("Pocket Companion: could not read " + _path + ": " + string(_error));
        _data = undefined;
    }
    return is_struct(_data) ? _data : undefined;
};

// A short summary of the saved state. When it differs from the summary at
// the last save, there is unsaved progress (needs and growth count once a
// whole point or second has changed; timers alone do not).
state_signature = function()
{
    var _sig = string(coins) + "|" + string(round(fullness)) + "|" + string(round(happiness))
        + "|" + string(round(energy)) + "|" + string(floor(growth_seconds))
        + "|" + string(adult_celebration_dismissed) + "|" + string(rug_equipped)
        + "|" + string(growth_stage) + "|" + string(goal_catch_rounds) + string(goal_dodge_rounds)
        + string(goal_moon_feasts) + string(goal_rest_count) + "|";
    for (var _si = 0; _si < array_length(rug_owned); _si++)
    {
        _sig += rug_owned[_si] ? "1" : "0";
    }
    return _sig;
};

// Show "Game saved" or a save problem for a few seconds
show_save_message = function(_text, _ok)
{
    save_message       = _text;
    save_message_ok    = _ok;
    save_message_timer = _ok ? 2.5 : 5;
};

// Write the current profile to disk. Returns true on success; on failure the
// previous save file is left exactly as it was.
save_game = function()
{
    if (save_file_name == "")
    {
        return false;
    }
    // Owned rugs are saved by id (the free Classic Rug is always included)
    var _owned_ids = [];
    for (var _oi = 0; _oi < array_length(rugs); _oi++)
    {
        if (rug_owned[_oi])
        {
            array_push(_owned_ids, rugs[_oi].id);
        }
    }

    var _data = {
        version:            save_version,
        fullness:           fullness,
        happiness:          happiness,
        energy:             energy,
        coins:              coins,
        toy_cooldown:       toy_cooldown_timer,
        free_meal_cooldown: free_meal_cooldown_timer,
        growth_seconds:     growth_seconds,
        adult_celebration_dismissed: adult_celebration_dismissed,
        rugs_owned:         _owned_ids,
        rug_equipped:       rugs[rug_equipped].id,
        growth_stage:       growth_stage,
        goal_catch_rounds:  goal_catch_rounds,
        goal_dodge_rounds:  goal_dodge_rounds,
        goal_moon_feasts:   goal_moon_feasts,
        goal_rest_count:    goal_rest_count,
        rest_nap:           rest_nap_timer
    };

    var _saved = json_write_file(_data, save_file_name, save_temp_name);
    if (_saved)
    {
        unsaved_changes = false;
        saved_signature = state_signature();
    }
    return _saved;
};

// Read a number from loaded save data, or undefined if missing or invalid
save_read_number = function(_data, _name, _min, _max)
{
    var _value = _data[$ _name];
    if (is_undefined(_value) || !is_numeric(_value) || is_nan(_value) || is_infinity(_value))
    {
        return undefined;
    }
    return clamp(_value, _min, _max);
};

// Saved stage (0-2). Version 4 saves store it; older saves get it from their
// growth time and the targets they were played with, so raising the Baby
// target never changes the stage of an existing profile.
save_read_stage = function(_data, _version, _growth)
{
    if (!is_undefined(_version) && _version >= 4)
    {
        var _stage = save_read_number(_data, "growth_stage", 0, 2);
        if (!is_undefined(_stage))
        {
            return floor(_stage);
        }
    }
    return growth_legacy_stage(is_undefined(_growth) ? 0 : _growth);
};

// Load the save if it is valid. Returns true on success. On any problem the
// defaults set above stay in place, so the game is always playable.
load_game = function()
{
    // A save interrupted between writing and swapping leaves only the
    // temporary file behind; json_read_file falls back to it
    var _data = json_read_file(save_file_name, save_temp_name);
    if (is_undefined(_data))
    {
        return false;
    }

    var _version   = save_read_number(_data, "version", 0, 1000000);
    var _fullness  = save_read_number(_data, "fullness", stat_min, stat_max);
    var _happiness = save_read_number(_data, "happiness", stat_min, stat_max);
    var _energy    = save_read_number(_data, "energy", stat_min, stat_max);
    var _coins     = save_read_number(_data, "coins", 0, 999999);
    var _toy_cd    = save_read_number(_data, "toy_cooldown", 0, toy_cooldown_seconds);
    var _meal_cd   = save_read_number(_data, "free_meal_cooldown", 0, free_meal_cooldown_seconds);

    // Optional growth fields: older saves (version 1) do not have them, so a
    // missing or unreadable value means Baby with no growth and no celebration
    var _growth    = save_read_number(_data, "growth_seconds", 0, growth_adult_seconds);
    var _dismissed = save_read_number(_data, "adult_celebration_dismissed", 0, 1);

    if (is_undefined(_version) || (_version != 1 && _version != 2 && _version != 3 && _version != save_version)
        || is_undefined(_fullness) || is_undefined(_happiness)
        || is_undefined(_energy) || is_undefined(_coins) || is_undefined(_toy_cd) || is_undefined(_meal_cd))
    {
        show_debug_message("Pocket Companion: save is invalid, starting fresh");
        return false;
    }

    fullness  = _fullness;
    happiness = _happiness;
    energy    = _energy;
    coins     = floor(_coins);
    toy_cooldown_timer       = _toy_cd;
    free_meal_cooldown_timer = _meal_cd;
    growth_seconds              = is_undefined(_growth) ? 0 : _growth;
    adult_celebration_dismissed = !is_undefined(_dismissed) && (_dismissed >= 0.5);
    // Keep the saved stage, and line the growth bar up with it
    growth_stage = save_read_stage(_data, _version, _growth);
    if (growth_stage == 1)
    {
        growth_seconds = max(growth_seconds, growth_juvenile_seconds);
    }
    else if (growth_stage == 2)
    {
        growth_seconds = growth_adult_seconds;
    }
    pet_stage = growth_stage_names[growth_stage];

    // Growth Goals and the nap (version 4). Older saves start every counter
    // at zero; the rug goal is read from the rugs owned, so it needs no field.
    var _g_catch = save_read_number(_data, "goal_catch_rounds", 0, goal_catch_target);
    var _g_dodge = save_read_number(_data, "goal_dodge_rounds", 0, goal_dodge_target);
    var _g_moon  = save_read_number(_data, "goal_moon_feasts", 0, goal_moon_target);
    var _g_rest  = save_read_number(_data, "goal_rest_count", 0, goal_rest_target);
    var _nap     = save_read_number(_data, "rest_nap", 0, rest_nap_seconds);
    goal_catch_rounds = is_undefined(_g_catch) ? 0 : floor(_g_catch);
    goal_dodge_rounds = is_undefined(_g_dodge) ? 0 : floor(_g_dodge);
    goal_moon_feasts  = is_undefined(_g_moon)  ? 0 : floor(_g_moon);
    goal_rest_count   = is_undefined(_g_rest)  ? 0 : floor(_g_rest);
    rest_nap_timer    = is_undefined(_nap)     ? 0 : _nap;

    // Optional rug fields: older saves (versions 1 and 2) have none, so they
    // keep the free Classic Rug. Unknown ids are ignored, and an equipped rug
    // must be owned, otherwise the Classic Rug is used.
    rug_owned = array_create(array_length(rugs), false);
    rug_owned[0] = true;
    rug_equipped = 0;
    var _owned_list = _data[$ "rugs_owned"];
    if (is_array(_owned_list))
    {
        for (var _li = 0; _li < array_length(_owned_list); _li++)
        {
            if (is_string(_owned_list[_li]))
            {
                var _found = rug_index_of(_owned_list[_li]);
                if (_found >= 0)
                {
                    rug_owned[_found] = true;
                }
            }
        }
    }
    var _equipped_id = _data[$ "rug_equipped"];
    if (is_string(_equipped_id))
    {
        var _eq = rug_index_of(_equipped_id);
        if (_eq >= 0 && rug_owned[_eq])
        {
            rug_equipped = _eq;
        }
    }
    return true;
};

// Fresh-game state: Baby with no growth, starting needs and coins, no
// cooldowns, and the Adult celebration not yet seen. Used on launch before
// loading, and by Reset Debug Save.
new_game_state = function()
{
    coins     = start_coins;
    fullness  = start_stat;
    happiness = start_stat;
    energy    = start_stat;
    toy_cooldown_timer       = 0;
    free_meal_cooldown_timer = 0;
    feed_cooldown_timer      = 0;
    pet_cooldown_timer       = 0;
    rest_cooldown_timer      = 0;
    growth_seconds              = 0;
    growth_stage                = 0;
    growth_blocked_need         = "";
    goal_catch_rounds           = 0;
    goal_dodge_rounds           = 0;
    goal_moon_feasts            = 0;
    goal_rest_count             = 0;
    rest_nap_timer              = 0;
    idle_anim_clear();
    idle_anim_last              = "";
    goals_open                  = false;
    adopt_open                  = false;
    adult_celebration_dismissed = false;
    celebration_open            = false;
    food_menu_open              = false;
    decor_open                  = false;
    rug_owned    = array_create(array_length(rugs), false);
    rug_owned[0] = true;
    rug_equipped = 0;
    pet_stage   = growth_stage_names[0];
    is_starving = false;
    reaction_text  = "";
    reaction_timer = 0;
    hop_timer      = 0;
};

// ---------------------------------------------------------------------------
// Profile list, opening, creating and leaving profiles
// ---------------------------------------------------------------------------
profiles_save_index = function()
{
    return json_write_file(profile_index, profile_index_file, profile_index_temp);
};

// Load the profile list, keeping only well-formed entries
profiles_load_index = function()
{
    profile_index = { version: 1, next_id: 1, legacy_imported: false, profiles: [] };
    var _data = json_read_file(profile_index_file, profile_index_temp);
    if (is_undefined(_data))
    {
        return;
    }
    var _next = save_read_number(_data, "next_id", 1, 1000000);
    var _imported = save_read_number(_data, "legacy_imported", 0, 1);
    var _list = _data[$ "profiles"];
    if (is_array(_list))
    {
        for (var _pi = 0; _pi < array_length(_list); _pi++)
        {
            var _entry = _list[_pi];
            if (is_struct(_entry) && is_string(_entry[$ "id"]) && is_string(_entry[$ "name"])
                && array_length(profile_index.profiles) < profile_max)
            {
                array_push(profile_index.profiles, { id: _entry.id, name: _entry.name });
            }
        }
    }
    profile_index.next_id = is_undefined(_next) ? 1 : floor(_next);
    profile_index.legacy_imported = !is_undefined(_imported) && (_imported >= 0.5);
    // Never hand out an id that is already in use
    for (var _pj = 0; _pj < array_length(profile_index.profiles); _pj++)
    {
        var _digits = string_digits(profile_index.profiles[_pj].id);
        if (_digits != "")
        {
            profile_index.next_id = max(profile_index.next_id, real(_digits) + 1);
        }
    }
};

// Read a profile's saved stage and coins for the list, without loading it
profile_peek = function(_id)
{
    var _data = json_read_file(profile_file_for(_id), profile_temp_for(_id));
    if (is_undefined(_data))
    {
        return { ok: false, stage: "", coins: 0 };
    }
    var _growth  = save_read_number(_data, "growth_seconds", 0, growth_adult_seconds);
    var _coins   = save_read_number(_data, "coins", 0, 999999);
    var _version = save_read_number(_data, "version", 0, 1000000);
    return {
        ok:    !is_undefined(_coins),
        stage: growth_stage_names[save_read_stage(_data, _version, _growth)],
        coins: is_undefined(_coins) ? 0 : floor(_coins)
    };
};

// Rebuild the rows shown on the Choose Profile screen
profiles_refresh = function()
{
    profile_rows = [];
    for (var _ri = 0; _ri < array_length(profile_index.profiles); _ri++)
    {
        var _prof = profile_index.profiles[_ri];
        var _peek = profile_peek(_prof.id);
        array_push(profile_rows, { id: _prof.id, name: _prof.name, ok: _peek.ok, stage: _peek.stage, coins: _peek.coins });
    }
    profile_selected = -1;      // the list may have changed, so nothing stays selected
};

// Delete one profile: take it off the list first, then remove its save
// files. The list is the record of which profiles exist, so if the list
// cannot be saved nothing is deleted. Ids are never reused (next_id only goes
// up) and legacy_imported stays set, so deleting "Original Mochi" does not
// bring the old save back on the next launch; its backup file is not touched.
// Only this environment's files are used (save_prefix), never the shared
// settings. Returns "" on success, otherwise a message for the player.
profile_delete = function(_id)
{
    var _pos = -1;
    for (var _di = 0; _di < array_length(profile_index.profiles); _di++)
    {
        if (profile_index.profiles[_di].id == _id)
        {
            _pos = _di;
            break;
        }
    }
    if (_pos < 0)
    {
        return "That profile no longer exists.";
    }

    var _removed = profile_index.profiles[_pos];
    array_delete(profile_index.profiles, _pos, 1);
    if (!profiles_save_index())
    {
        // Put it back: on disk the profile still exists
        array_insert(profile_index.profiles, _pos, _removed);
        return "Could not delete \"" + _removed.name + "\". Nothing was changed.";
    }

    var _file = profile_file_for(_id);
    var _temp = profile_temp_for(_id);
    if (file_exists(_file)) { file_delete(_file); }
    if (file_exists(_temp)) { file_delete(_temp); }
    if (file_exists(_file) || file_exists(_temp))
    {
        // Off the list (so it is gone from the game), but a file is left over
        return "\"" + _removed.name + "\" was removed, but its save file could not be deleted.";
    }
    return "";
};

// Start playing a profile: the care room at its last saved state
profile_begin = function(_id, _name)
{
    profile_active  = true;
    profile_id      = _id;
    profile_name    = _name;
    unsaved_changes = false;
    saved_signature = state_signature();
    save_message_timer = 0;
    game_state = "care";
};

// Open an existing profile. Returns false if its save cannot be read.
profile_open = function(_id, _name)
{
    save_file_name = profile_file_for(_id);
    save_temp_name = profile_temp_for(_id);
    new_game_state();
    if (!load_game())
    {
        save_file_name = "";
        save_temp_name = "";
        new_game_state();
        return false;
    }
    profile_begin(_id, _name);
    set_reaction(pet_name + " is happy you came back!", "happy", true);
    return true;
};

// Create a profile with a fresh Mochi. Its first save is written straight
// away and the list is saved after it, so the profile is on the list after a
// relaunch even if the player never saves. Returns false if either write fails.
profile_create = function(_name)
{
    if (array_length(profile_index.profiles) >= profile_max)
    {
        return false;
    }
    var _id = "p" + string(profile_index.next_id);
    save_file_name = profile_file_for(_id);
    save_temp_name = profile_temp_for(_id);
    new_game_state();
    if (!save_game())
    {
        save_file_name = "";
        save_temp_name = "";
        return false;
    }
    profile_index.next_id += 1;
    array_push(profile_index.profiles, { id: _id, name: _name });
    if (!profiles_save_index())
    {
        // Not listed, so it does not exist yet; the id is reused next time
        array_pop(profile_index.profiles);
        profile_index.next_id -= 1;
        save_file_name = "";
        save_temp_name = "";
        new_game_state();
        return false;
    }
    profile_begin(_id, _name);
    set_reaction(pet_name + " wiggles happily to meet you!", "happy", true);
    return true;
};

// Stop playing the current profile without writing anything. What is in
// memory is dropped; the profile's last save stays as it is on disk.
profile_end = function()
{
    profile_active  = false;
    profile_id      = "";
    profile_name    = "";
    save_file_name  = "";
    save_temp_name  = "";
    unsaved_changes = false;
    saved_signature = "";
    save_message_timer = 0;
    debug_panel_open = false;
    new_game_state();
};

// Bring the save from before profiles into the list once, as "Original
// Mochi". Safe to retry: the list is only updated (with legacy_imported set)
// after the profile file is written, and if the list cannot be saved the
// same id is used again next launch.
legacy_import = function()
{
    if (profile_index.legacy_imported || array_length(profile_index.profiles) >= profile_max)
    {
        return;
    }
    if (!file_exists(legacy_file_name) && !file_exists(legacy_temp_name))
    {
        return;
    }
    if (!file_exists(legacy_backup_name))
    {
        file_copy(file_exists(legacy_file_name) ? legacy_file_name : legacy_temp_name, legacy_backup_name);
    }

    save_file_name = legacy_file_name;
    save_temp_name = legacy_temp_name;
    new_game_state();
    if (load_game())
    {
        var _id = "p" + string(profile_index.next_id);
        save_file_name = profile_file_for(_id);
        save_temp_name = profile_temp_for(_id);
        if (save_game())
        {
            profile_index.next_id += 1;
            array_push(profile_index.profiles, { id: _id, name: "Original Mochi" });
            profile_index.legacy_imported = true;
            if (!profiles_save_index())
            {
                array_pop(profile_index.profiles);
                profile_index.next_id -= 1;
                profile_index.legacy_imported = false;
            }
        }
    }
    else
    {
        show_debug_message("Pocket Companion: the old save could not be read, so it was not imported");
    }
    save_file_name = "";
    save_temp_name = "";
    new_game_state();
};

// Choose Profile screen and New Profile name entry
profile_hover        = -1;  // card under the mouse, or -1
profile_selected     = -1;  // card clicked (Load and Delete act on it), or -1
profile_button_hover = "";  // "load", "new", "delete", "back", "create", "cancel",
                            // "del_cancel" or "del_yes"
profile_message      = "";  // a problem to show on the screen, or ""
profile_naming       = false;
profile_new_name     = "";
profile_deleting     = false;   // the Delete confirmation is open
profile_panel   = { x1: 360, y1: 60, x2: 920, y2: 646 };
profile_card_x1 = 384;
profile_card_x2 = 896;
profile_card_y  = 164;
profile_card_h  = 58;
profile_card_gap = 8;
// Load and New Profile on the first row; Back and Delete Profile on the
// second, so Delete sits diagonally away from Load
profile_load_button   = { x1: 384, y1: 522, x2: 632, y2: 564 };
profile_new_button    = { x1: 648, y1: 522, x2: 896, y2: 564 };
profile_back_button   = { x1: 384, y1: 584, x2: 632, y2: 626 };
profile_delete_button = { x1: 648, y1: 584, x2: 896, y2: 626 };
// Delete confirmation: Cancel is the default (Enter or Esc)
profile_delete_panel       = { x1: 400, y1: 190, x2: 880, y2: 490 };
profile_del_cancel_button  = { x1: 440, y1: 414, x2: 630, y2: 460 };
profile_del_yes_button     = { x1: 650, y1: 414, x2: 840, y2: 460 };
profile_name_panel  = { x1: 400, y1: 200, x2: 880, y2: 476 };
profile_name_box    = { x1: 440, y1: 286, x2: 840, y2: 332 };
profile_create_button = { x1: 440, y1: 404, x2: 630, y2: 450 };
profile_cancel_button = { x1: 650, y1: 404, x2: 840, y2: 450 };

// Leave prompt: Save & Quit / Quit Without Saving / Cancel, or the same for
// returning to Profiles. Shown only when there are unsaved changes.
leave_prompt_open  = false;
leave_prompt_kind  = "";    // "quit" or "profiles"
leave_prompt_error = false; // the last Save & ... attempt failed
leave_prompt_hover = -1;
leave_panel   = { x1: 400, y1: 170, x2: 880, y2: 560 };
leave_buttons = [
    { choice: "save",    x1: 470, y1: 372, x2: 810, y2: 416 },
    { choice: "discard", x1: 470, y1: 426, x2: 810, y2: 470 },
    { choice: "cancel",  x1: 470, y1: 480, x2: 810, y2: 524 }
];

// Leave the care screen for good: quit the game or go to Choose Profile
leave_now = function(_kind)
{
    leave_prompt_open = false;
    if (_kind == "quit")
    {
        game_end();
    }
    else
    {
        profile_end();
        profiles_refresh();
        profile_message = "";
        game_state = "profiles";
    }
};

// On launch: load the profile list, import the old save once, and wait on
// the title screen. Nothing is loaded until a profile is chosen.
new_game_state();
profiles_load_index();
legacy_import();

// Audio preferences are loaded separately; music starts in the first Step
settings_load();
